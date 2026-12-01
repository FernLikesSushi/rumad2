import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Flow;
import 'package:riverpod/misc.dart' show Override;
import 'package:rumad2_ui/components/side_rail.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/pages/class_profiles_page.dart';
import 'package:rumad2_ui/pages/dev_screens_mocks.dart';
import 'package:rumad2_ui/pages/map_page.dart';
import 'package:rumad2_ui/pages/session_page.dart';
import 'package:rumad2_ui/components/settings_modal.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:rumad2_ui/provider/session.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:rumad2_ui/src/rust/api/session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

late SharedPreferencesWithCache prefs;

Future<void> pumpApp(
  WidgetTester tester,
  Size size, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...overrides,
      ],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// A menu screen the fake session streams; `canExit` so the session view's
/// app-bar exit control renders.
final _menuScreen = ClassifiedScreen(
  screen: TuiScreen_Menu(mockMenu),
  canExit: true,
  canContinue: false,
);

/// Session that never touches Rust or the network; every action is a no-op.
class _FakeSession extends RumadSession {
  @override
  Future<void> close() async {}

  @override
  Future<void> continueScreen() async {}

  @override
  Future<void> exit() async {}

  @override
  Future<void> line({required String text}) async {}

  @override
  Future<void> login({required Credentials credentials}) async {}

  @override
  Future<void> refresh() async {}

  @override
  Future<void> runFlow({
    required Flow flow,
    required Term term,
    Credentials? credentials,
  }) async {}

  @override
  Stream<OperationProgress> runTransactions({
    required List<Transaction> operations,
    required Term term,
    required Credentials credentials,
    required bool allowSectionChanges,
  }) => Stream.empty();

  @override
  Stream<ClassifiedScreen> screens() => Stream.value(_menuScreen);

  @override
  Future<void> select({required String key}) async {}

  @override
  void dispose() {}

  @override
  bool get isDisposed => false;
}

class _FakeSessionNotifier extends RumadSessionNotifier {
  final _session = _FakeSession();

  @override
  RumadSession? build() => null;

  @override
  Future<RumadSession> connect() async => state ??= _session;

  @override
  Stream<ClassifiedScreen> get screenStream => Stream.value(_menuScreen);
}

/// Like [pumpApp] but with a session that connects instantly.
Future<void> pumpConnected(WidgetTester tester, Size size) => pumpApp(
  tester,
  size,
  overrides: [rumadSessionProvider.overrideWith(() => _FakeSessionNotifier())],
);

/// Connect, then pick "advanced mode" on the launcher to reach the session
/// view without running a flow.
Future<void> openSessionView(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Advanced mode'));
  await tester.pumpAndSettle();
}

/// [label] inside the nav bar or rail, not a page title that matches it.
Finder navLabel(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is NavigationBar || w is SideRail),
  matching: find.text(label),
);

