import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../provider/preferences.dart';
import 'layout.dart';

// CI passes these with --dart-define; without them the footer has no link.
final _repoLinkPublic = String.fromEnvironment('REPO_LINK_PUBLIC', defaultValue: "https://codeberg.org/FernLikesSushi/rumad2");
const _repoLinkDev = String.fromEnvironment('REPO_LINK_DEV');

/// "Made with ♥" and a link to the repo; dev mode links the dev repo, if set.
class AppFooter extends ConsumerWidget {
  const AppFooter({super.key});

  static const _opacity = 0.6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final devMode = ref.watch(preferencesProvider.select((p) => p.devMode));
    final url = devMode && _repoLinkDev.isNotEmpty
        ? _repoLinkDev
        : _repoLinkPublic;

    final madeWith = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.xs,
      children: [
        Text(l10n.madeWith),
        Icon(Icons.favorite, color: theme.colorScheme.primary),
      ],
    );

    final bioText = Text(
      l10n.footerBio,
      textAlign: TextAlign.center,
      style: url.isEmpty
          ? null
          : const TextStyle(decoration: TextDecoration.underline),
    );
    final bio = url.isEmpty
        ? bioText
        : InkWell(
            onTap: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
            child: bioText,
          );

    return Opacity(
      opacity: _opacity,
      child: DefaultTextStyle.merge(
        style: theme.textTheme.bodySmall,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Spacing.xs,
            children: [madeWith, bio],
          ),
        ),
      ),
    );
  }
}
