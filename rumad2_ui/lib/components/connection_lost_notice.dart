import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../provider/session.dart';
import 'notice_dialog.dart';

/// Shows a dialog whenever [connectionLostProvider] raises — a dropped
/// connection or a remote logout, never a user-initiated one. Goes in
/// `MaterialApp.builder` like [SyncNotices]: the sudden loss redirects off
/// the session page back to Connect, so it must live above the router.
class ConnectionLostNotice extends ConsumerStatefulWidget {
  const ConnectionLostNotice({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  /// The app's root navigator. This widget sits above it, so its own
  /// context can't show dialogs.
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  ConsumerState<ConnectionLostNotice> createState() =>
      _ConnectionLostNoticeState();
}

class _ConnectionLostNoticeState extends ConsumerState<ConnectionLostNotice> {
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    // The loss can land before this widget exists (it is kept-raised until
    // acknowledged); catch that on the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(connectionLostProvider)) _show();
    });
  }

  void _show() {
    if (_dialogShown) return;
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;
    _dialogShown = true;
    final l10n = context.l10n;
    // Dismissing the barrier must acknowledge too, or the raised flag
    // silences the dialog for every later drop.
    showNoticeDialog(
      context: navContext,
      title: l10n.connectionLostTitle,
      message: l10n.connectionLostHint,
    ).whenComplete(() {
      _dialogShown = false;
      ref.read(connectionLostProvider.notifier).acknowledge();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionLostProvider, (_, lost) {
      if (lost) _show();
    });
    return widget.child;
  }
}
