import '../src/rust/api/session.dart';

/// The user-facing text of a session error: the remote's own message when
/// it has one, instead of the wrapper's `field0`-style `toString`.
String errorMessage(Object error) => switch (error) {
  SessionError_Unavailable(:final field0) ||
  SessionError_CredentialsRejected(:final field0) ||
  SessionError_Failed(:final field0) => field0,
  SessionError_NotConnected() => error.toString(),
  _ => error.toString(),
};
