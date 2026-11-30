import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Flow;

import '../components/notice_dialog.dart';
import '../components/page_app_bar.dart';
import '../components/layout.dart';
import '../components/responsive_grid.dart';
import '../components/tile_button.dart';
import '../l10n/l10n.dart';
import '../provider/session.dart';
import '../router/router.dart';
import '../src/rust/api/mirror_types.dart';
import '../src/rust/api/session.dart';

/// Port of the Solid app's `SessionLauncher`: one button per [Flow], plus
/// "advanced mode" for the screen-by-screen view.
class SimpleFlowPage extends ConsumerStatefulWidget {
  const SimpleFlowPage({super.key});

  @override
  ConsumerState<SimpleFlowPage> createState() => _SimpleFlowPageState();
}

class _SimpleFlowPageState extends ConsumerState<SimpleFlowPage> {
  /// Answers the term prompts on the way (course search, matriculate).
  Term _term = Term.firstSemester;

  /// Leaves the launcher for the session view. The launcher is one-shot:
  /// once left, the router redirect keeps it hidden until logout (see
  /// [RumadSessionNotifier.launcherSeen]).
  void _openSession() {
    ref.read(rumadSessionProvider.notifier).launcherSeen = true;
    context.go(Routes.session);
  }

  /// Runs [flow], then shows the session view. Failures stay here as a
  /// snackbar.
  Future<void> _run(Flow flow) async {
    final term = _term;
    try {
      await RumadSessionNotifier.runFlowMutation(flow).run(
        ref,
        (tx) => tx.get(rumadSessionProvider.notifier).runFlow(flow, term),
      );
      if (mounted) _openSession();
    } catch (e) {
      if (!mounted) return;
      // Rejected credentials leave the student on Login to try again.
      if (e is SessionError_CredentialsRejected) _openSession();
      await showErrorDialog(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    // Flows still running; any of them disables every button.
    final pending = {
      for (final flow in Flow.values)
        if (ref.watch(RumadSessionNotifier.runFlowMutation(flow)).isPending)
          flow,
    };
    final busy = pending.isNotEmpty;

    return Scaffold(
      appBar: PageAppBar(title: l10n.sessionTitle, session: true),
      // Scrolls so short windows still fit the footer under it.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.page),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.md,
              children: [
                Text(
                  l10n.launcherTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                DropdownMenu<Term>(
                  expandedInsets: EdgeInsets.zero,
                  enabled: !busy,
                  label: Text(l10n.launcherTerm),
                  initialSelection: _term,
                  onSelected: (t) => setState(() => _term = t ?? _term),
                  dropdownMenuEntries: [
                    for (final t in Term.values)
                      DropdownMenuEntry(value: t, label: _termLabel(l10n, t)),
                  ],
                ),
                // One button per flow.
                ResponsiveGrid(
                  children: [
                    for (final flow in Flow.values)
                      TileButton(
                        icon: _flowIcon(flow),
                        title: _flowLabel(l10n, flow),
                        subtitle: _flowDescription(l10n, flow),
                        loading: pending.contains(flow),
                        onPressed: busy ? null : () => _run(flow),
                      ),
                  ],
                ),
                // Skips the flows and opens the raw screen view.
                TileButton(
                  icon: LucideIcons.squareTerminal,
                  title: l10n.launcherAdvanced,
                  subtitle: l10n.launcherAdvancedDescription,
                  variant: TileButtonVariant.text,
                  minHeight: TileButton.compactHeight,
                  onPressed: busy ? null : _openSession,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Icons and localized text for each flow and term.

IconData _flowIcon(Flow flow) => switch (flow) {
  Flow.curriculum => LucideIcons.graduationCap,
  Flow.registrationInfo => LucideIcons.clipboardList,
  Flow.courseSearch => LucideIcons.search,
  Flow.matriculate => LucideIcons.bookPlus,
};

String _flowLabel(AppLocalizations l10n, Flow flow) => switch (flow) {
  Flow.curriculum => l10n.launcherFlowsCurriculumLabel,
  Flow.registrationInfo => l10n.launcherFlowsRegistrationLabel,
  Flow.courseSearch => l10n.launcherFlowsCourseSearchLabel,
  Flow.matriculate => l10n.launcherFlowsMatriculateLabel,
};

String _flowDescription(AppLocalizations l10n, Flow flow) => switch (flow) {
  Flow.curriculum => l10n.launcherFlowsCurriculumDescription,
  Flow.registrationInfo => l10n.launcherFlowsRegistrationDescription,
  Flow.courseSearch => l10n.launcherFlowsCourseSearchDescription,
  Flow.matriculate => l10n.launcherFlowsMatriculateDescription,
};

String _termLabel(AppLocalizations l10n, Term term) => switch (term) {
  Term.firstSemester => l10n.enrollDialogTermsFirstSemester,
  Term.secondSemester => l10n.enrollDialogTermsSecondSemester,
  Term.firstSummer => l10n.enrollDialogTermsFirstSummer,
  Term.secondSummer => l10n.enrollDialogTermsSecondSummer,
};
