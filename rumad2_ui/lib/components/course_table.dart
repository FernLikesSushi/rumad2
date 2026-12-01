import 'package:material_ui/material_ui.dart';

import 'layout.dart';

/// One [CourseTable] column: its header and how to show a row's value.
class CourseColumn<T> {
  const CourseColumn(
    this.label,
    this.cell, {
    this.numeric = false,
    this.flex = 1,
  });

  final String label;
  final Widget Function(T row) cell;
  final bool numeric;

  /// Share of the leftover width this column gets in a [CourseTable.stretch]
  /// table, where text columns flex instead of taking their natural width.
  final int flex;
}

/// Rows of sections: cards below [Breakpoint.sm], a table from there up.
/// [action] adds a button to each row (add, remove), at the end of the
/// table row or passed to [card].
class CourseTable<T> extends StatelessWidget {
  const CourseTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.card,
    this.action,
    this.stretch = false,
  });

  final List<T> rows;
  final List<CourseColumn<T>> columns;
  final Widget Function(T row, Widget? action) card;
  final Widget Function(T row)? action;

  /// Fill the available horizontal space: each column flexes, no horizontal
  /// scrolling. Use when the table should span its container edge-to-edge
  /// instead of sitting at its natural intrinsic width.
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    final action = this.action;

    // slightly larger than medium
    if (MediaQuery.sizeOf(context).width < (Breakpoint.md)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.sm,
        children: [for (final row in rows) card(row, action?.call(row))],
      );
    }

    if (stretch) {
      // The flexed Table needs a bounded width, and it fills whatever it
      // gets, so it can never exceed the screen: long content (schedules,
      // professor names) wraps inside its column instead of overflowing.
      return LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: _stretchedTable(context),
        ),
      );
    }

    final zebra = Theme.of(context).colorScheme.surfaceContainerLow;
    final table = DataTable(
      columns: [
        for (final c in columns)
          DataColumn(label: Text(c.label), numeric: c.numeric),
        if (action != null) const DataColumn(label: SizedBox.shrink()),
      ],
      rows: [
        for (final (i, row) in rows.indexed)
          DataRow(
            color: WidgetStatePropertyAll(i.isOdd ? zebra : null),
            cells: [
              for (final c in columns) DataCell(c.cell(row)),
              if (action != null) DataCell(action(row)),
            ],
          ),
      ],
    );
    // Center when it fits, scroll horizontally when it doesn't.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Center(child: table),
        ),
      ),
    );
  }

  Widget _stretchedTable(BuildContext context) {
    final theme = Theme.of(context);
    final action = this.action;
    final zebra = theme.colorScheme.surfaceContainerLow;
    final lineColor = theme.colorScheme.outlineVariant;
    final headingStyle =
        theme.textTheme.titleSmall ?? theme.textTheme.bodyMedium!;
    final cellStyle = theme.textTheme.bodyMedium!;

    TableCell headerCell(String label, {bool numeric = false}) => TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.md,
        ),
        child: Text(
          label,
          style: headingStyle,
          textAlign: numeric ? TextAlign.right : TextAlign.left,
        ),
      ),
    );

    TableCell dataCell(Widget child, {bool numeric = false}) => TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.sm,
        ),
        child: Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          // Text in a flexed column wraps within its share of the width;
          // merge the cell style so it also inherits the table's defaults.
          child: DefaultTextStyle.merge(
            softWrap: true,
            overflow: TextOverflow.visible,
            style: cellStyle,
            child: child,
          ),
        ),
      ),
    );

    return Table(
      columnWidths: {
        for (final (i, c) in columns.indexed)
          i: c.numeric
              ? const IntrinsicColumnWidth()
              : FlexColumnWidth(c.flex.toDouble()),
        if (action != null) columns.length: const IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: lineColor),
        top: BorderSide(color: lineColor),
        bottom: BorderSide(color: lineColor),
      ),
      children: [
        TableRow(
          children: [
            for (final c in columns) headerCell(c.label, numeric: c.numeric),
            if (action != null) headerCell(''),
          ],
        ),
        for (final (i, row) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(color: i.isOdd ? zebra : null),
            children: [
              for (final c in columns)
                dataCell(c.cell(row), numeric: c.numeric),
              if (action != null) dataCell(action(row)),
            ],
          ),
      ],
    );
  }
}
