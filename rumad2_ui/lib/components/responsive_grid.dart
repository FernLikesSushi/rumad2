import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// Lays [children] out in equal-width columns: [columns] on small screens,
/// [mdColumns] from [Breakpoint.md] up. Each row is as tall as its
/// own content, so items can differ in height.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.columns = 1,
    this.mdColumns = 2,
    this.spacing = Spacing.md,
    this.runSpacing,
  });

  final List<Widget> children;
  final int columns;
  final int mdColumns;

  /// Gap between columns.
  final double spacing;

  /// Gap between rows; defaults to [spacing].
  final double? runSpacing;

  @override
  Widget build(BuildContext context) {
    final count = MediaQuery.sizeOf(context).width >= Breakpoint.md
        ? mdColumns
        : columns;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - spacing * (count - 1)) / count;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing ?? spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
