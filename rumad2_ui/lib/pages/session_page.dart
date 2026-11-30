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
/// shared Continue / Leave / Home controls.
class SessionPage extends ConsumerWidget {
  const SessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final screens = ref.watch(rumadScreensProvider);

    return Scaffold(
      appBar: PageAppBar(title: l10n.sessionTitle, session: true),
      body: SafeArea(
        top: false,
        child: screens.when(
          loading: () => const Center(child: Spinner()),
          error: (e, _) => Center(child: Text('$e')),
          data: (screen) => _NoticeHost(screen: screen),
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
  String? _shownNotice;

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
    if (dialog is! Dialog_Notice) {
      _shownNotice = null;
      return;
    }
    if (_shownNotice == dialog.message) return;
    _shownNotice = dialog.message;
    showNoticeDialog(
      context: context,
      title: context.l10n.noticeTitle,
      message: dialog.message,
    );
  }

  @override
  Widget build(BuildContext context) => _ScreenView(screen: widget.screen);
}

/// Wraps the active screen with session progress and navigation controls.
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
          // Always mounted so its space is reserved — nothing below jumps.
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
              if (screen.canExit)
                OutlinedButton.icon(
                  icon: const Icon(LucideIcons.arrowLeft),
                  label: Text(l10n.screenExit),
                  onPressed: busy
                      ? null
                      : () => runSession(context, ref, (s) => s.exit()),
                ),
              TextButton.icon(
                icon: const Icon(LucideIcons.house),
                label: Text(l10n.launcherHome),
                onPressed: busy ? null : () => context.go(Routes.simple),
              ),
              if (screen.canContinue)
                OutlinedButton.icon(
                  icon: const Icon(LucideIcons.stepForward),
                  label: Text(l10n.continueLabel),
                  onPressed: busy
                      ? null
                      : () =>
                            runSession(context, ref, (s) => s.continueScreen()),
                ),
            ],
          ),
        ],
      ),
    );
  }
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
