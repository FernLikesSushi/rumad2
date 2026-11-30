import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/models/quotes.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('quotes keep their order all day and change by the next', () {
    final morning = shuffledQuotes(DateTime(2026, 11, 28, 1));
    expect(morning, isNotEmpty);
    expect(randomQuotes, containsAll(morning));
    expect(shuffledQuotes(DateTime(2026, 11, 28, 23)), morning);
    expect(shuffledQuotes(DateTime(2026, 11, 29)), isNot(morning));
  });

  testWidgets('typing "loki" toggles Loki mode', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await createSharedPreferences();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    await tester.pumpAndSettle();

    Future<void> typeLoki() async {
      for (final key in [
        LogicalKeyboardKey.keyL,
        LogicalKeyboardKey.keyO,
        LogicalKeyboardKey.keyK,
        LogicalKeyboardKey.keyI,
      ]) {
        await tester.sendKeyEvent(key);
      }
      await tester.pump();
    }

    expect(find.text('Loki Mode'), findsNothing);
    await typeLoki();
    expect(container.read(preferencesProvider).lokiMode, isTrue);
    expect(find.text('Loki Mode'), findsOneWidget);
    expect(find.text('Loki mode enabled.'), findsOneWidget);

    await typeLoki();
    expect(container.read(preferencesProvider).lokiMode, isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Loki Mode'), findsNothing);
  });
}
