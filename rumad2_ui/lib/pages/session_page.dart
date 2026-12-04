import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../components/layout.dart';
import '../components/notice_dialog.dart';
import '../components/page_app_bar.dart';
import '../components/screens/_actions.dart';
import '../components/screens/confirmed_schedule_screen.dart';
import '../components/screens/course_results_screen.dart';
import '../components/screens/curriculum_screen.dart';
import '../components/screens/disconnected_screen.dart';
import '../components/screens/login_screen.dart';
import '../components/screens/matricula_screen.dart';
import '../components/screens/menu_screen.dart';
import '../components/screens/search_screen.dart';
import '../components/screens/unknown_screen.dart';
import '../components/screens/weekly_schedule_screen.dart';
import '../components/spinner.dart';
import '../l10n/l10n.dart';
import '../provider/session.dart';
import '../router/router.dart';
import '../src/rust/api/mirror_types.dart';

/// Fast replies never flash the spinner. Matches Solid's SPINNER_DELAY_MS.
const _spinnerDelay = Duration(milliseconds: 150);

/// Flutter port of Solid's TuiSession: renders whatever the backend is
/// currently showing, dispatches to the matching screen widget, and offers
/// the shared Continue control. Leaving is not a page pop here: the remote
/// screen's exit and the session's logout both live in the app bar. Outside
/// advanced mode, reaching the main menu returns to the launcher.
class SessionPage extends ConsumerWidget {
  const SessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final screens = ref.watch(rumadScreensProvider);
    final screen = screens.value?.screen;
    final atMainMenu =
        screen is TuiScreen_Menu && screen.field0.menu == MenuKind.mainMenu;
    if (atMainMenu && !ref.read(rumadSessionProvider.notifier).advancedMode) {
      // Navigating during build isn't allowed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.simple);
      });
    }

    return PopScope(
      // Back must not fall through to the launcher; the app bar's logout
      // is the only way out of the session view.
      canPop: false,
      child: Scaffold(
        appBar: PageAppBar(
          title: l10n.sessionTitle,
          session: true,
          showScreenExit: true,
        ),
        body: SafeArea(
          top: false,
          child: screens.when(
            loading: () => const Center(child: Spinner()),
            error: (e, _) => Center(child: Text('$e')),
            data: (screen) => _NoticeHost(screen: screen),
          ),
        ),
      ),
    );
  }
}

/// Shows notices emitted with a screen without replacing that screen.
///
/// Tracks the last displayed notice so a repeated screen update doesn't
/// reopen the same dialog.
class _NoticeHost extends ConsumerStatefulWidget {
  const _NoticeHost({required this.screen});

  final ClassifiedScreen screen;

  @override
  ConsumerState<_NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends ConsumerState<_NoticeHost> {
  /// What the open (or last) dialog showed: a notice's message, or the whole
  /// course refusal. A notice's `raw` carries the clock, so it can't be part
  /// of it.
  Object? _shown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
  }

  @override
  void didUpdateWidget(covariant _NoticeHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
  }

  void _showNotice() {
    final dialog = widget.screen.dialog;
    final shown = switch (dialog) {
      Dialog_Notice(:final message) => message,
      Dialog_CourseRefusal() => dialog,
      Dialog_Processing() || null => null,
    };
    if (shown == null) {
      _shown = null;
      return;
    }
    if (_shown == shown) return;
    _shown = shown;
    switch (dialog) {
      case Dialog_Notice(:final message):
        showNoticeDialog(
          context: context,
          title: context.l10n.noticeTitle,
          message: message,
        );
      case Dialog_CourseRefusal():
        showDialog<void>(
          context: context,
          builder: (_) => _CourseRefusalDialog(refusal: dialog),
        );
      case Dialog_Processing() || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => _ScreenView(screen: widget.screen);
}

/// Wraps the active screen with session progress and the Continue control.
class _ScreenView extends ConsumerWidget {
  const _ScreenView({required this.screen});

  final ClassifiedScreen screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);

    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // TODO: Properly center
          Expanded(
            child: SingleChildScrollView(
              child: _ScreenBody(screen: screen.screen),
            ),
          ),
          ..._bottomBar(context, ref, l10n, busy),
        ],
      ),
    );
  }

  /// The session spinner and the shared Continue control. The spinner is
  /// always mounted so its space is reserved — nothing below jumps.
  List<Widget> _bottomBar(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool busy,
  ) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Center(
        child: Spinner(show: busy, delay: _spinnerDelay),
      ),
    ),
    Wrap(
      alignment: WrapAlignment.center,
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        if (screen.canContinue)
          OutlinedButton.icon(
            icon: const Icon(LucideIcons.stepForward),
            label: Text(l10n.continueLabel),
            onPressed: busy
                ? null
                : () => runSession(context, ref, (s) => s.continueScreen()),
          ),
      ],
    ),
  ];
}

/// Selects the screen-specific widget for a classified TUI screen.
class _ScreenBody extends StatelessWidget {
  const _ScreenBody({required this.screen});

  final TuiScreen screen;

  @override
  Widget build(BuildContext context) {
    return switch (screen) {
      TuiScreen_Menu(:final field0) => MenuScreenView(screen: field0),
      TuiScreen_Login(:final field0) => LoginScreenView(screen: field0),
      TuiScreen_Matricula(:final field0) => MatriculaScreenView(screen: field0),
      TuiScreen_CourseResults(:final field0) => CourseResultsScreenView(
        screen: field0,
      ),
      TuiScreen_ConfirmedSchedule(:final field0) => ConfirmedScheduleScreenView(
        screen: field0,
      ),
      TuiScreen_WeeklySchedule(:final field0) => WeeklyScheduleScreenView(
        screen: field0,
      ),
      TuiScreen_Search(:final field0) => SearchScreenView(screen: field0),
      TuiScreen_Curriculum(:final field0) => CurriculumScreenView(
        screen: field0,
      ),
      TuiScreen_Unknown(:final field0) => UnknownScreenView(screen: field0),
      TuiScreen_Disconnected() => const DisconnectedScreenView(),
    };
  }
}

/// A course code the remote refused on Matricula's course prompt: its own
/// reasons, then the course's requirements under translated labels, then
/// what "DIR" in them means.
class _CourseRefusalDialog extends StatelessWidget {
  const _CourseRefusalDialog({required this.refusal});

  final Dialog_CourseRefusal refusal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.courseRefusalTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final reason in refusal.reasons) Text(reason),
            if (refusal.requisites.isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              for (final requisite in refusal.requisites)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${_requisiteLabel(l10n, requisite.kind)}: ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: requisite.text),
                    ],
                  ),
                ),
            ],
            if (refusal.directorApproval) ...[
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.courseRefusalDirectorApproval,
                style: textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  static String _requisiteLabel(AppLocalizations l10n, RequisiteKind kind) =>
      switch (kind) {
        RequisiteKind.prerequisite => l10n.requisitePrerequisite,
        RequisiteKind.corequisite => l10n.requisiteCorequisite,
        RequisiteKind.other => l10n.requisiteOther,
      };
}
