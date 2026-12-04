import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/app_shell.dart';
import 'package:rumad2_ui/components/layout.dart';
import 'package:rumad2_ui/l10n/l10n.dart';

/// Like the Solid app's collapsed drawer: icons only, labels as tooltips, and
/// a rounded square behind the selected icon. Not a [NavigationRail], whose
/// indicator and ripple are a fixed 56x32 and can't be made square.
///
/// Styled by [ThemeData.navigationRailTheme]: [NavigationRailThemeData]'s
/// `backgroundColor`, `elevation`, `minWidth`, `indicatorColor`,
/// `indicatorShape`, `selectedIconTheme` and `unselectedIconTheme` apply.
///
/// Up/Down move focus between tabs, Home/End jump to the first/last, and
/// Enter/Space open the focused one.
class SideRail extends StatefulWidget {
  const SideRail({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavDestination> destinations;

  @override
  State<SideRail> createState() => _SideRailState();
}

class _SideRailState extends State<SideRail> {
  /// The Solid drawer's collapsed width (`w-14`).
  static const _defaultWidth = 56.0;
  static const _itemSize = 40.0;
  static const _defaultShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  List<FocusNode> _nodes = [];

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(SideRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Keeps one focus node per destination.
  void _syncNodes() {
    final count = widget.destinations.length;
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    _nodes = [
      ..._nodes,
      for (var i = _nodes.length; i < count; i++)
        FocusNode(debugLabel: 'SideRail item $i'),
    ];
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final current = _nodes.indexWhere((n) => n.hasPrimaryFocus);
    if (current < 0) return KeyEventResult.ignored;

    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => current - 1,
      LogicalKeyboardKey.arrowDown => current + 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => _nodes.length - 1,
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;

    _nodes[target.clamp(0, _nodes.length - 1)].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final theme = NavigationRailTheme.of(context);

    final shape = theme.indicatorShape ?? _defaultShape;
    final selectedIcon = IconThemeData(color: colors.onSecondaryContainer)
        .merge(theme.selectedIconTheme);
    final unselectedIcon = IconThemeData(color: colors.onSurfaceVariant)
        .merge(theme.unselectedIconTheme);

    return Material(
      color: theme.backgroundColor ?? colors.surface,
      elevation: theme.elevation ?? 0,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: theme.minWidth ?? _defaultWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
            // Catches arrow keys bubbling up from whichever item has focus.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKey,
              child: Column(
                spacing: Spacing.xs,
                children: [
                  SizedBox(height: Spacing.sm),
                  for (final (i, d) in widget.destinations.indexed)
                    _item(
                      index: i,
                      icon: d.icon,
                      label: d.label(l10n),
                      selected: i == widget.selectedIndex,
                      shape: shape,
                      fill: theme.indicatorColor ?? colors.secondaryContainer,
                      iconTheme: i == widget.selectedIndex
                          ? selectedIcon
                          : unselectedIcon,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item({
    required int index,
    required IconData icon,
    required String label,
    required bool selected,
    required ShapeBorder shape,
    required Color fill,
    required IconThemeData iconTheme,
  }) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        // The Material's shape clips the ripple to the square.
        child: Material(
          color: selected ? fill : Colors.transparent,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            focusNode: _nodes[index],
            customBorder: shape,
            onTap: () => widget.onSelected(index),
            child: SizedBox.square(
              dimension: _itemSize,
              child: IconTheme.merge(data: iconTheme, child: Icon(icon)),
            ),
          ),
        ),
      ),
    );
  }
}
