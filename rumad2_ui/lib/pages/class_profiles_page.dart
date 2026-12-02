import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../components/app_toast.dart';
import '../components/course_link.dart';
import '../components/course_section_card.dart';
import '../components/course_table.dart';
import '../components/labeled_text_field.dart';
import '../components/layout.dart';
import '../components/notice_dialog.dart';
import '../components/page_app_bar.dart';
import '../components/room_link.dart';
import '../components/time_block_editor.dart';
import '../components/week_calendar.dart';
import '../l10n/l10n.dart';
import '../models/class_profile.dart';
import '../provider/class_editor.dart';
import '../provider/credentials.dart';
import '../provider/enrollment.dart';
import '../src/rust/api/mirror_types.dart';
import '../util/id_number_formatter.dart';

enum _View { table, calendar }

/// Port of the Solid app's `ClassPreview`: pick, create, import and export
/// class profiles, and see a profile's courses as a table or a calendar.
///
/// Each section below watches only the part of [classEditorProvider] it
/// shows, so editing courses doesn't rebuild the picker or file buttons.
class ClassProfilesPage extends ConsumerStatefulWidget {
  const ClassProfilesPage({super.key});

  @override
  ConsumerState<ClassProfilesPage> createState() => _ClassProfilesPageState();
}

class _ClassProfilesPageState extends ConsumerState<ClassProfilesPage> {
  _View _view = _View.table;

