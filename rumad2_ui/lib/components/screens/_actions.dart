import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../notice_dialog.dart';
import '../../provider/session.dart';
import '../../src/rust/api/session.dart';
import '../../util/haptics.dart';

/// Runs an action against the current session and marks it busy for its
/// duration (so controls disable and the spinner can show). If there's no
/// session, the call is a no-op — the UI doesn't crash navigating away.
/// Outside advanced mode a failure also disconnects.
Future<bool> runSession(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(RumadSession session) action, {
  void Function(Object error)? onError,
}) async {
  final session = ref.read(rumadSessionProvider);
  if (session == null) return false;
  hapticLight();
  final notifier = ref.read(rumadSessionProvider.notifier);
  // Disconnecting leaves the session view, so the error shows on the root.
  final rootContext = Navigator.of(context, rootNavigator: true).context;
  try {
    await ref.read(rumadBusyProvider.notifier).run(() => action(session));
    hapticNotify(HapticFeedbackType.success);
    return true;
  } catch (error) {
    hapticNotify(HapticFeedbackType.error);
    onError?.call(error);
    if (!notifier.advancedMode) unawaited(notifier.disconnect());
    if (rootContext.mounted) await showErrorDialog(rootContext, error);
    return false;
  }
}
