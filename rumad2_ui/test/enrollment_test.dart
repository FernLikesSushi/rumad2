import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/models/class_profile.dart';
import 'package:rumad2_ui/provider/credentials.dart';
import 'package:rumad2_ui/provider/enrollment.dart';
import 'package:rumad2_ui/provider/session.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:rumad2_ui/src/rust/api/session.dart';

const hist = Transaction(
  kind: TransactionKind.add,
  courseCode: 'HIST 3455',
  section: '010',
);
const biol = Transaction(
  kind: TransactionKind.add,
  courseCode: 'BIOL 3045',
  section: '005',
);

Course courseOf(Transaction t) => Course(
  courseCode: t.courseCode,
  section: t.section,
  room: '',
  schedule: '',
  credits: 3,
  meetings: const [],
);

OperationProgress step(Transaction op, OperationStatus status) =>
    OperationProgress(operation: op, status: status);

/// Feeds one scripted screen of [OperationProgress] updates per
/// `runTransactions` call; errors can trail the updates.
class _ScriptedSession implements RumadSession {
  _ScriptedSession(this.attempts);

  final List<Stream<OperationProgress> Function()> attempts;
  int calls = 0;

  @override
  Stream<OperationProgress> runTransactions({
    required List<Transaction> operations,
    required Term term,
    required Credentials credentials,
    required bool allowSectionChanges,
  }) {
    final make =
        attempts[calls < attempts.length ? calls : attempts.length - 1];
    calls++;
    return make();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _FakeSessionNotifier extends RumadSessionNotifier {
  _FakeSessionNotifier(this.session, {this.deadOnReconnect = false});

  final RumadSession session;

  /// When true, [disconnect] fails, so the runner's retry path gives up
  /// immediately instead of waiting out its backoff.
  final bool deadOnReconnect;

  @override
  RumadSession? build() => session;

  @override
  Future<RumadSession> connect() async => session;

  @override
  Future<void> disconnect() async {
    if (deadOnReconnect) throw StateError('offline');
  }
}

ProviderContainer _container(
  _ScriptedSession session, {
  bool deadOnReconnect = false,
}) {
  final container = ProviderContainer(
    overrides: [
      rumadSessionProvider.overrideWith(
        () => _FakeSessionNotifier(session, deadOnReconnect: deadOnReconnect),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(studentCredentialsProvider.notifier)
      .save(
        const Credentials(
          idNumber: '802999999',
          accessCode: '1234',
          ssnLast4: '1234',
          birthDate: '01022004',
        ),
      );
  return container;
}

void main() {
  List<OperationStatus> statuses(EnrollmentState state) => [
    for (final item in state.progress) item.status,
  ];

  test('streamed updates surface per-operation, in order', () async {
    final runner0 = _ScriptedSession([
      () => Stream.fromIterable([
        step(hist, OperationStatus.running),
        step(hist, OperationStatus.done),
        step(biol, OperationStatus.running),
        step(biol, OperationStatus.done),
      ]),
    ]);
    final c = _container(runner0);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([courseOf(hist), courseOf(biol)]);

    // Mid-run, the second course must be visible as pending while the
    // first runs — that's what drives its spinner.
    final seen = <List<OperationStatus>>[];
    c.listen(enrollmentRunnerProvider, (_, state) {
      seen.add(statuses(state));
    });

    await runner.enrollAll(Term.firstSemester);

    final state = c.read(enrollmentRunnerProvider);
    expect(state.status, EnrollmentStatus.done);
    expect(statuses(state), [OperationStatus.done, OperationStatus.done]);
    expect(
      seen.any(
        (s) =>
            s.length == 2 &&
            s[0] == OperationStatus.running &&
            s[1] == OperationStatus.pending,
      ),
      isTrue,
      reason: 'second course must show pending while the first runs',
    );
  });

  test(
    'a mid-run failure keeps finished operations and names the rest',
    () async {
      final session = _ScriptedSession([
        () async* {
          yield step(hist, OperationStatus.running);
          yield step(hist, OperationStatus.done);
          throw const SessionError.failed(
            'still on SelectPeriod after 4 prompts',
          );
        },
      ]);
      final c = _container(session, deadOnReconnect: true);
      final runner = c.read(enrollmentRunnerProvider.notifier);
      runner.prepare([courseOf(hist), courseOf(biol)]);

      await runner.enrollAll(Term.firstSemester);

      final state = c.read(enrollmentRunnerProvider);
      expect(state.status, EnrollmentStatus.failed);
      // The message is the remote's own text, not the wrapper's toString.
      expect(state.message, contains('still on SelectPeriod'));
      expect(state.message, isNot(contains('field0')));
      // HIST finished before the failure and keeps its Done status; BIOL,
      // never reached, is the only one rewritten as Failed.
      expect(statuses(state), [OperationStatus.done, OperationStatus.failed]);
      expect(state.progress[1].message, contains('still on SelectPeriod'));
    },
  );

  test('section conflicts survive even a failed attempt', () async {
    final session = _ScriptedSession([
      () async* {
        yield step(hist, OperationStatus.sectionConflict);
        throw const SessionError.failed('boom');
      },
    ]);
    final c = _container(session, deadOnReconnect: true);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([courseOf(hist), courseOf(biol)]);

    await runner.enrollAll(Term.firstSemester);

    final state = c.read(enrollmentRunnerProvider);
    expect(state.status, EnrollmentStatus.failed);
    // The untouched conflict keeps its status; only the never-reached
    // operation is rewritten as Failed.
    expect(statuses(state), [
      OperationStatus.sectionConflict,
      OperationStatus.failed,
    ]);
  });

  test('prepare types decorated sections down to bare numbers', () async {
    // A profile section from the search screen ("015L*") must enroll and
    // echo as the plain number, so the streamed update matches the
    // progress row instead of opening a second one.
    const lab = Transaction(
      kind: TransactionKind.add,
      courseCode: 'BIOL 3011L',
      section: '015',
    );
    final session = _ScriptedSession([
      () => Stream.fromIterable([step(lab, OperationStatus.done)]),
    ]);
    final c = _container(session);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([
      courseOf(
        const Transaction(
          kind: TransactionKind.add,
          courseCode: 'BIOL 3011L',
          section: '015L*',
        ),
      ),
    ]);

    await runner.enrollAll(Term.firstSemester);

    final state = c.read(enrollmentRunnerProvider);
    expect(state.status, EnrollmentStatus.done);
    expect(state.progress.single.operation.section, '015');
    expect(state.progress.single.status, OperationStatus.done);
  });

  test('rejected credentials clear them and stop without retrying', () async {
    final session = _ScriptedSession([
      () =>
          Stream.error(const SessionError.credentialsRejected('Login failed')),
    ]);
    final c = _container(session);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([courseOf(hist)]);

    await runner.enrollAll(Term.firstSemester);

    expect(
      c.read(enrollmentRunnerProvider).status,
      EnrollmentStatus.credentialsRejected,
    );
    expect(c.read(studentCredentialsProvider), isNull);
    expect(session.calls, 1);
  });
}