  @override
  Widget build(BuildContext context) {
    final hasProfile = ref.watch(
      classEditorProvider.select((s) => s.selectedProfile != null),
    );

    return Scaffold(
      appBar: PageAppBar(title: context.l10n.navClassEditor),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.md),
        child: Center(
          child: Column(
            spacing: Spacing.md,
            children: [
              const _ProfilePicker(),
              const _FileActions(),
              if (!hasProfile)
                Text(context.l10n.classPreviewEmpty)
              else ...[
                _Toolbar(
                  view: _view,
                  onViewChanged: (v) => setState(() => _view = v),
                ),
                _Courses(view: _view),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

void _removeCourse(BuildContext context, WidgetRef ref, Course course) {
  if (ref.read(classEditorProvider.notifier).removeCourse(course)) {
    showAppToast(context, context.l10n.courseRemovedToast);
  }
}

/// Profile dropdown and the "new profile" button.
class _ProfilePicker extends ConsumerWidget {
  const _ProfilePicker();

  static const _width = 256.0;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final names = ref.read(classEditorProvider).profiles.keys;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NewProfileDialog(existingNames: names),
    );
    if (name != null) ref.read(classEditorProvider.notifier).create(name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(
      classEditorProvider.select((s) => s.selectedProfileName),
    );
    // Joined so the comparison is by value; a new list each time would
    // always look changed.
    final names = ref
        .watch(classEditorProvider.select((s) => s.profiles.keys.join('\n')))
        .split('\n')
        .where((n) => n.isNotEmpty);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Spacing.sm,
      children: [
        DropdownMenu<String>(
          // Rebuilt when the selection changes elsewhere (create, import).
          key: ValueKey(selected),
          width: _width,
          hintText: l10n.classPreviewPicker,
          initialSelection: selected,
          onSelected: ref.read(classEditorProvider.notifier).select,
          dropdownMenuEntries: [
            for (final name in names)
              DropdownMenuEntry(value: name, label: name),
          ],
        ),
        IconButton.filledTonal(
          tooltip: l10n.newProfileDialogTitle,
          onPressed: () => _create(context, ref),
          icon: const Icon(LucideIcons.plus),
        ),
      ],
    );
  }
}

/// Import and export buttons.
class _FileActions extends ConsumerWidget {
  const _FileActions();

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    try {
      final name = await ref
          .read(classEditorProvider.notifier)
          .importFromFile();
      if (name != null && context.mounted) {
        showAppToast(context, l10n.profileImported(name));
      }
    } catch (e) {
      if (context.mounted) {
        await showErrorDialog(context, l10n.profileImportFailed('$e'));
      }
    }
  }

  /// [context] is the export button's, so the iPad share sheet points at it.
  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final name = await ref
          .read(classEditorProvider.notifier)
          .exportSelected(shareOrigin: origin);
      if (name != null && context.mounted) {
        showAppToast(context, l10n.profileExported(name));
      }
    } catch (e) {
      if (context.mounted) {
        await showErrorDialog(context, l10n.profileExportFailed('$e'));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasProfile = ref.watch(
      classEditorProvider.select((s) => s.selectedProfile != null),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        OutlinedButton.icon(
          onPressed: () => _import(context, ref),
          icon: const Icon(LucideIcons.upload),
          label: Text(l10n.importProfile),
        ),
        Builder(
          builder: (context) => OutlinedButton.icon(
            onPressed: hasProfile ? () => _export(context, ref) : null,
            icon: const Icon(LucideIcons.download),
            label: Text(l10n.exportProfile),
          ),
        ),
      ],
    );
  }
}

/// View switch, credit total and "add section", above both views.
class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.view, required this.onViewChanged});

  final _View view;
  final ValueChanged<_View> onViewChanged;

  Future<void> _addSection(BuildContext context, WidgetRef ref) async {
    final existing = ref.read(classEditorProvider).selectedProfile?.courses;
    if (existing == null) return;
    final course = await showDialog<Course>(
      context: context,
      builder: (_) => _CustomSectionDialog(existing: existing),
    );
    if (course != null &&
        ref.read(classEditorProvider.notifier).addCourse(course) &&
        context.mounted) {
      showAppToast(context, context.l10n.courseAddedToast);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final credits = ref.watch(
      classEditorProvider.select((s) => s.selectedProfile?.totalCredits ?? 0),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Spacing.md,
      runSpacing: Spacing.sm,
      children: [
        SegmentedButton<_View>(
          segments: [
            ButtonSegment(
              value: _View.table,
              icon: const Icon(LucideIcons.table),
              label: Text(l10n.classPreviewViewTable),
            ),
            ButtonSegment(
              value: _View.calendar,
              icon: const Icon(LucideIcons.calendar),
              label: Text(l10n.classPreviewViewCalendar),
            ),
          ],
          selected: {view},
          onSelectionChanged: (s) => onViewChanged(s.single),
        ),
        Chip(label: Text('${l10n.totalCredits}: $credits')),
        FilledButton.tonalIcon(
          onPressed: () => _addSection(context, ref),
          icon: const Icon(LucideIcons.listPlus),
          label: Text(l10n.customSectionDialogTitle),
        ),
        FilledButton.icon(
          onPressed: () async {
            final courses = ref
                .read(classEditorProvider)
                .selectedProfile
                ?.courses;
            if (courses == null || courses.isEmpty) return;
            // Seed the runner here, not in the dialog's initState: dialog
            // routes build during the frame's build phase, and modifying a
            // provider then trips Riverpod's build-phase assertion.
            ref.read(enrollmentRunnerProvider.notifier).prepare(courses);
            await showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => const _EnrollDialog(),
            );
          },
          icon: const Icon(LucideIcons.graduationCap),
          label: Text(l10n.enrollAll),
        ),
      ],
    );
  }
}

/// The selected profile's courses, as a table or a calendar.
class _Courses extends ConsumerWidget {
  const _Courses({required this.view});

  final _View view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(
      classEditorProvider.select((s) => s.selectedProfile?.courses ?? const []),
    );
    return switch (view) {
      _View.table => _CoursesTable(courses: courses),
      _View.calendar => _calendar(context, ref, courses),
    };
  }

  Widget _calendar(BuildContext context, WidgetRef ref, List<Course> courses) {
    return WeekCalendar(
      events: [
        for (final c in courses)
          CalendarEvent(
            label: '${c.courseCode} ${c.section}',
            meetings: c.meetings,
            onRemove: () => _removeCourse(context, ref, c),
          ),
      ],
    );
  }
}

/// Shows the runner state seeded by the caller's `prepare` and drives
/// `enrollAll`; it needs no course list of its own.
class _EnrollDialog extends ConsumerStatefulWidget {
  const _EnrollDialog();

