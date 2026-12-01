import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/class_profile.dart';
import '../src/rust/api/mirror_types.dart';
import '../src/rust/api/session.dart';
import '../util/session_error.dart';
import 'credentials.dart';
import 'session.dart';

part 'enrollment.g.dart';

enum EnrollmentStatus { idle, running, done, failed, credentialsRejected }

/// Matricula's section prompt and course list only ever carry bare
/// numbers, so the search screen's decorations on a saved section
/// ("015L*") are stripped here — mirroring the library's `typed_section`,
/// which types the same value when it enters it. Keeping both sides on
/// the plain number also keeps these progress rows keyed to (and showing)
/// exactly what the remote is given.
String _typedSection(String section) =>
    section.replaceAll(RegExp(r'[^0-9]'), '');

class EnrollmentState {
  const EnrollmentState({
    this.status = EnrollmentStatus.idle,
    this.attempt = 0,
    this.message,
    this.progress = const [],
  });

  final EnrollmentStatus status;
  final int attempt;
  final String? message;
  final List<OperationProgress> progress;

  bool get isRunning => status == EnrollmentStatus.running;
}

@Riverpod(keepAlive: true)
class EnrollmentRunner extends _$EnrollmentRunner {
  static const maxAttempts = 3;

  @override
  EnrollmentState build() => const EnrollmentState();

  void prepare(List<Course> courses) {
    state = EnrollmentState(
      progress: [
        for (final course in courses)
          OperationProgress(
            operation: Transaction(
              kind: TransactionKind.add,
              courseCode: course.courseCode,
              section: _typedSection(course.section),
            ),
            status: OperationStatus.pending,
          ),
      ],
    );
  }

  Future<void> enrollAll(Term term, {bool allowSectionChanges = false}) async {
    final credentials = ref.read(studentCredentialsProvider);
    if (credentials == null || state.isRunning || state.progress.isEmpty) {
      return;
    }

    final operations = [for (final item in state.progress) item.operation];

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      // Latest status per operation, in the requested order. Streamed
      // updates land here, so an operation that already finished keeps its
      // real status when the attempt later fails, instead of being
      // rewritten as failed.
      final latest = {
        for (final operation in operations)
          operation: OperationProgress(
            operation: operation,
            status: OperationStatus.pending,
          ),
      };
      state = EnrollmentState(
        status: EnrollmentStatus.running,
        attempt: attempt,
        progress: latest.values.toList(),
      );
      try {
        // Every attempt drives a brand-new session: [reconnect] closes
        // whatever session exists first, instead of resuming one parked
        // on an arbitrary screen, which the remote answers differently.
        final session =
            await ref.read(rumadSessionProvider.notifier).reconnect();
        await for (final update in session.runTransactions(
          operations: operations,
          term: term,
          credentials: credentials,
          allowSectionChanges: allowSectionChanges,
        )) {
          latest[update.operation] = update;
          state = EnrollmentState(
            status: EnrollmentStatus.running,
            attempt: attempt,
            progress: latest.values.toList(),
          );
        }
        state = EnrollmentState(
          status: EnrollmentStatus.done,
          attempt: attempt,
          progress: latest.values.toList(),
        );
        return;
      } catch (error) {
        final message = errorMessage(error);
        if (error is SessionError_CredentialsRejected) {
          ref.read(studentCredentialsProvider.notifier).forget();
          state = EnrollmentState(
            status: EnrollmentStatus.credentialsRejected,
            attempt: attempt,
            message: message,
            progress: latest.values.toList(),
          );
          return;
        }

        // Operations the failure never reached count as failed with its
        // message; ones that resolved keep their own status.
        List<OperationProgress> markedFailed() => [
          for (final item in latest.values)
            if (item.status == OperationStatus.pending ||
                item.status == OperationStatus.running)
              OperationProgress(
                operation: item.operation,
                status: OperationStatus.failed,
                message: message,
              )
            else
              item,
        ];

        if (attempt == maxAttempts) {
          state = EnrollmentState(
            status: EnrollmentStatus.failed,
            attempt: attempt,
            message: message,
            progress: markedFailed(),
          );
          return;
        }

        try {
          await ref.read(rumadSessionProvider.notifier).disconnect();
        } catch (disconnectError) {
          state = EnrollmentState(
            status: EnrollmentStatus.failed,
            attempt: attempt,
            message: '$message; reconnect failed: $disconnectError',
            progress: markedFailed(),
          );
          return;
        }
        await Future<void>.delayed(Duration(seconds: 5 * attempt));
      }
    }
  }
}
