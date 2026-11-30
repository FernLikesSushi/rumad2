import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        Theme,
        ColorScheme,
        ButtonStyle,
        CircularProgressIndicator,
        FilledButton,
        OutlinedButton,
        TextButton;

import 'layout.dart';

enum TileButtonVariant { filled, tonal, outlined, text }

/// A full-width button with a leading icon, a title and an optional
/// subtitle. Shows a spinner in place of the icon while [loading].
///
/// Material buttons center a single-line label. Getting this layout means
/// building the style, the icon/spinner swap and the two-line text by hand
/// for each one. This keeps that in one place, and keeps every variant the
/// same shape.
class TileButton extends StatelessWidget {
  const TileButton({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onPressed,
    this.loading = false,
    this.variant = TileButtonVariant.tonal,
    this.minHeight = defaultHeight,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onPressed;
  final bool loading;
  final TileButtonVariant variant;
  final double minHeight;

  static const defaultHeight = 64.0;

  /// For less prominent, single-purpose buttons.
  static const compactHeight = 48.0;

  static const _iconSize = 24.0;
  static const _radius = 12.0;

  /// Matches the button's fill: text on a filled tile uses that fill's own
  /// text color, since the default gray is meant for plain backgrounds.
  Color _subtitleColor(ColorScheme colors) => switch (variant) {
    TileButtonVariant.filled => colors.onPrimary,
    TileButtonVariant.tonal => colors.onSecondaryContainer,
    TileButtonVariant.outlined ||
    TileButtonVariant.text => colors.onSurfaceVariant,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = ButtonStyle(
      alignment: Alignment.centerLeft,
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(minHeight)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
      ),
    );
    final subtitle = this.subtitle;

    //
    final child = Row(
      spacing: Spacing.sm,
      children: [
        // hide icon when loading
        SizedBox.square(
          dimension: _iconSize,
          child: loading
              ? const CircularProgressIndicator(strokeWidth: 2.5)
              : Icon(icon),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _subtitleColor(theme.colorScheme),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return switch (variant) {
      TileButtonVariant.filled => FilledButton(
        style: style,
        onPressed: onPressed,
        child: child,
      ),
      TileButtonVariant.tonal => FilledButton.tonal(
        style: style,
        onPressed: onPressed,
        child: child,
      ),
      TileButtonVariant.outlined => OutlinedButton(
        style: style,
        onPressed: onPressed,
        child: child,
      ),
      TileButtonVariant.text => TextButton(
        style: style,
        onPressed: onPressed,
        child: child,
      ),
    };
  }
}