  @override
  ConsumerState<_EnrollDialog> createState() => _EnrollDialogState();
}

class _EnrollDialogState extends ConsumerState<_EnrollDialog> {
  Term _term = Term.firstSemester;
  bool _allowSectionChanges = false;
  final _id = TextEditingController();
  final _accessCode = TextEditingController();
  final _ssn = TextEditingController();
  DateTime? _birthDate;
  bool _editingCredentials = false;

  @override
  void dispose() {
    _id.dispose();
    _accessCode.dispose();
    _ssn.dispose();
    super.dispose();
  }

  String _termLabel(AppLocalizations l10n, Term term) => switch (term) {
    Term.firstSemester => l10n.enrollDialogTermsFirstSemester,
    Term.secondSemester => l10n.enrollDialogTermsSecondSemester,
    Term.firstSummer => l10n.enrollDialogTermsFirstSummer,
    Term.secondSummer => l10n.enrollDialogTermsSecondSummer,
  };

  void _saveCredentials() {
    final birth = _birthDate;
    if (_id.text.replaceAll(RegExp(r'\D'), '').isEmpty ||
        _accessCode.text.isEmpty ||
        _ssn.text.isEmpty ||
        birth == null) {
      return;
    }
    ref
        .read(studentCredentialsProvider.notifier)
        .save(
          Credentials(
            idNumber: _id.text.replaceAll(RegExp(r'\D'), ''),
            accessCode: _accessCode.text,
            ssnLast4: _ssn.text,
            birthDate:
                '${birth.month.toString().padLeft(2, '0')}'
                '${birth.day.toString().padLeft(2, '0')}'
                '${birth.year.toString().padLeft(4, '0')}',
          ),
        );
    setState(() => _editingCredentials = false);
  }

  Widget _statusBadge(AppLocalizations l10n, OperationStatus status) {
    final (label, color) = switch (status) {
      OperationStatus.pending => (l10n.enrollDialogStatusPending, null),
      OperationStatus.running => (l10n.enrollDialogStatusRunning, Colors.blue),
      OperationStatus.done => (l10n.enrollDialogStatusDone, Colors.green),
      OperationStatus.skipped => (l10n.enrollDialogStatusSkipped, null),
      OperationStatus.sectionConflict => (
        l10n.enrollDialogStatusSectionConflict,
        Colors.orange,
      ),
      OperationStatus.failed => (l10n.enrollDialogStatusFailed, Colors.red),
    };
    return Chip(
      label: status == OperationStatus.running
          // A live batch feeds Running updates as the remote works, so the
          // spinner marks the operation being enrolled right now.
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.xs,
              children: [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                ),
                Text(label),
              ],
            )
          : Text(label),
      side: color == null ? null : BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enrollment = ref.watch(enrollmentRunnerProvider);
    final hasCredentials = ref.watch(
      studentCredentialsProvider.select((c) => c != null),
    );

