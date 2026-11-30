import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'course_link.dart';
import 'layout.dart';
import 'room_link.dart';

/// One section as a card: the phone-width stand-in for a table row.
/// [action] is the row's button (add, remove).
class CourseSectionCard extends StatelessWidget {
  const CourseSectionCard({
    super.key,
    required this.section,
    required this.room,
    required this.schedule,
    required this.credits,
    this.professor,
    this.courseCode,
    this.available,
    this.capacity,
    this.action,
  });

  final String section;
  final String room;
  final String schedule;
  final int credits;
  final String? professor;

  /// Shown before the section when the list mixes courses (class profiles).
  final String? courseCode;

  /// Seats left out of [capacity]; only live search results have them.
  final int? available;
  final int? capacity;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final (available, capacity, courseCode) = (
      this.available,
      this.capacity,
      this.courseCode,
    );

    // "QUIM3001 010 · Q-114": course code and room only when known, each
    // linking to its syllabus or map.
    final heading = DefaultTextStyle.merge(
      style: theme.textTheme.titleSmall,
      child: Wrap(
        spacing: Spacing.xs,
        children: [
          if (courseCode != null) CourseLink(course: courseCode),
          Text(section),
          if (room.isNotEmpty) ...[const Text('·'), RoomLink(room: room)],
        ],
      ),
    );

    // What, where and when.
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading,
        Text(schedule, style: muted),
      ],
    );

    // Seats left: primary while open, error when full.
    final seats = available == null || capacity == null
        ? null
        : Badge(
            backgroundColor: available > 0
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            label: Text(
              '$available/$capacity ${l10n.courseResultsColumnsAvailable}',
            ),
          );

    final professorText = Text(
      professor ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final creditsText = Text(
      '$credits ${l10n.classProfileColumnsCredits}',
      style: muted,
    );

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.xs,
          children: [
            // Details on the left; seats and the action on the right.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.sm,
              children: [
                Expanded(child: details),
                ?seats,
                ?action,
              ],
            ),
            // Professor gives way to credits when space runs out.
            Row(
              spacing: Spacing.sm,
              children: [
                Expanded(child: professorText),
                creditsText,
              ],
            ),
          ],
        ),
      ),
    );
  }
}
