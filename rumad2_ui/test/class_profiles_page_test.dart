import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/week_calendar.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/models/class_profile.dart';
import 'package:rumad2_ui/provider/class_editor.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets('creates a profile and shows its courses', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await createSharedPreferences();
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    await tester.tap(find.byTooltip('Class Profiles'));
    await tester.pumpAndSettle();
    expect(
      find.text('Select or create a profile to see its courses.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('New class profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Fall',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Create'));
    await tester.pumpAndSettle();

    container
        .read(classEditorProvider.notifier)
        .addCourse(
          const Course(
            courseCode: 'QUIM3001',
            section: '010',
            schedule: 'LWV 9:30-10:20am',
            credits: 4,
            meetings: [Meeting(day: 1, startMinutes: 570, endMinutes: 620)],
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('QUIM3001'), findsOneWidget);
    expect(find.text('Total credits: 4'), findsOneWidget);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.byType(WeekCalendar), findsOneWidget);
    expect(find.text('QUIM3001 010'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from class profile'));
    await tester.pumpAndSettle();
    expect(find.text('QUIM3001 010'), findsNothing);
  });
}