    // A failed run's message gets a dialog too: the per-row lines are easy
    // to miss, and an unexplained "everything failed" deserves a voice.
    ref.listen(enrollmentRunnerProvider, (_, next) {
      if (next.status != EnrollmentStatus.failed) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showNoticeDialog(
          context: context,
          title: l10n.errorTitle,
          message: _failureReason(l10n, next),
        );
      });
    });

    return AlertDialog(
      title: Text(l10n.enrollDialogTitle),
      scrollable: true,
      content: _dialogContent(context, l10n, enrollment, hasCredentials),
      actions: _dialogActions(l10n, hasCredentials, enrollment.isRunning),
    );
  }

  /// The failure text for [enrollment], phrased when the cause is known.
  /// The flow gives up with "still on SelectPeriod..." when the chosen
  /// term isn't in the remote's period menu at all — the term simply isn't
  /// offered for enrollment right now.
  String _failureReason(AppLocalizations l10n, EnrollmentState enrollment) {
    final message = enrollment.message ?? '';
    if (message.contains('still on SelectPeriod')) {
      return l10n.enrollDialogTermUnavailable(_termLabel(l10n, _term));
    }
    return message;
  }

  Widget _dialogContent(
    BuildContext context,
    AppLocalizations l10n,
    EnrollmentState enrollment,
    bool hasCredentials,
  ) {
    final statusMessage = _statusMessage(l10n, enrollment);
    return SizedBox(
      width: ContentWidth.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.sm,
        children: [
          _termSelector(l10n, enrollment.isRunning),
          _sectionChangesToggle(l10n, enrollment.isRunning),
          _credentialsSection(context, l10n, enrollment, hasCredentials),
          if (statusMessage != null) Text(statusMessage),
          if (enrollment.showsOverallProgress)
            _overallProgress(l10n, enrollment),
          ..._progressRows(context, l10n, enrollment.progress),
        ],
      ),
    );
  }

  /// Section conflicts (an add of a course already enrolled in another
  /// section) stay untouched unless this is on.
  Widget _sectionChangesToggle(AppLocalizations l10n, bool running) {
    return Row(
      children: [
        Expanded(child: Text(l10n.enrollDialogAllowSectionChanges)),
        Switch(
          value: _allowSectionChanges,
          onChanged: running
              ? null
              : (value) => setState(() => _allowSectionChanges = value),
        ),
      ],
    );
  }

  /// Overall bar: indeterminate while the remote is still navigating toward
  /// Matricula (no operation left Pending yet), then the settled fraction as
  /// updates land. Restarts with each attempt, whose number the status
  /// message above shows.
  Widget _overallProgress(AppLocalizations l10n, EnrollmentState enrollment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.xs,
      children: [
        if (enrollment.overallProgress != null)
          Text(
            l10n.enrollDialogProgress(
              enrollment.resolvedCount,
              enrollment.progress.length,
            ),
            textAlign: TextAlign.right,
          ),
        LinearProgressIndicator(value: enrollment.overallProgress),
      ],
    );
  }

  String? _statusMessage(AppLocalizations l10n, EnrollmentState enrollment) {
    return switch (enrollment.status) {
      EnrollmentStatus.idle => null,
      EnrollmentStatus.running => l10n.enrollDialogAttempt(
        enrollment.attempt,
        EnrollmentRunner.maxAttempts,
      ),
      EnrollmentStatus.done => l10n.enrollDialogDone,
      EnrollmentStatus.failed => l10n.enrollDialogFailed(
        _failureReason(l10n, enrollment),
      ),
      EnrollmentStatus.credentialsRejected =>
        l10n.enrollDialogCredentialsRejected,
    };
  }

  Widget _termSelector(AppLocalizations l10n, bool running) {
    return DropdownMenu<Term>(
      enabled: !running,
      expandedInsets: EdgeInsets.zero,
      label: Text(l10n.enrollDialogTerm),
      initialSelection: _term,
      onSelected: (term) {
        if (term != null) setState(() => _term = term);
      },
      dropdownMenuEntries: [
        for (final term in Term.values)
          DropdownMenuEntry(value: term, label: _termLabel(l10n, term)),
      ],
    );
  }

  Widget _credentialsSection(
    BuildContext context,
    AppLocalizations l10n,
    EnrollmentState enrollment,
    bool hasCredentials,
  ) {
    final showForm = !hasCredentials || _editingCredentials;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.sm,
      children: [
        Text(
          l10n.enrollDialogCredentials,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (showForm)
          _credentialForm(
            context,
            l10n,
            enrollment.isRunning,
            enrollment.status == EnrollmentStatus.credentialsRejected,
          )
        else
          _savedCredentials(l10n, enrollment.isRunning),
      ],
    );
  }

  Widget _credentialForm(
    BuildContext context,
    AppLocalizations l10n,
    bool running,
    bool credentialsRejected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Spacing.sm,
      children: [
        if (credentialsRejected)
          Text(
            l10n.enrollDialogCredentialsRejected,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        LabeledTextField(
          controller: _id,
          enabled: !running,
          label: l10n.loginFieldsIdNumberLabel,
          keyboardType: TextInputType.number,
          inputFormatters: [IdNumberFormatter()],
          border: null,
        ),
        LabeledTextField(
          controller: _accessCode,
          enabled: !running,
          label: l10n.loginFieldsAccessCodeLabel,
          obscure: true,
          keyboardType: TextInputType.number,
          border: null,
        ),
        LabeledTextField(
          controller: _ssn,
          enabled: !running,
          label: l10n.loginFieldsSsnLast4Label,
          obscure: true,
          keyboardType: TextInputType.number,
          border: null,
        ),
        _birthDateField(context, l10n, running),
        FilledButton(
          onPressed: running ? null : _saveCredentials,
          child: Text(l10n.enrollDialogSaveCredentials),
        ),
      ],
    );
  }

  Widget _birthDateField(
    BuildContext context,
    AppLocalizations l10n,
    bool running,
  ) {
    final birthDate = _birthDate;
    final label = birthDate == null
        ? l10n.loginFieldsBirthDateHint
        : '${birthDate.month.toString().padLeft(2, '0')}/'
              '${birthDate.day.toString().padLeft(2, '0')}/'
              '${birthDate.year}';

    return InkWell(
      onTap: running ? null : () => _pickBirthDate(context),
      child: InputDecorator(
        decoration: InputDecoration(labelText: l10n.loginFieldsBirthDateLabel),
        child: Text(label),
      ),
    );
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDate: _birthDate ?? DateTime(now.year - 20),
    );
    if (picked != null && mounted) {
      setState(() => _birthDate = picked);
    }
  }

  Widget _savedCredentials(AppLocalizations l10n, bool running) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.enrollDialogCredentialsSaved),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: running
                  ? null
                  : () => setState(() => _editingCredentials = true),
              child: Text(l10n.enrollDialogChangeCredentials),
            ),
            TextButton(
              onPressed: running
                  ? null
                  : () {
                      ref.read(studentCredentialsProvider.notifier).forget();
                      setState(() {});
                    },
              child: Text(l10n.enrollDialogForgetCredentials),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _progressRows(
    BuildContext context,
    AppLocalizations l10n,
    List<OperationProgress> progress,
  ) {
    return [for (final item in progress) _progressRow(context, l10n, item)];
  }

  Widget _progressRow(
    BuildContext context,
    AppLocalizations l10n,
    OperationProgress item,
  ) {
    final conflict = item.status == OperationStatus.sectionConflict;
    final details =
        item.message != null &&
        (item.status == OperationStatus.failed || conflict);
    return Row(
      children: [
        Expanded(
          child: Text(
            '${item.operation.courseCode} · ${item.operation.section}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        // A failure's reason, or a conflict's detail, opens on demand:
        // remote messages are longer than a row can show. A conflict gets
        // a warning triangle — the course was left untouched.
        if (details)
          IconButton(
            icon: Icon(
              conflict ? LucideIcons.triangleAlert : LucideIcons.info,
              color: conflict ? Colors.orange : null,
            ),
            tooltip: l10n.enrollDialogErrorDetails,
            visualDensity: VisualDensity.compact,
            onPressed: () => showNoticeDialog(
              context: context,
              title: conflict
                  ? '${item.operation.courseCode} · ${item.operation.section}'
                  : l10n.enrollDialogError(item.operation.courseCode),
              message: item.message!,
            ),
          ),
        _statusBadge(l10n, item.status),
      ],
    );
  }

  List<Widget> _dialogActions(
    AppLocalizations l10n,
    bool hasCredentials,
    bool running,
  ) {
    return [
      TextButton(
        onPressed: running ? null : () => Navigator.of(context).pop(),
        child: Text(l10n.enrollDialogClose),
      ),
      FilledButton(
        onPressed: !hasCredentials || running
            ? null
            : () => ref
                  .read(enrollmentRunnerProvider.notifier)
                  .enrollAll(_term, allowSectionChanges: _allowSectionChanges),
        child: Text(l10n.enrollDialogStart),
      ),
    ];
  }
}

class _CoursesTable extends ConsumerWidget {
  const _CoursesTable({required this.courses});

  final List<Course> courses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return CourseTable<Course>(
      rows: courses,
      stretch: true,
      columns: [
        CourseColumn(
          l10n.classProfileColumnsCourse,
          (c) => CourseLink(course: c.courseCode),
        ),
        CourseColumn(l10n.classProfileColumnsSection, (c) => Text(c.section)),
        CourseColumn(
          l10n.classProfileColumnsRoom,
          (c) => RoomLink(room: c.room),
          flex: 2,
        ),
        CourseColumn(
          l10n.classProfileColumnsSchedule,
          (c) => Text(c.schedule),
          flex: 3,
        ),
        CourseColumn(
          l10n.classProfileColumnsCredits,
          (c) => Text('${c.credits}'),
          numeric: true,
        ),
        CourseColumn(
          l10n.classProfileColumnsProfessor,
          (c) => Text(c.professor ?? ''),
          flex: 3,
        ),
      ],
      card: (c, action) => CourseSectionCard(
        courseCode: c.courseCode,
        section: c.section,
        room: c.room,
        schedule: c.schedule,
        credits: c.credits,
        professor: c.professor,
        action: action,
      ),
      action: (c) => IconButton(
        tooltip: l10n.removeFromClassProfile,
        color: Theme.of(context).colorScheme.error,
        onPressed: () => _removeCourse(context, ref, c),
        icon: const Icon(LucideIcons.trash2),
      ),
    );
  }
}

/// Asks for a new profile's name. Pops with the trimmed name, or null.
class _NewProfileDialog extends StatefulWidget {
  const _NewProfileDialog({required this.existingNames});

  final Iterable<String> existingNames;

  @override
  State<_NewProfileDialog> createState() => _NewProfileDialogState();
}

class _NewProfileDialogState extends State<_NewProfileDialog> {
  String _name = '';

  String get _trimmed => _name.trim();
  bool get _isDuplicate => widget.existingNames.contains(_trimmed);
  bool get _canCreate => _trimmed.isNotEmpty && !_isDuplicate;

  void _submit() {
    if (_canCreate) Navigator.of(context).pop(_trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Only flags a duplicate once something is typed.
    final error = _trimmed.isNotEmpty && _isDuplicate
        ? l10n.newProfileDialogDuplicateError
        : null;
    final nameField = TextField(
      autofocus: true,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        hintText: l10n.newProfileDialogNamePlaceholder,
        errorText: error,
      ),
      onChanged: (v) => setState(() => _name = v),
      onSubmitted: (_) => _submit(),
    );

    final cancel = TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(l10n.newProfileDialogCancel),
    );
    final create = FilledButton(
      onPressed: _canCreate ? _submit : null,
      child: Text(l10n.newProfileDialogCreate),
    );

    return AlertDialog(
      title: Text(l10n.newProfileDialogTitle),
      content: nameField,
      actions: [cancel, create],
    );
  }
}

