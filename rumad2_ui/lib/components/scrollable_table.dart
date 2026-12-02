import 'package:material_ui/material_ui.dart';

/// Centers a table when it fits and scrolls it horizontally when it doesn't.
///
/// With [fillWidth], the table is also stretched to the available width; the
/// table then lays its columns out from that width instead of its natural
/// size. Without it, the table keeps its natural width and scrolls only when
/// wider than the space.
class ScrollableTable extends StatelessWidget {
  const ScrollableTable({
    super.key,
    required this.table,
    this.fillWidth = false,
  });

  final Widget table;
  final bool fillWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: fillWidth
            ? ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: Center(child: table),
              )
            : table,
      ),
    );
  }
}
