import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../router/router.dart';
import '../layout.dart';

/// Shown once the SSH channel has actually closed — prompts to reconnect.
/// "Reconnect" sends the user back to the connect page; the connect button
/// there handles reopening a session.
class DisconnectedScreenView extends ConsumerWidget {
  const DisconnectedScreenView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.disconnectedTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: Spacing.sm),
        Text(
          l10n.disconnectedHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: busy ? null : () => context.go(Routes.connect),
            icon: const Icon(LucideIcons.plugZap),
            label: Text(l10n.reconnect),
          ),
        ),
      ],
    );
  }
}