/// Enters a section by hand (one not in Matricula yet, a lab, a
/// placeholder). Pops with the same [Course] a scraped section becomes, so
/// the table and calendar treat it no differently; null if cancelled.
class _CustomSectionDialog extends StatefulWidget {
  const _CustomSectionDialog({required this.existing});

  final List<Course> existing;

  @override
  State<_CustomSectionDialog> createState() => _CustomSectionDialogState();
}

const _defaultCredits = 3;

class _CustomSectionDialogState extends State<_CustomSectionDialog> {
  String _courseCode = '';
  String _section = '';
  int _credits = _defaultCredits;
  String _room = '';
  String _professor = '';
  final _blocks = [TimeBlock()];

  String get _code => _courseCode.trim().toUpperCase();
  bool get _isDuplicate =>
      widget.existing.any((c) => c.isSame(_code, _section.trim()));
  bool get _hasTimeError => _blocks.any((b) => b.isFilled && !b.isValid);
  bool get _canAdd =>
      _code.isNotEmpty &&
      _section.trim().isNotEmpty &&
      !_isDuplicate &&
      !_hasTimeError;

  void _submit() {
    if (!_canAdd) return;
    final filled = _blocks.where((b) => b.isFilled).toList();
    Navigator.of(context).pop(
      Course(
        courseCode: _code,
        section: _section.trim(),
        credits: _credits,
        room: _room.trim(),
        professor: _professor.trim().isEmpty ? null : _professor.trim(),
        schedule: filled.map((b) => b.scheduleText).join(' / '),
        meetings: [
          for (final b in filled)
            for (final day in b.days)
              Meeting(day: day, startMinutes: b.start!, endMinutes: b.end!),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.customSectionDialogTitle),
      scrollable: true,
      content: SizedBox(
        width: ContentWidth.page,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.sm,
          children: _formChildren(context, l10n),
        ),
      ),
      actions: _actions(l10n),
    );
  }

