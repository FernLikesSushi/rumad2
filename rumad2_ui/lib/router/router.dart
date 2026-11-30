import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rumad2_ui/pages/map_page.dart';
import 'package:rumad2_ui/pages/simple_flow.dart';

import '../components/app_shell.dart';
import '../pages/class_profiles_page.dart';
import '../pages/connect_page.dart';
import '../pages/dev_screens_page.dart';
import '../pages/session_page.dart';
import '../provider/session.dart';

part 'router.g.dart';

abstract final class Routes {
  static const connect = '/';
  static const session = '/simple/session';
  static const simple = '/simple';
  static const classPreview = '/class-preview';
  static const map = '/map';
  static const devScreens = '/dev-screens';

  /// The map, optionally opened on [room] (a code like "S113").
  static String mapRoom(String room) =>
      Uri(path: map, queryParameters: {'room': room}).toString();
}

/// One tab in the shell's navigation, in the same order as its branch.
typedef _Tab = ({NavDestination destination, StatefulShellBranch branch});

final List<_Tab> _tabs = [
  (
    destination: NavDestination(
      label: (l10n) => l10n.navConnect,
      icon: LucideIcons.plugZap,
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          path: Routes.connect,
          builder: (context, state) => const ConnectPage(),
          // Nested so each page stacks on the one before it: Connect, then
          // the launcher, then the session view. The session view opts out
          // of popping (PopScope) and the launcher is one-shot, so nothing
          // but logout navigates backwards here.
          routes: [
            GoRoute(
              path: 'simple',
              builder: (context, state) => const SimpleFlowPage(),
              routes: [
                GoRoute(
                  path: 'session',
                  builder: (context, state) => const SessionPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ),
  (
    destination: NavDestination(
      label: (l10n) => l10n.navClassEditor,
      icon: LucideIcons.calendar,
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          path: Routes.classPreview,
          builder: (context, state) => const ClassProfilesPage(),
        ),
      ],
    ),
  ),
  (
    destination: NavDestination(
      label: (l10n) => l10n.navMap,
      icon: LucideIcons.map,
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          path: Routes.map,
          builder: (context, state) =>
              MapPage(searchRoom: state.uri.queryParameters['room']),
        ),
      ],
    ),
  ),
];

/// The app's router. Lives in a provider so [GoRouter.redirect] can read
/// session state through [ref]; a [ChangeNotifier] bound to
/// [rumadSessionProvider] re-runs the redirect whenever the session comes
/// and goes.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final sessionChanges = ChangeNotifier();
  ref.listen(rumadSessionProvider, (_, _) {
    // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
    sessionChanges.notifyListeners();
  });

  final router = GoRouter(
    initialLocation: Routes.connect,
    refreshListenable: sessionChanges,
    redirect: (context, state) {
      // The launcher and session view both need a live session. Send the
      // user back to Connect if there isn't one.
      final needsSession = state.matchedLocation.startsWith(Routes.simple);
      if (!needsSession) return null;
      final session = ref.read(rumadSessionProvider);
      if (session == null) return Routes.connect;
      // The launcher is a one-shot connect-time step: once a flow (or
      // advanced mode) has been chosen, anything landing on /simple goes
      // straight back to the session view. Logging out clears the flag,
      // so connecting again shows the launcher once more.
      if (state.matchedLocation == Routes.simple &&
          ref.read(rumadSessionProvider.notifier).launcherSeen) {
        return Routes.session;
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(
          shell: shell,
          destinations: [for (final tab in _tabs) tab.destination],
        ),
        branches: [for (final tab in _tabs) tab.branch],
      ),
      // Top-level so the dev screen preview isn't nested under a tab.
      GoRoute(
        path: Routes.devScreens,
        builder: (context, state) => const DevScreensPage(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(sessionChanges.dispose);
  return router;
}
