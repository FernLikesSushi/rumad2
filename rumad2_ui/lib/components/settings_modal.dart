import 'package:country_flags/country_flags.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../provider/preferences.dart';
import '../provider/ssh_password.dart';
import '../router/router.dart';
import 'layout.dart';

/// iOS phones get a Cupertino sheet, other phones a Material bottom sheet; medium+ screens get a dialog filling 70%.
Future<void> showSettingsModal(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  if (size.width >= Breakpoint.md) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: size.width * 0.85,
          height: size.height * 0.85,
          child: const SettingsModal(),
        ),
      ),
    );
  }
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return showCupertinoSheet<void>(
      context: context,
      scrollableBuilder: (context, controller) =>
          SettingsModal(controller: controller),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 1,
      builder: (context, controller) => SettingsModal(controller: controller),
    ),
  );
}

class SettingsModal extends StatelessWidget {
  const SettingsModal({super.key, this.controller});

  /// The sheet's controller, so drag-to-dismiss works; null in the dialog.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.settings),
        actions: [
          IconButton(
            tooltip: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(LucideIcons.x),
          ),
        ],
      ),
      body: ListView(
        controller: controller,
        padding: const EdgeInsets.all(16),
        children: const [_SettingsBody()],
      ),
    );
  }
}

/// Port of the Solid app's `Settings.tsx`.
class _SettingsBody extends ConsumerStatefulWidget {
  const _SettingsBody();

  @override
  ConsumerState<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends ConsumerState<_SettingsBody> {
  late final _username = TextEditingController(
    text: ref.read(preferencesProvider).username,
  );
  late final _password = TextEditingController(
    text: ref.read(sshPasswordProvider),
  );

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);
    final locale = prefs.locale ?? Localizations.localeOf(context).languageCode;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 512),
        child: Column(
          spacing: 12,
          children: [
            Text(
              l10n.loginHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextField(
              controller: _username,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.usernamePlaceholder,
                border: const OutlineInputBorder(),
              ),
              onChanged: notifier.setUsername,
            ),
            TextField(
              controller: _password,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l10n.passwordPlaceholder,
                border: const OutlineInputBorder(),
              ),
              onChanged: ref.read(sshPasswordProvider.notifier).set,
            ),
            const Divider(),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: 'es',
                  icon: _flag('PR'),
                  label: const Text('Español'),
                ),
                ButtonSegment(
                  value: 'en',
                  icon: _flag('GB'),
                  label: const Text('English'),
                ),
              ],
              selected: {locale},
              onSelectionChanged: (s) => notifier.setLocale(s.single),
            ),
            ListTile(
              leading: const Icon(LucideIcons.bug),
              title: Text(l10n.reportBug),
              trailing: const Icon(LucideIcons.externalLink),
              // dense: true,
              onTap: () => _open(_reportBugUrl),
            ),
            ListTile(
              leading: const Icon(LucideIcons.paintbrush2),
              title: Text(l10n.artCredit),
              subtitle: Text(l10n.artCreditSubtitle),
              trailing: const Icon(LucideIcons.externalLink),
              // dense: true,
              onTap: () => _open(_artistUrl),
            ),
            const Divider(),
            SwitchListTile(
              title: Text(l10n.developerMode),
              value: prefs.devMode,
              onChanged: notifier.setDevMode,
            ),
            if (prefs.devMode)
              ListTile(
                leading: const Icon(LucideIcons.layoutGrid),
                title: Text(l10n.devScreens),
                onTap: () {
                  Navigator.of(context).maybePop();
                  context.go(Routes.devScreens);
                },
              ),
            const Divider(),
            Text(
              l10n.disclaimerNotice,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextButton(
              onPressed: () => showTermsOfService(context),
              child: Text(l10n.termsOfServiceTitle),
            ),
          ],
        ),
      ),
    );
  }
}

const _reportBugUrl = 'https://codeberg.org/FernLikesSushi/rumad2/issues/new';
const _artistUrl = 'https://paolaalessandra.art/';

Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

Widget _flag(String countryCode) => CountryFlag.fromCountryCode(
  countryCode,
  theme: const ImageTheme(width: 24, height: 16, shape: RoundedRectangle(8)),
);

Future<void> showTermsOfService(BuildContext context) {
  final l10n = context.l10n;
  final paragraphs = [
    l10n.termsOfServiceBody1,
    l10n.termsOfServiceBody2,
    l10n.termsOfServiceBody3,
    l10n.termsOfServiceBody4,
    l10n.termsOfServiceBody5,
    l10n.termsOfServiceBody6,
    l10n.termsOfServiceBody7,
  ];
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.termsOfServiceTitle),
      scrollable: true,
      content: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final p in paragraphs) Text(p)],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}

/// Opens the settings modal; goes in each page's app bar actions.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.settings,
      onPressed: () => showSettingsModal(context),
      icon: const Icon(LucideIcons.settings),
    );
  }
}