  List<Widget> _formChildren(BuildContext context, AppLocalizations l10n) {
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);
    return [
      _Pair(_courseField(l10n), _sectionField(l10n)),
      _Pair(_creditsField(l10n), _roomField(l10n)),
      _professorField(l10n),
      for (final block in _blocks) _timeBlockEditor(block),
      _addTimeButton(l10n),
      for (final error in _errors(l10n)) Text(error, style: errorStyle),
    ];
  }

  // Text fields; each one writes its value back through setState.
  Widget _field(
    String label,
    ValueChanged<String> onChanged, {
    bool autofocus = false,
    TextCapitalization capitalization = TextCapitalization.none,
  }) => TextField(
    autofocus: autofocus,
    textCapitalization: capitalization,
    decoration: InputDecoration(labelText: label),
    onChanged: (v) => setState(() => onChanged(v)),
  );

  Widget _courseField(AppLocalizations l10n) => _field(
    l10n.classProfileColumnsCourse,
    (v) => _courseCode = v,
    autofocus: true,
    capitalization: TextCapitalization.characters,
  );

  Widget _sectionField(AppLocalizations l10n) =>
      _field(l10n.classProfileColumnsSection, (v) => _section = v);

  // Starts filled in, so it's a form field with an initial value.
  Widget _creditsField(AppLocalizations l10n) => TextFormField(
    initialValue: '$_defaultCredits',
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: l10n.customSectionDialogCredits),
    onChanged: (v) =>
        setState(() => _credits = math.max(0, int.tryParse(v) ?? 0)),
  );

  Widget _roomField(AppLocalizations l10n) =>
      _field(_optional(l10n, l10n.classProfileColumnsRoom), (v) => _room = v);

  Widget _professorField(AppLocalizations l10n) => _field(
    _optional(l10n, l10n.classProfileColumnsProfessor),
    (v) => _professor = v,
  );

  String _optional(AppLocalizations l10n, String label) =>
      '$label ${l10n.customSectionDialogOptional}';

  // One block per distinct time: a lecture MWF plus a lab on Tuesday is two
  // blocks. The last one can't be removed.
  Widget _timeBlockEditor(TimeBlock block) => TimeBlockEditor(
    block: block,
    onChanged: () => setState(() {}),
    onRemove: _blocks.length > 1
        ? () => setState(() => _blocks.remove(block))
        : null,
  );

  Widget _addTimeButton(AppLocalizations l10n) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => setState(() => _blocks.add(TimeBlock())),
      icon: const Icon(LucideIcons.plus),
      label: Text(l10n.customSectionDialogAddTime),
    ),
  );

  // Duplicate only flagged once both course and section are filled in.
  List<String> _errors(AppLocalizations l10n) => [
    if (_code.isNotEmpty && _section.trim().isNotEmpty && _isDuplicate)
      l10n.customSectionDialogDuplicateError,
    if (_hasTimeError) l10n.customSectionDialogTimeError,
  ];

  List<Widget> _actions(AppLocalizations l10n) => [
    TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(l10n.customSectionDialogCancel),
    ),
    FilledButton(
      onPressed: _canAdd ? _submit : null,
      child: Text(l10n.customSectionDialogAdd),
    ),
  ];
}

/// Two fields side by side.
class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Spacing.sm,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );
}
