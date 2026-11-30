import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../src/rust/api/mirror_types.dart';
import '../layout.dart';

/// Phase 2: period × day table. [WeekCalendar] needs structured [Meeting]s
/// which the backend doesn't send for this screen, so this is a DataTable.
class WeeklyScheduleScreenView extends StatelessWidget {
  const WeeklyScheduleScreenView({super.key, required this.screen});

  final WeeklyScheduleScreen screen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final zebra = Theme.of(context).colorScheme.surfaceContainerLow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.weeklyScheduleTitle, style: text.titleLarge),
        const SizedBox(height: Spacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(l10n.weeklyScheduleColumnsPeriod)),
              for (final day in screen.days) DataColumn(label: Text(day)),
            ],
            rows: [
              for (final (i, row) in screen.rows.indexed)
                DataRow(
                  color: WidgetStatePropertyAll(i.isOdd ? zebra : null),
                  cells: [
                    DataCell(Text(row.period)),
                    for (final cell in row.days) DataCell(Text(cell)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
