import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/mirror_types.dart';

/// Which kind of menu's keys we're looking icons up for. Matches Solid's
/// `IconMenu`: [MenuKind] values plus the three "menu-like" screens that
/// aren't [MenuKind]s themselves.
sealed class IconMenu {
  const IconMenu();
  const factory IconMenu.menu(MenuKind kind) = _IconMenuKind;
  const factory IconMenu.matricula() = _IconMenuMatricula;
  const factory IconMenu.curriculum() = _IconMenuCurriculum;
  const factory IconMenu.unknown() = _IconMenuUnknown;
}

class _IconMenuKind extends IconMenu {
  const _IconMenuKind(this.kind);
  final MenuKind kind;
}

class _IconMenuMatricula extends IconMenu {
  const _IconMenuMatricula();
}

class _IconMenuCurriculum extends IconMenu {
  const _IconMenuCurriculum();
}

class _IconMenuUnknown extends IconMenu {
  const _IconMenuUnknown();
}

const _matriculaIcons = {
  'A': LucideIcons.plus,
  'B': LucideIcons.minus,
  'C': LucideIcons.refreshCw,
  'H': LucideIcons.calendar,
  'S': LucideIcons.logOut,
};

const _curriculumIcons = {
  'P': LucideIcons.chevronRight,
  'A': LucideIcons.chevronLeft,
  'U': LucideIcons.chevronsRight,
};

/// The lucide icon for an option, if there is one. Matches Solid's
/// `iconFor(menu, key)`.
IconData? iconFor(IconMenu menu, String key) {
  return switch (menu) {
    _IconMenuKind(:final kind)
        when (kind == MenuKind.mainMenu || kind == MenuKind.menuDespliegue) &&
            key == '0' =>
      LucideIcons.logOut,
    _IconMenuMatricula() => _matriculaIcons[key],
    _IconMenuCurriculum() => _curriculumIcons[key],
    _ => null,
  };
}
