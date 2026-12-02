import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../course_link.dart';
import '../layout.dart';
import '../menu_icons.dart';
import '../option_buttons.dart';
import '../scrollable_table.dart';
import '../stat_tile.dart';
import '../tag.dart';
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
          options: _options(l10n),
          busy: busy,
          onChoose: (key) =>
              runSession(context, ref, (s) => s.select(key: key)),
          menu: const IconMenu.curriculum(),
          hideKey: true,
        ),
      ],
    );
  }

  /// The screen's footer options without "F" (the shared exit control) and
  /// in the remote's order: Previous, Next, Last.
  List<MenuOption> _options(AppLocalizations l10n) {
    const order = ['A', 'P', 'U'];
    int rank(String key) =>
        order.contains(key) ? order.indexOf(key) : order.length;
    return [
      for (final o in screen.options)
        if (o.key != 'F')
          MenuOption(key: o.key, label: l10n.remoteLabel(o.label)),
    ]..sort((a, b) => rank(a.key).compareTo(rank(b.key)));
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
    return switch (page) {
      CurriculumPage_Year(:final year, :final first, :final second) =>
        _yearPage(context, l10n, year, first, second),
      CurriculumPage_NotUsed(:final courses) => _coursePage(
        context,
        l10n.curriculumPagesNotUsed,
        _CurriculumCourseTable(courses: courses),
      ),
      CurriculumPage_NotTaken(:final courses) => _coursePage(
        context,
        l10n.curriculumPagesNotTaken,
        _PendingCourseTable(courses: courses),
      ),
      CurriculumPage_Summary(:final field0) => _SummaryView(summary: field0),
    };
  }

  Widget _yearPage(
    BuildContext context,
    AppLocalizations l10n,
    String year,
    List<CurriculumCourse> first,
    List<CurriculumCourse> second,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.curriculumYear(year),
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.sm),
        _semesters(context, l10n, first, second),
      ],
    );
  }

  /// Side-by-side on wide windows (matches Solid's `lg:grid-cols-2`);
  /// stacked below.
  Widget _semesters(
    BuildContext context,
    AppLocalizations l10n,
    List<CurriculumCourse> first,
    List<CurriculumCourse> second,
  ) {
    final theme = Theme.of(context);
    final semesters = [
      (l10n.curriculumSemestersFirst, first),
      (l10n.curriculumSemestersSecond, second),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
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
    );
  }

  Widget _coursePage(BuildContext context, String title, Widget table) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.sm),
        table,
      ],
    );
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
    return ScrollableTable(fillWidth: true, table: table);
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
    CourseStatus_Graded(:final grade) => Tag(
      label: grade,
      background: Theme.of(context).colorScheme.surfaceContainerHighest,
      textStyle: Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontWeight: FontWeight.w600),
    ),
    CourseStatus_Enrolled() => Tag(
      label: context.l10n.curriculumStatusEnrolled,
      background: Theme.of(context).colorScheme.primaryContainer,
      foreground: Theme.of(context).colorScheme.onPrimaryContainer,
      textStyle: Theme.of(context).textTheme.labelSmall,
    ),
    CourseStatus_Pending() => Text(
      context.l10n.curriculumStatusPending,
      style: TextStyle(color: Theme.of(context).disabledColor),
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
    return ScrollableTable(fillWidth: true, table: table);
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
              StatTile(label: label, value: '$value'),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(l10n.curriculumPagesIndices, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        ScrollableTable(
          table: DataTable(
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
      child: Tag(
        label: category,
        background: theme.colorScheme.surfaceContainerHigh,
        radius: 4,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        textStyle: const TextStyle(),
      ),
    );
  }
}
