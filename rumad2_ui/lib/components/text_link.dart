import 'package:material_ui/material_ui.dart';

/// Inline text that acts as a link: colored, underlined, with a pointer
/// cursor. Plain text when [onTap] is null.
class TextLink extends StatelessWidget {
  const TextLink({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
    this.tooltip,
  });

  final String text;
  final VoidCallback? onTap;

  /// Defaults to the primary color.
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    if (onTap == null) return Text(text);

    final color = this.color ?? Theme.of(context).colorScheme.primary;
    final link = Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Text(
            text,
            style: TextStyle(
              color: color,
              decoration: TextDecoration.underline,
              decorationColor: color,
            ),
          ),
        ),
      ),
    );
    final tooltip = this.tooltip;
    return tooltip == null ? link : Tooltip(message: tooltip, child: link);
  }
}
