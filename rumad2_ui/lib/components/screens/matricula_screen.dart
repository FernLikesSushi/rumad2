import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../course_link.dart';
import '../course_section_card.dart';
import '../course_table.dart';
import '../layout.dart';
import '../menu_icons.dart';
import '../option_buttons.dart';
import '_actions.dart';

/// Faithful port of Solid's Matricula: course list + mode-specific controls
/// (Actions grid, Section picker with closed badges, or free-text Bajas /
/// Altas / Cambio prompt).
class MatriculaScreenView extends ConsumerStatefulWidget {
  const MatriculaScreenView({super.key, required this.screen});

  final MatriculaScreen screen;

  @override
  ConsumerState<MatriculaScreenView> createState() =>
      _MatriculaScreenViewState();
}

class _MatriculaScreenViewState extends ConsumerState<MatriculaScreenView> {
  final _line = TextEditingController();

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.matriculaTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: Spacing.sm),
        _courses(l10n),
        const SizedBox(height: Spacing.md),
        _modeControls(context, widget.screen.mode, l10n, busy),
        // TODO: add weekly schedule
      ],
    );
  }

  Widget _courses(AppLocalizations l10n) {
    return CourseTable<ScheduleCourse>(
      rows: widget.screen.courses,
      stretch: true,
      columns: [
        CourseColumn(
          l10n.matriculaColumnsCourse,
          (c) => CourseLink(course: c.course),
        ),
        CourseColumn(l10n.matriculaColumnsSection, (c) => Text(c.section)),
        CourseColumn(
          l10n.matriculaColumnsCredits,
          (c) => Text(c.credits),
          numeric: true,
        ),
        CourseColumn(l10n.matriculaColumnsStatus, (c) => Text(c.status)),
      ],
      card: (c, action) => CourseSectionCard(
        courseCode: c.course,
        section: c.section,
        room: '',
        schedule: c.slot,
        credits: int.tryParse(c.credits) ?? 0,
        action: action,
      ),
    );
  }

  Widget _modeControls(
    BuildContext context,
    MatriculaMode mode,
    AppLocalizations l10n,
    bool busy,
  ) {
    return switch (mode) {
      MatriculaMode_Actions(:final options) => _actionsControls(
        context,
        options,
        l10n,
        busy,
      ),
      MatriculaMode_Section(:final course, :final sections) => _sectionControls(
        context,
        course,
        sections,
        l10n,
        busy,
      ),
      MatriculaMode_Bajas() ||
      MatriculaMode_Altas() ||
      MatriculaMode_Cambio() => _coursePromptControls(l10n, busy),
    };
  }

  Widget _actionsControls(
    BuildContext context,
    List<MenuOption> options,
    AppLocalizations l10n,
    bool busy,
  ) {
    return OptionButtons(
      options: [
        for (final o in options)
          MenuOption(key: o.key, label: l10n.remoteLabel(o.label)),
      ],
      busy: busy,
      onChoose: (key) => runSession(context, ref, (s) => s.select(key: key)),
      menu: const IconMenu.matricula(),
      hideKey: true,
    );
  }

  Widget _sectionControls(
    BuildContext context,
    String course,
    List<PanelSection> sections,
    AppLocalizations l10n,
    bool busy,
  ) {
    final sectionRow = (sections.isEmpty)
        ? Text(
            l10n.matriculaNoSections,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          )
        : _sectionButtons(context, sections, l10n, busy);
        
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.matriculaSectionPrompt(course),
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.sm),
        sectionRow,
      ],
    );
  }

  Widget _sectionButtons(
    BuildContext context,
    List<PanelSection> sections,
    AppLocalizations l10n,
    bool busy,
  ) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        for (final s in sections)
          OutlinedButton(
            onPressed: (busy || !s.open)
                ? null
                : () => runSession(
                    context,
                    ref,
                    // Enter-terminated, like the course prompt before it --
                    // the remote reads a line here.
                    (session) => session.line(text: s.section),
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.section),
                if (!s.open) ...[
                  const SizedBox(width: Spacing.xs),
                  _ClosedBadge(label: l10n.sectionClosed),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _coursePromptControls(AppLocalizations l10n, bool busy) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _line,
            decoration: InputDecoration(
              hintText: l10n.sendPlaceholder,
              border: const OutlineInputBorder(),
            ),
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            textInputAction: TextInputAction.send,
            enabled: !busy,
            onSubmitted: (_) => _submitLine(busy),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        FilledButton(
          onPressed: busy ? null : () => _submitLine(busy),
          child: Text(l10n.send),
        ),
      ],
    );
  }

  Future<void> _submitLine(bool busy) async {
    if (busy) return;
    final text = _line.text;
    _line.clear();
    await runSession(context, ref, (s) => s.line(text: text));
  }
}

class _ClosedBadge extends StatelessWidget {
  const _ClosedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
    );
  }
}
