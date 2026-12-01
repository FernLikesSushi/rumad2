import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../course_link.dart';
import '../layout.dart';
import '../menu_icons.dart';
import '../option_buttons.dart';
import '_actions.dart';

/// Faithful port of Solid's Curriculum screen: year grid / not used / not
/// taken / summary pages above the Previous/Next/Last pagination buttons.
class CurriculumScreenView extends ConsumerWidget {
  const CurriculumScreenView({super.key, required this.screen});

  final CurriculumScreen screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);

    // "F" (Finalizar) is the shared exit control's job. Order: Previous,
    // Next, Last (the remote footer lists Next first).
    const order = ['A', 'P', 'U'];
    int rank(String key) =>
        order.contains(key) ? order.indexOf(key) : order.length;
    final options = [
      for (final o in screen.options)
        if (o.key != 'F')
          MenuOption(key: o.key, label: l10n.remoteLabel(o.label)),
    ]..sort((a, b) => rank(a.key).compareTo(rank(b.key)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.curriculumTitle,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.md),
        _pageBody(context, screen.page, l10n),
        const SizedBox(height: Spacing.md),
        OptionButtons(
          options: options,
          busy: busy,
          onChoose: (key) =>
              runSession(context, ref, (s) => s.select(key: key)),
          menu: const IconMenu.curriculum(),
          hideKey: true,
        ),
      ],
    );
  }

  Widget _semesterSection(
    ThemeData theme,
    String label,
    List<CurriculumCourse> courses,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.xs),
        _CurriculumCourseTable(courses: courses),
      ],
    );
  }

  Widget _pageBody(
    BuildContext context,
    CurriculumPage page,
    AppLocalizations l10n,
  ) {
    final theme = Theme.of(context);
    return switch (page) {
      CurriculumPage_Year(:final year, :final first, :final second) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.curriculumYear(year),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.sm),
          // Side-by-side on wide windows (matches Solid's `lg:grid-cols-2`);
          // stacked below.
          LayoutBuilder(
            builder: (context, constraints) {
              final semesters = [
                (l10n.curriculumSemestersFirst, first),
                (l10n.curriculumSemestersSecond, second),
              ];
              if (constraints.maxWidth < Breakpoint.lg) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (label, courses) in semesters) ...[
                      _semesterSection(theme, label, courses),
                      const SizedBox(height: Spacing.md),
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, (label, courses)) in semesters.indexed) ...[
                    if (i > 0) const SizedBox(width: Spacing.md),
                    Expanded(child: _semesterSection(theme, label, courses)),
                  ],
                ],
              );
            },
          ),
        ],
      ),
      CurriculumPage_NotUsed(:final courses) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.curriculumPagesNotUsed,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.sm),
          _CurriculumCourseTable(courses: courses),
        ],
      ),
      CurriculumPage_NotTaken(:final courses) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.curriculumPagesNotTaken,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Spacing.sm),
          _PendingCourseTable(courses: courses),
        ],
      ),
      CurriculumPage_Summary(:final field0) => _SummaryView(summary: field0),
    };
  }
}

class _CurriculumCourseTable extends StatelessWidget {
  const _CurriculumCourseTable({required this.courses});

  final List<CurriculumCourse> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zebra = Theme.of(context).colorScheme.surfaceContainerLow;
    final table = DataTable(
      columns: [
        const DataColumn(label: SizedBox(width: 24)),
        DataColumn(label: Text(l10n.curriculumColumnsCourse)),
        DataColumn(label: Text(l10n.curriculumColumnsCredits), numeric: true),
        DataColumn(label: Text(l10n.curriculumColumnsSection)),
        DataColumn(label: Text(l10n.curriculumColumnsGrade)),
        DataColumn(
          label: Text(l10n.curriculumColumnsHonorPoints),
          numeric: true,
        ),
        DataColumn(label: Text(l10n.curriculumColumnsTerm)),
      ],
      rows: [
        for (final (i, c) in courses.indexed)
          DataRow(
            color: WidgetStatePropertyAll(i.isOdd ? zebra : null),
            cells: [
              DataCell(_CategoryMarker(category: c.category)),
              DataCell(CourseLink(course: c.course)),
              DataCell(Text('${c.credits}')),
              DataCell(Text(_section(c.status))),
              DataCell(_gradeCell(context, c.status)),
              DataCell(Text(_honorPoints(c.status))),
              DataCell(Text(l10n.remoteTerm(_term(c.status)))),
            ],
          ),
      ],
    );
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

