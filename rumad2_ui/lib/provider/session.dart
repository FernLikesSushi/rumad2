import 'dart:async';

import 'package:riverpod/experimental/mutation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../src/rust/api/mirror_types.dart';
import '../src/rust/api/session.dart';
import '../util/replay_latest.dart';
import 'credentials.dart';
import 'preferences.dart';
import 'ssh_password.dart';

part 'session.g.dart';

/// The live SSH session, or null when disconnected. Connects lazily, on the
/// first action that needs it. Owns the single [RumadSession.screens]
/// subscription so a backend disconnect clears the session regardless of
/// whether anyone is watching [rumadScreensProvider].
@Riverpod(keepAlive: true)
class RumadSessionNotifier extends _$RumadSessionNotifier {
  /// [connect]'s progress.
  static final connectMutation = Mutation<void>(label: 'connect');

  /// [runFlow]'s progress, keyed by [Flow].
  static final runFlowMutation = Mutation<void>(label: 'runFlow');

  /// Guards against two flows driving the session at once.
  bool _flowRunning = false;

  /// Whether the launcher ([Routes.simple]) has been left for a flow (or
  /// advanced mode) during this session. The launcher is a one-shot
  /// connect-time step: once chosen, the router redirect sends any later
  /// attempt back to the session view, so the only way back to it is
  /// logging out and connecting again. Cleared with every new session.
  bool launcherSeen = false;

  /// Fan-out of the current session's screen stream, with the most recent
  /// screen replayed to each new subscriber so the UI still sees the
  /// initial screen if it subscribes after `connect()` settled.
  final _screenReplayerStream = ReplayLatestController<ClassifiedScreen>();
  StreamSubscription<ClassifiedScreen>? _screenSub;

  /// The current session's screen stream; see [_screenReplayerStream].
  Stream<ClassifiedScreen> get screenStream => _screenReplayerStream.stream;

  @override
  RumadSession? build() {
    ref.onDispose(() {
      _screenSub?.cancel();
      _screenSub = null;
      _screenReplayerStream.close();
    });
    return null;
  }

  /// Returns the current session, connecting first if there isn't one.
  Future<RumadSession> connect() async {
    final current = state;
    if (current != null) return current;

    // Empty settings mean the shared student account.
    final username = ref.read(preferencesProvider).username;
    final password = ref.read(sshPasswordProvider);
    final defaults = await ConnectOptions.default_();

    final session = await RumadSession.connect(
      options: ConnectOptions(
        username: username.isEmpty ? null : username,
        password: password.isEmpty ? null : password,
        settleTimeoutSecs: defaults.settleTimeoutSecs,
      ),
    );
    _watchScreens(session);
    state = session;
    return session;
  }

  /// Ends the current session, if any, and connects a completely fresh
  /// one. Enrollment uses this instead of [connect]: a resumed session
  /// would drive the remote from wherever the user last left it, and the
  /// enrollment flow expects to start from the menus. The close is best
  /// effort; [disconnect] clears state before its logout finishes, so a
  /// close that fails leaves nothing to clean up.
  Future<RumadSession> reconnect() async {
    try {
      await disconnect();
    } catch (_) {
      // The old session is gone from state either way; the fresh
      // connect below is what the caller waits for.
    }
    return connect();
  }

  /// Subscribes to the session's screen stream once; forwards every screen
  /// to [_screenReplayerStream] and clears [state] when the backend ends the session.
  void _watchScreens(RumadSession session) {
    _screenSub?.cancel();
    _screenReplayerStream.clearLatest();
    //
    _screenSub = session.screens().listen(
      (screen) {
        _screenReplayerStream.add(screen);
        if (screen.screen is TuiScreen_Disconnected) _onClosed(session);
      },
      onError: (_) => _onClosed(session),
      onDone: () => _onClosed(session),
    );
  }

  void _onClosed(RumadSession session) {
    // Guard against a late event from an older session.
    if (state != session) return;
    bool alreadyNull = state == null;
    state = null;
    launcherSeen = false;
    _screenSub?.cancel();
    _screenSub = null;
    _screenReplayerStream.clearLatest();

    // TODO: Check if necessary
    if (alreadyNull) return;

    // Reaching here means the remote ended the session or the channel
    // dropped: a user-initiated logout cancels the subscription first and
    // trips the guard above. Tell the app so it can notify the user.

    ref.read(connectionLostProvider.notifier).reportLost();
  }

  /// Drives the session to [flow]'s screen; see [RumadSession.runFlow].
  /// Run it through [runFlowMutation] so the UI can tell which flow is pending.
  Future<void> runFlow(Flow flow, Term term) async {
    if (_flowRunning) throw StateError('a flow is already running');
    _flowRunning = true;
    try {
      final session = await connect();
      final credentials = ref.read(studentCredentialsProvider);
      await session.runFlow(flow: flow, term: term, credentials: credentials);
    } finally {
      _flowRunning = false;
    }
  }

  /// Logs out and forgets the session. Does nothing if not connected.
  Future<void> disconnect() async {
    final session = state;
    // Cleared first so the UI updates without waiting for the logout.
    state = null;
    launcherSeen = false;
    _screenSub?.cancel();
    _screenSub = null;
    _screenReplayerStream.clearLatest();
    await session?.close();
  }
}

/// Every screen the backend sends, for the current [rumadSessionProvider].
/// The session notifier owns the actual subscription; this provider just
/// exposes its broadcast stream to the UI.
@Riverpod(keepAlive: true)
Stream<ClassifiedScreen> rumadScreens(Ref ref) =>
    ref.watch(rumadSessionProvider.notifier).screenStream;

/// True once the backend ends a session on its own — a dropped connection
/// or a remote logout — as opposed to the user logging out, which never
/// raises it. Kept raised until the connection-lost dialog acknowledges
/// it, so repeated drops don't stack dialogs.
@Riverpod(keepAlive: true)
class ConnectionLostNotifier extends _$ConnectionLostNotifier {
  @override
  bool build() => false;

  void reportLost() => state = true;

  void acknowledge() => state = false;
}

/// True while any session action is pending — used to disable controls and
/// show a spinner. Tracks a counter so nested calls stay busy until the
/// outermost one finishes.
@Riverpod(keepAlive: true)
class RumadBusyNotifier extends _$RumadBusyNotifier {
  int _count = 0;

  @override
  bool build() => false;

  /// Runs [action], marking the session busy for its duration.
  Future<T> run<T>(Future<T> Function() action) async {
    _count++;
    state = true;
    try {
      return await action();
    } finally {
      _count--;
      if (_count <= 0) {
        _count = 0;
        state = false;
      }
    }
  }
}
