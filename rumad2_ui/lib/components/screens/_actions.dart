import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import '../notice_dialog.dart';
import '../../provider/session.dart';
import '../../src/rust/api/session.dart';
import '../../util/haptics.dart';

/// Runs an action against the current session and marks it busy for its
/// duration (so controls disable and the spinner can show). If there's no
/// session, the call is a no-op — the UI doesn't crash navigating away.
Future<bool> runSession(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(RumadSession session) action, {
  void Function(Object error)? onError,
}) async {
  final session = ref.read(rumadSessionProvider);
  if (session == null) return false;
  await hapticLight();
  try {
    await ref.read(rumadBusyProvider.notifier).run(() => action(session));
    await hapticNotify(HapticFeedbackType.success);
    return true;
  } catch (error) {
    await hapticNotify(HapticFeedbackType.error);
    onError?.call(error);
    if (context.mounted) await showErrorDialog(context, error);
    return false;
  }
}