  String _section(CourseStatus s) => switch (s) {
    CourseStatus_Graded(:final section) => section,
    CourseStatus_Enrolled(:final section) => section,
    _ => '',
  };

  String _honorPoints(CourseStatus s) => switch (s) {
    CourseStatus_Graded(:final honorPoints) => '$honorPoints',
    _ => '',
  };

  String _term(CourseStatus s) => switch (s) {
    CourseStatus_Graded(:final term) => term,
    _ => '',
  };

  Widget _gradeCell(BuildContext context, CourseStatus s) => switch (s) {
    CourseStatus_Graded(:final grade) => _GradeChip(label: grade),
    CourseStatus_Enrolled() => _EnrolledChip(
      label: context.l10n.curriculumStatusEnrolled,
    ),
    CourseStatus_Pending() => Opacity(
      opacity: 0.5,
      child: Text(context.l10n.curriculumStatusPending),
    ),
    CourseStatus_Note(:final text) => Text(text),
  };
}

class _PendingCourseTable extends StatelessWidget {
  const _PendingCourseTable({required this.courses});

  final List<PendingCourse> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zebra = Theme.of(context).colorScheme.surfaceContainerLow;
    final table = DataTable(
      columns: [
        const DataColumn(label: SizedBox(width: 24)),
        DataColumn(label: Text(l10n.curriculumColumnsCourse)),
        DataColumn(label: Text(l10n.curriculumColumnsCredits), numeric: true),
      ],
      rows: [
        for (final (i, c) in courses.indexed)
          DataRow(
            color: WidgetStatePropertyAll(i.isOdd ? zebra : null),
            cells: [
              DataCell(_CategoryMarker(category: c.category)),
              DataCell(CourseLink(course: c.course)),
              DataCell(Text('${c.credits}')),
            ],
          ),
      ],
    );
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
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({required this.summary});

  final CurriculumSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = summary.credits;
    final tiles = [
      (l10n.curriculumCreditsCurriculum, c.curriculum),
      (l10n.curriculumCreditsApproved, c.approved),
      (l10n.curriculumCreditsRemaining, c.remaining),
      (l10n.curriculumCreditsEnrolled, c.enrolled),
    ];
    final zebra = theme.colorScheme.surfaceContainerLow;
    final rows = [
      (l10n.curriculumIndicesMajor, summary.indices.major),
      (l10n.curriculumIndicesGraduation, summary.indices.graduation),
      (l10n.curriculumIndicesGeneral, summary.indices.general),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.curriculumPagesSummary, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            for (final (label, value) in tiles)
              _StatTile(label: label, value: '$value'),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(l10n.curriculumPagesIndices, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              const DataColumn(label: Text('')),
              DataColumn(
                label: Text(l10n.curriculumColumnsCredits),
                numeric: true,
              ),
              DataColumn(
                label: Text(l10n.curriculumColumnsHonorPoints),
                numeric: true,
              ),
              DataColumn(label: Text(l10n.curriculumColumnsGpa), numeric: true),
            ],
            rows: [
              for (final (i, (label, idx)) in rows.indexed)
                DataRow(
                  color: WidgetStatePropertyAll(i.isOdd ? zebra : null),
                  cells: [
                    DataCell(Text(label)),
                    DataCell(Text('${idx.credits}')),
                    DataCell(Text('${idx.honorPoints}')),
                    DataCell(Text(idx.gpa.toStringAsFixed(2))),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(Spacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      constraints: const BoxConstraints(minWidth: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.headlineSmall),
        ],
      ),
    );
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EnrolledChip extends StatelessWidget {
  const _EnrolledChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _CategoryMarker extends StatelessWidget {
  const _CategoryMarker({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    if (category.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final meaning = [
      for (final ch in category.split('')) l10n.curriculumCategory(ch) ?? ch,
    ].join(', ');
    final theme = Theme.of(context);
    return Tooltip(
      message: meaning,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(category, style: const TextStyle()),
      ),
    );
  }
}
