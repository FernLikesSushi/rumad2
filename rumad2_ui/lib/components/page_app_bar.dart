import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../provider/session.dart';
import '../router/router.dart';
import 'settings_modal.dart';

/// The app bar every page uses. Session pages also get a disconnect button.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({super.key, required this.title, this.session = false});

  final String title;
  final bool session;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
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
        context.go(Routes.connect);
      },
      icon: const Icon(LucideIcons.logOut),
    );
  }
}
