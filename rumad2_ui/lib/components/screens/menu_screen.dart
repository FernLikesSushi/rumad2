import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../menu_icons.dart';
import '../option_buttons.dart';
import '_actions.dart';

/// A numbered/lettered menu (MainMenu, MenuDespliegue, SelectPeriod,
/// HorarioSemester) — one option per remote menu line, picked by key.
class MenuScreenView extends ConsumerWidget {
  const MenuScreenView({super.key, required this.screen});

  final MenuScreen screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);

    // "0" (exit-equivalent) is dropped — reachable via the shared exit
    // control below the screen. Labels are localized for buttons that
    // mirror remote actions.
    final options = [
      for (final o in screen.options)
        if (o.key != '0')
          MenuOption(key: o.key, label: l10n.remoteLabel(o.label)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(_title(l10n, screen.menu), style: text.titleLarge),
        const SizedBox(height: 16),
        OptionButtons(
          options: options,
          busy: busy,
          onChoose: (key) =>
              runSession(context, ref, (s) => s.select(key: key)),
          menu: IconMenu.menu(screen.menu),
        ),
      ],
    );
  }

  String _title(AppLocalizations l10n, MenuKind menu) => switch (menu) {
    MenuKind.mainMenu => l10n.menuTitlesMainMenu,
    MenuKind.menuDespliegue => l10n.menuTitlesMenuDespliegue,
    MenuKind.selectPeriod => l10n.menuTitlesSelectPeriod,
    MenuKind.horarioSemester => l10n.horarioMatriculaTitle,
  };
}
