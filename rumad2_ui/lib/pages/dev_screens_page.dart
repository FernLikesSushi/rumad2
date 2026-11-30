import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../components/layout.dart';
import '../components/page_app_bar.dart';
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
import '../l10n/l10n.dart';
import '../provider/preferences.dart';
import '../router/router.dart';
import 'dev_screens_mocks.dart';

/// Dev-only screen preview: every ported screen component rendered against
/// fabricated data, so each one can be checked visually without a live SSH
/// session. Gated on [Preferences.devMode] — turning it off here closes
/// the page and returns to connect.
class DevScreensPage extends ConsumerStatefulWidget {
  const DevScreensPage({super.key});

  @override
  ConsumerState<DevScreensPage> createState() => _DevScreensPageState();
}

enum _Kind {
  menu('Menu'),
  login('Login'),
  matricula('Matricula'),
  courseResults('CourseResults'),
  confirmedSchedule('ConfirmedSchedule'),
  weeklySchedule('WeeklySchedule'),
  search('Search'),
  curriculum('Curriculum'),
  disconnected('Disconnected'),
  unknown('Unknown');

  const _Kind(this.label);
  final String label;
}

class _DevScreensPageState extends ConsumerState<DevScreensPage> {
  _Kind _kind = _Kind.menu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final devMode = ref.watch(preferencesProvider.select((p) => p.devMode));

    return Scaffold(
      appBar: PageAppBar(title: l10n.devScreens),
      body: SafeArea(
        top: false,
        child: devMode ? _devBody(context) : _offBody(context),
      ),
    );
  }

  Widget _offBody(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.developerModeOff),
          const SizedBox(height: Spacing.md),
          FilledButton(
            onPressed: () => context.go(Routes.connect),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  Widget _devBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final k in _Kind.values)
                ChoiceChip(
                  label: Text(k.label),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const Divider(height: Spacing.md * 2),
          _preview(_kind),
        ],
      ),
    );
  }

  Widget _preview(_Kind kind) => switch (kind) {
    _Kind.menu => MenuScreenView(screen: mockMenu),
    _Kind.login => LoginScreenView(screen: mockLogin),
    _Kind.matricula => MatriculaScreenView(screen: mockMatricula),
    _Kind.courseResults =>
      CourseResultsScreenView(screen: mockCourseResults),
    _Kind.confirmedSchedule =>
      ConfirmedScheduleScreenView(screen: mockConfirmedSchedule),
    _Kind.weeklySchedule =>
      WeeklyScheduleScreenView(screen: mockWeeklySchedule),
    _Kind.search => SearchScreenView(screen: mockSearch),
    _Kind.curriculum => CurriculumScreenView(screen: mockCurriculum),
    _Kind.disconnected => const DisconnectedScreenView(),
    _Kind.unknown => UnknownScreenView(screen: mockUnknown),
  };
}
