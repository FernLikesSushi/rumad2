import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../src/rust/api/mirror_types.dart';
import '../layout.dart';
import '../week_calendar.dart';

/// The student's schedule plotted on a [WeekCalendar].
class WeeklyScheduleScreenView extends StatelessWidget {
  const WeeklyScheduleScreenView({super.key, required this.screen});

  final WeeklyScheduleScreen screen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(context.l10n.weeklyScheduleTitle, style: text.titleLarge),
        const SizedBox(height: Spacing.sm),
        WeekCalendar(
          events: [
            for (final c in screen.courses)
              CalendarEvent(label: c.label, meetings: c.meetings),
          ],
        ),
      ],
    );
  }
}
