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

TransactionEvent progress(Transaction op, OperationStatus status) =>
    TransactionEvent.progress(update: step(op, status));

/// Feeds one scripted screen of `TransactionEvent` updates per
/// `runTransactions` call; errors can trail the updates.
class _ScriptedSession implements RumadSession {
  _ScriptedSession(this.attempts);

  final List<Stream<TransactionEvent> Function()> attempts;
  int calls = 0;

  @override
  Stream<TransactionEvent> runTransactions({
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
        progress(hist, OperationStatus.running),
        progress(hist, OperationStatus.done),
        progress(biol, OperationStatus.running),
        progress(biol, OperationStatus.done),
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
          yield progress(hist, OperationStatus.running);
          yield progress(hist, OperationStatus.done);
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
        yield progress(hist, OperationStatus.sectionConflict);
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

  test('profile sections round-trip with their decorations', () async {
    // The search screen's "015L*" is what the profile shows and what the
    // progress rows keep and echo; only the value typed into the TUI is
    // stripped to a bare number, which the library guarantees.
    const lab = Transaction(
      kind: TransactionKind.add,
      courseCode: 'BIOL 3011L',
      section: '015L*',
    );
    final session = _ScriptedSession([
      () => Stream.fromIterable([progress(lab, OperationStatus.done)]),
    ]);
    final c = _container(session);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([courseOf(lab)]);

    await runner.enrollAll(Term.firstSemester);

    final state = c.read(enrollmentRunnerProvider);
    expect(state.status, EnrollmentStatus.done);
    expect(state.progress.single.operation.section, '015L*');
    expect(state.progress.single.status, OperationStatus.done);
  });

  test('the overall bar waits indeterminate until the first event', () {
    expect(const EnrollmentState().showsOverallProgress, isFalse);
    expect(const EnrollmentState().overallProgress, isNull);

    // Running, but the remote has not reached Matricula yet: every row
    // is still Pending, so there is no honest fraction to show.
    final waiting = EnrollmentState(
      status: EnrollmentStatus.running,
      progress: [
        step(hist, OperationStatus.pending),
        step(biol, OperationStatus.pending),
      ],
    );
    expect(waiting.showsOverallProgress, isTrue);
    expect(waiting.overallProgress, isNull);

    // The first event left Pending: the bar now carries the real
    // fraction, counting only settled operations.
    final state = EnrollmentState(
      status: EnrollmentStatus.running,
      progress: [
        step(hist, OperationStatus.done),
        step(biol, OperationStatus.running),
      ],
    );
    expect(state.started, isTrue);
    expect(state.resolvedCount, 1);
    expect(state.overallProgress, 0.5);
  });

  test('a terminal Failed event fails the run like a thrown error', () async {
    // What the Rust side sends when the chosen term never gets past
    // SelectPeriod: the call itself cannot carry the error across the
    // stream, so the stream's last event is the SessionError.
    final session = _ScriptedSession([
      () => Stream.fromIterable([
        progress(hist, OperationStatus.running),
        const TransactionEvent.failed(
          error: SessionError.failed(
            'still on SelectPeriod after 4 prompts',
          ),
        ),
      ]),
    ]);
    final c = _container(session, deadOnReconnect: true);
    final runner = c.read(enrollmentRunnerProvider.notifier);
    runner.prepare([courseOf(hist), courseOf(biol)]);

    await runner.enrollAll(Term.firstSemester);

    final state = c.read(enrollmentRunnerProvider);
    expect(state.status, EnrollmentStatus.failed);
    expect(state.message, contains('still on SelectPeriod'));
    expect(statuses(state), [OperationStatus.failed, OperationStatus.failed]);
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
