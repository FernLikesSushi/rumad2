import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../src/rust/api/mirror_types.dart';
import 'menu_icons.dart';
import 'responsive_grid.dart';
import 'tile_button.dart';

/// Responsive grid of option buttons — one column on phones, two from
/// [Breakpoint.md] up — rendered as the same [TileButton]s the launcher
/// uses, so menus visually match the rest of the app. The clicked tile
/// shows a spinner in place of its icon until [busy] returns to false.
class OptionButtons extends StatefulWidget {
  const OptionButtons({
    super.key,
    required this.options,
    required this.busy,
    required this.onChoose,
    required this.menu,
    this.hideKey = false,
  });

  final List<MenuOption> options;
  final bool busy;
  final void Function(String key) onChoose;
  final IconMenu menu;

  /// Hide the key hint for action-code menus (A/B/C/H/S) where the letter
  /// isn't meaningful on its own — the title alone carries the action.
  final bool hideKey;

  @override
  State<OptionButtons> createState() => _OptionButtonsState();
}

class _OptionButtonsState extends State<OptionButtons> {
  /// The option whose press is still in flight; null when nothing's
  /// pending. Cleared when [OptionButtons.busy] flips back to false.
  String? _pending;

  @override
  void didUpdateWidget(covariant OptionButtons oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.busy && _pending != null) {
      setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      children: [
        for (final o in widget.options)
          TileButton(
            icon: iconFor(widget.menu, o.key) ?? LucideIcons.chevronRight,
            title: o.label,
            subtitle: widget.hideKey ? null : o.key,
            loading: _pending == o.key && widget.busy,
            onPressed: widget.busy
                ? null
                : () {
                    setState(() => _pending = o.key);
                    widget.onChoose(o.key);
                  },
            minHeight: TileButton.compactHeight,
          ),
      ],
    );
  }
}
