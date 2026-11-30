import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/class_profile.dart';
import '../src/rust/api/mirror_types.dart';
import '../src/rust/api/session.dart';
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

  Future<void> enrollAll(Term term) async {
    final credentials = ref.read(studentCredentialsProvider);
    if (credentials == null || state.isRunning || state.progress.isEmpty) {
      return;
    }

    final operations = [for (final item in state.progress) item.operation];
    final pending = [
      for (final operation in operations)
        OperationProgress(
          operation: operation,
          status: OperationStatus.pending,
        ),
    ];

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      state = EnrollmentState(
        status: EnrollmentStatus.running,
        attempt: attempt,
        progress: pending,
      );
      try {
        final session = await ref.read(rumadSessionProvider.notifier).connect();
        final progress = await session.runTransactions(
          operations: operations,
          term: term,
          credentials: credentials,
        );
        state = EnrollmentState(
          status: EnrollmentStatus.done,
          attempt: attempt,
          progress: progress,
        );
        return;
      } catch (error) {
        if (error is SessionError_CredentialsRejected) {
          ref.read(studentCredentialsProvider.notifier).forget();
          state = EnrollmentState(
            status: EnrollmentStatus.credentialsRejected,
            attempt: attempt,
            message: error.toString(),
            progress: pending,
          );
          return;
        }

        if (attempt == maxAttempts) {
          final message = '$error';
          state = EnrollmentState(
            status: EnrollmentStatus.failed,
            attempt: attempt,
            message: message,
            progress: [
              for (final operation in operations)
                OperationProgress(
                  operation: operation,
                  status: OperationStatus.failed,
                  message: message,
                ),
            ],
          );
          return;
        }

        try {
          await ref.read(rumadSessionProvider.notifier).disconnect();
        } catch (disconnectError) {
          state = EnrollmentState(
            status: EnrollmentStatus.failed,
            attempt: attempt,
            message: '$error; reconnect failed: $disconnectError',
            progress: [
              for (final operation in operations)
                OperationProgress(
                  operation: operation,
                  status: OperationStatus.failed,
                  message: '$error; reconnect failed: $disconnectError',
                ),
            ],
          );
          return;
        }
        await Future<void>.delayed(Duration(seconds: 5 * attempt));
      }
    }
  }
}
