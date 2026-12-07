import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/provider/credentials.dart';

import '../l10n/l10n.dart';
import '../provider/session.dart';
import '../router/router.dart';
import 'screens/_actions.dart';
import 'settings_modal.dart';

/// The app bar every page uses.
///
/// `session` pages — every page shown while a session is alive, plus the
/// Connect page while one is still pending logout — get no system back
/// button (the session flow deliberately has none once you're in it, see
/// the router's one-shot launcher redirect). The remote screen's back-style
/// "leave this screen" control leads where a back arrow would normally sit,
/// and logout sits in the trailing actions, top-right.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({
    super.key,
    required this.title,
    this.session = false,
    this.showScreenExit = false,
  });

  final String title;

  /// Suppresses the system back arrow and shows the [DisconnectButton] in
  /// the actions.
  final bool session;

  /// Leads the bar with the remote screen's own exit control
  /// ([ScreenExitButton]), in the slot a back arrow would occupy. Only the
  /// session view sets this; the launcher has no current remote screen to
  /// leave.
  final bool showScreenExit;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: !session,
      leading: showScreenExit ? const ScreenExitButton() : null,
      title: Text(title),
      actions: [
        if (session) const DisconnectButton(),
        // Kept last so it stays in the top-right corner.
        const SettingsButton(),
      ],
    );
  }
}

class DisconnectButton extends ConsumerWidget {
  const DisconnectButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.l10n.logout,
      onPressed: () {
        ref.read(rumadSessionProvider.notifier).disconnect();
        // clear the remembered student credentials so the next connect is a fresh login
        ref.read(studentCredentialsProvider.notifier).forget();
        context.go(Routes.connect);
      },
      icon: const Icon(LucideIcons.logOut),
    );
  }
}

/// "Leave this screen" — the remote's own exit (`RumadScreen::exit`, S/FIN/
/// CAN per screen), as opposed to leaving the session. Leads the app bar in
/// the slot a back arrow would occupy (the session itself cannot pop);
/// shows only while the current remote screen actually offers an exit
/// (`canExit`).
class ScreenExitButton extends ConsumerWidget {
  const ScreenExitButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canExit = ref.watch(
      rumadScreensProvider.select((s) => s.value?.canExit ?? false),
    );
    if (!canExit) return const SizedBox.shrink();
    final busy = ref.watch(rumadBusyProvider);
    return IconButton(
      tooltip: context.l10n.screenExit,
      onPressed: busy
          ? null
          : () => runSession(context, ref, (session) => session.exit()),
      icon: const Icon(LucideIcons.arrowLeft),
    );
  }
}