Future<void> tapTab(WidgetTester tester, String label) async {
  // The rail hides its labels and shows them as tooltips instead.
  final tooltip = find.descendant(
    of: find.byType(SideRail),
    matching: find.byTooltip(label),
  );
  await tester.tap(
    tooltip.evaluate().isNotEmpty ? tooltip.first : navLabel(label),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = await createSharedPreferences();
  });

  for (final (name, size, nav) in [
    ('bottom bar', const Size(400, 800), NavigationBar),
    ('rail', const Size(1200, 800), SideRail),
  ]) {
    group(name, () {
      testWidgets('uses the $name', (tester) async {
        await pumpApp(tester, size);
        expect(find.byType(nav), findsOneWidget);
      });

      testWidgets('settings button opens and closes the settings modal', (
        tester,
      ) async {
        await pumpApp(tester, size);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsModal), findsOneWidget);

        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsModal), findsNothing);
      });

      testWidgets('the session flow has no back button at all', (tester) async {
        await pumpConnected(tester, size);
        expect(find.byType(BackButton), findsNothing);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
        await tester.pumpAndSettle();
        expect(find.byType(BackButton), findsNothing);

        await tester.tap(find.text('Advanced mode'));
        await tester.pumpAndSettle();
        expect(find.byType(SessionPage), findsOneWidget);
        expect(find.byType(BackButton), findsNothing);

        for (final tab in ['Class Profiles', 'Map']) {
          await tapTab(tester, tab);
          expect(find.byType(BackButton), findsNothing);
        }
      });

      testWidgets('logout replaces back and returns to Connect', (
        tester,
      ) async {
        await pumpConnected(tester, size);
        expect(find.byTooltip('Log out'), findsNothing);

        await openSessionView(tester);
        expect(find.byTooltip('Log out'), findsOneWidget);

        await tester.tap(find.byTooltip('Log out'));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);
        expect(find.byTooltip('Log out'), findsNothing);
      });

      testWidgets('the launcher is only shown right after connecting', (
        tester,
      ) async {
        await pumpConnected(tester, size);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
        await tester.pumpAndSettle();
        expect(find.text('Advanced mode'), findsOneWidget);

        await tester.tap(find.text('Advanced mode'));
        await tester.pumpAndSettle();
        expect(find.byType(SessionPage), findsOneWidget);

        // Re-entering via Connect (no logout) bounces straight back to
        // the session view; the launcher is gone for this session.
        await tapTab(tester, 'Home');
        expect(
          find.widgetWithText(OutlinedButton, 'Resume session'),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(OutlinedButton, 'Resume session'));
        await tester.pumpAndSettle();
        expect(find.byType(SessionPage), findsOneWidget);
        expect(find.text('Advanced mode'), findsNothing);

        // Logging out and connecting again shows the launcher once more.
        await tester.tap(find.byTooltip('Log out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
        await tester.pumpAndSettle();
        expect(find.text('Advanced mode'), findsOneWidget);
      });

      testWidgets('switches tabs and keeps each tab\'s location', (
        tester,
      ) async {
        await pumpConnected(tester, size);
        await openSessionView(tester);

        await tapTab(tester, 'Map');
        expect(find.byType(MapPage), findsOneWidget);

        await tapTab(tester, 'Class Profiles');
        expect(find.byType(ClassProfilesPage), findsOneWidget);

        // Coming back restores /simple/session.
        await tapTab(tester, 'Home');
        expect(find.byType(SessionPage), findsOneWidget);

        // Re-tapping the current tab returns to its first page.
        await tapTab(tester, 'Home');
        expect(
          find.widgetWithText(OutlinedButton, 'Resume session'),
          findsOneWidget,
        );
      });
    });
  }

  testWidgets('the connect page ends a still-live session', (tester) async {
    await pumpConnected(tester, const Size(400, 800));
    expect(find.byTooltip('Log out'), findsNothing); // not connected yet

    await openSessionView(tester);
    await tapTab(tester, 'Home'); // resets to Connect, session still alive
    expect(
      find.widgetWithText(OutlinedButton, 'Resume session'),
      findsOneWidget,
    );
    expect(find.byTooltip('Log out'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);
    expect(find.byTooltip('Log out'), findsNothing);
  });

  testWidgets('leave-screen leads the app bar, logout sits top-right', (
    tester,
  ) async {
    await pumpConnected(tester, const Size(1200, 800));
    await openSessionView(tester);

    final exit = find.byTooltip('Leave this screen');
    expect(exit, findsOneWidget);
    final exitRect = tester.getRect(exit);
    final rail = tester.getRect(find.byType(SideRail));
    expect(exitRect.top, lessThan(kToolbarHeight));
    // Leading slot: where a back arrow would sit, beside the rail.
    expect(exitRect.left, lessThan(rail.right + 2 * kToolbarHeight));

    final logout = tester.getRect(find.byTooltip('Log out'));
    expect(logout.top, lessThan(kToolbarHeight));
    expect(logout.left, greaterThan(600)); // trailing, not leading

    await tester.tap(exit);
    await tester.pumpAndSettle();
    // Still on the session view: it exits the remote's screen, not the
    // session.
    expect(find.byType(SessionPage), findsOneWidget);
  });

  testWidgets('only the session flow has a logout button', (tester) async {
    await pumpConnected(tester, const Size(400, 800));
    expect(find.byTooltip('Log out'), findsNothing);

    await openSessionView(tester);
    expect(find.byTooltip('Log out'), findsOneWidget);

    for (final tab in ['Class Profiles', 'Map']) {
      await tapTab(tester, tab);
      expect(find.byTooltip('Log out'), findsNothing);
    }
  });

  testWidgets('uses Spanish on a Spanish device', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'PR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, const Size(400, 800));
    expect(navLabel('Inicio'), findsOneWidget);
    expect(find.text('Conectar'), findsOneWidget);
  });

  testWidgets('falls back to English on other locales', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, const Size(400, 800));
    expect(navLabel('Home'), findsOneWidget);
  });

  testWidgets('rail runs full height, app bar sits beside it', (tester) async {
    await pumpApp(tester, const Size(1200, 800));
    final rail = tester.getRect(find.byType(SideRail));
    final bar = tester.getRect(find.byType(AppBar));
    expect(rail.top, 0);
    expect(rail.height, 800);
    expect(bar.left, greaterThanOrEqualTo(rail.right));
    expect(bar.right, 1200);
  });

  testWidgets('settings button is in the top-right corner', (tester) async {
    for (final size in const [Size(400, 800), Size(1200, 800)]) {
      await pumpApp(tester, size);
      final button = tester.getRect(find.byTooltip('Settings'));
      expect(button.top, lessThan(kToolbarHeight));
      expect(button.right, greaterThan(size.width - 64));
    }
  });
}
