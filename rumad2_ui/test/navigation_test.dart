import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/side_rail.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/pages/class_profiles_page.dart';
import 'package:rumad2_ui/pages/placeholder_page.dart';
import 'package:rumad2_ui/pages/session_page.dart';
import 'package:rumad2_ui/pages/simple_flow.dart';
import 'package:rumad2_ui/components/settings_modal.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

late SharedPreferencesWithCache prefs;

Future<void> pumpApp(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );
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

void expectPage(String title) => expect(
  find.descendant(
    of: find.byWidgetPredicate(
      (w) =>
          w is PlaceholderPage ||
          w is ClassProfilesPage ||
          w is SessionPage ||
          w is SimpleFlowPage,
    ),
    matching: find.text(title),
  ),
  findsOneWidget,
);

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

      testWidgets('back button shows on Session and returns to Connect', (
        tester,
      ) async {
        await pumpApp(tester, size);
        expect(find.byType(BackButton), findsNothing);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
        await tester.pumpAndSettle();
        expectPage('Session');
        expect(find.byType(BackButton), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);
        expect(find.byType(BackButton), findsNothing);

        for (final tab in ['Class Profiles', 'Map']) {
          await tapTab(tester, tab);
          expect(find.byType(BackButton), findsNothing);
        }
      });

      testWidgets('switches tabs and keeps each tab\'s location', (
        tester,
      ) async {
        await pumpApp(tester, size);
        expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);

        await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
        await tester.pumpAndSettle();
        expectPage('Session');

        await tapTab(tester, 'Map');
        expectPage('Map');

        await tapTab(tester, 'Class Profiles');
        expectPage('Class Profiles');

        // Coming back restores /session.
        await tapTab(tester, 'Home');
        expectPage('Session');

        // Re-tapping the current tab returns to its first page.
        await tapTab(tester, 'Home');
        expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);
      });
    });
  }

  testWidgets('launcher shows the flows and advanced mode', (tester) async {
    await pumpApp(tester, const Size(1200, 800));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
    await tester.pumpAndSettle();
    for (final label in [
      'Curriculum',
      'Registration',
      'Course search',
      'Matriculate',
      'Advanced mode',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('1st semester'), findsWidgets);

    await tester.tap(find.text('Advanced mode'));
    await tester.pumpAndSettle();
    expect(find.byType(SessionPage), findsOneWidget);

    // Back returns to the launcher, not Connect.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SessionPage), findsNothing);
    expect(find.text('Advanced mode'), findsOneWidget);
  });

  testWidgets('only session pages have a logout button', (tester) async {
    await pumpApp(tester, const Size(400, 800));
    expect(find.byTooltip('Log out'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Connect'), findsOneWidget);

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
