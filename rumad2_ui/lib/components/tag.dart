import 'package:material_ui/material_ui.dart';

/// A small rounded label: a grade, a status badge or a category marker.
class Tag extends StatelessWidget {
  const Tag({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.radius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    this.textStyle,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final double radius;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        label,
        style:
            textStyle?.copyWith(color: foreground) ??
            TextStyle(color: foreground),
      ),
    );
  }
}
