import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../src/rust/api/mirror_types.dart';
import '../course_section_card.dart';
import '../course_table.dart';
import '../layout.dart';
import '../week_calendar.dart';

/// Faithful port of Solid's ConfirmedSchedule: a table of enrolled courses
/// plus a calendar view of their meetings.
class ConfirmedScheduleScreenView extends StatelessWidget {
  const ConfirmedScheduleScreenView({super.key, required this.screen});

  final ConfirmedScheduleScreen screen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final events = [
      for (final c in screen.courses)
        CalendarEvent(
          label: '${c.course} ${c.section}',
          meetings: c.meetings,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.confirmedScheduleTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: Spacing.sm),
        CourseTable<ConfirmedCourse>(
          rows: screen.courses,
          stretch: true,
          columns: [
            CourseColumn(
              l10n.confirmedScheduleColumnsCourse,
              (c) => Text(c.course),
            ),
            CourseColumn(
              l10n.confirmedScheduleColumnsSection,
              (c) => Text(c.section),
            ),
            CourseColumn(
              l10n.confirmedScheduleColumnsCredits,
              (c) => Text('${c.credits}'),
              numeric: true,
            ),
            CourseColumn(
              l10n.confirmedScheduleColumnsRoom,
              (c) => Text(c.room),
            ),
            CourseColumn(
              l10n.confirmedScheduleColumnsProfessor,
              (c) => Text(c.professor),
            ),
          ],
          card: (c, action) => CourseSectionCard(
            courseCode: c.course,
            section: c.section,
            room: c.room,
            schedule: '',
            credits: c.credits,
            professor: c.professor,
            action: action,
          ),
        ),
        const SizedBox(height: Spacing.md),
        WeekCalendar(events: events),
      ],
    );
  }
}
