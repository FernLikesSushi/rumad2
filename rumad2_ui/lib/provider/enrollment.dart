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

  /// Operations with a final status — everything but Pending and Running.
  int get resolvedCount => progress
      .where(
        (item) =>
            item.status != OperationStatus.pending &&
            item.status != OperationStatus.running,
      )
      .length;

  /// Whether the batch has begun: the remote reached Matricula and at
  /// least one operation left Pending. Before that the overall bar has
  /// nothing honest to show yet.
  bool get started => progress.any(
    (item) => item.status != OperationStatus.pending,
  );

  /// Whether the dialog shows the overall bar at all. A credentials
  /// rejection happens before any operation runs, so it shows no bar.
  bool get showsOverallProgress => switch (status) {
    EnrollmentStatus.running ||
    EnrollmentStatus.done ||
    EnrollmentStatus.failed => progress.isNotEmpty,
    EnrollmentStatus.idle ||
    EnrollmentStatus.credentialsRejected => false,
  };

  /// Fraction of the batch settled, for the dialog's overall bar. Null
  /// while running before [started] — the bar then animates
  /// indeterminate through the remote's navigation phase — and while
  /// there is nothing on the board.
  double? get overallProgress =>
      progress.isEmpty || (status == EnrollmentStatus.running && !started)
      ? null
      : resolvedCount / progress.length;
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
              section: course.section,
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
        await for (final event in session.runTransactions(
          operations: operations,
          term: term,
          credentials: credentials,
          allowSectionChanges: allowSectionChanges,
        )) {
          switch (event) {
            // A broken run arrives as this final event — the call's own
            // error is lost on the frb stream. Rethrow it so the catch
            // below handles it like any thrown SessionError.
            case TransactionEvent_Failed(:final error):
              throw error;
            case TransactionEvent_Progress(:final update):
              latest[update.operation] = update;
              state = EnrollmentState(
                status: EnrollmentStatus.running,
                attempt: attempt,
                progress: latest.values.toList(),
              );
          }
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
