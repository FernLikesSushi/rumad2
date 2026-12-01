import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../models/class_profile.dart';
import '../../provider/class_editor.dart';
import '../../src/rust/api/mirror_types.dart';
import '../app_toast.dart';
import '../course_link.dart';
import '../course_section_card.dart';
import '../course_table.dart';
import '../layout.dart';
import '../week_calendar.dart';

/// Faithful port of Solid's CourseResults:
/// - clickable course link header
/// - responsive sections table/cards with per-row "add to profile" action
/// - week calendar of the sections' meetings
class CourseResultsScreenView extends ConsumerWidget {
  const CourseResultsScreenView({super.key, required this.screen});

  final CourseResultsScreen screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final events = [
      for (final s in screen.sections)
        CalendarEvent(
          label: '${s.section} - ${s.professor}',
          meetings: s.meetings,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        DefaultTextStyle.merge(
          style: theme.textTheme.titleLarge ?? const TextStyle(),
          textAlign: TextAlign.center,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Spacing.xs,
            children: [
              CourseLink(course: screen.courseCode),
              Text('— ${screen.courseTitle}'),
            ],
          ),
        ),
        Text(
          l10n.remoteTerm(screen.term),
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.md),
        CourseTable<CourseSection>(
          rows: screen.sections,
          stretch: true,
          columns: [
            CourseColumn(
              l10n.courseResultsColumnsSection,
              (s) => Text(s.section),
            ),
            CourseColumn(
              l10n.courseResultsColumnsRoom,
              (s) => Text(s.room),
              flex: 2,
            ),
            CourseColumn(
              l10n.courseResultsColumnsSchedule,
              (s) => Text(s.schedule),
              flex: 3,
            ),
            CourseColumn(
              l10n.courseResultsColumnsCredits,
              (s) => Text('${s.credits}'),
              numeric: true,
            ),
            CourseColumn(
              l10n.courseResultsColumnsProfessor,
              (s) => Text(s.professor),
              flex: 4,
            ),
            CourseColumn(
              l10n.courseResultsColumnsCapacity,
              (s) => Text('${s.capacity}'),
              numeric: true,
            ),
            CourseColumn(
              l10n.courseResultsColumnsUsed,
              (s) => Text('${s.used}'),
              numeric: true,
            ),
            CourseColumn(
              l10n.courseResultsColumnsAvailable,
              (s) => Text('${s.available}'),
              numeric: true,
            ),
          ],
          card: (s, action) => CourseSectionCard(
            courseCode: screen.courseCode,
            section: s.section,
            room: s.room,
            schedule: s.schedule,
            credits: s.credits,
            professor: s.professor,
            available: s.available,
            capacity: s.capacity,
            action: action,
          ),
          action: (s) => _AddToProfileButton(
            course: Course(
              courseCode: screen.courseCode,
              section: s.section,
              room: s.room,
              schedule: s.schedule,
              credits: s.credits,
              professor: s.professor,
              meetings: s.meetings,
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        WeekCalendar(events: events, pxPerHour: 40),
      ],
    );
  }
}

class _AddToProfileButton extends ConsumerWidget {
  const _AddToProfileButton({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final editor = ref.watch(classEditorProvider);
    final enabled = editor.selectedProfile != null;
    final tooltip = enabled
        ? l10n.addToClassProfile(editor.selectedProfileName ?? '')
        : l10n.addToClassProfileDisabledHint;

    return Tooltip(
      message: tooltip,
      child: IconButton.filledTonal(
        tooltip: enabled ? null : tooltip,
        icon: const Icon(LucideIcons.plus, size: 16),
        onPressed: enabled
            ? () {
                ref.read(classEditorProvider.notifier).addCourse(course);
                showAppToast(
                  context,
                  l10n.addToClassProfile(editor.selectedProfileName ?? ''),
                );
              }
            : null,
      ),
    );
  }
}
