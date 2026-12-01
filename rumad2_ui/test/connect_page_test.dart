import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/models/quotes.dart';
import 'package:rumad2_ui/provider/preferences.dart';
import 'package:rumad2_ui/provider/session.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';
import 'package:rumad2_ui/src/rust/api/session.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// A session is alive but its launcher was never seen — what the enrollment
/// runner leaves behind. Only [RumadSessionNotifier.connect] and the screen
/// stream get used while resuming, so everything else can stay unimplemented.
class _ResumedSession extends RumadSessionNotifier {
  @override
  RumadSession? build() => _FakeSession();

  @override
  Future<RumadSession> connect() async => state!;

  @override
  Stream<ClassifiedScreen> get screenStream => Stream.value(
    const ClassifiedScreen(
      screen: TuiScreen.disconnected(),
      canExit: false,
      canContinue: false,
    ),
  );
}

class _FakeSession implements RumadSession {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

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

  testWidgets('resume session goes straight to the TUI screen', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await createSharedPreferences();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        rumadSessionProvider.overrideWith(_ResumedSession.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MyApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Resume session'), findsOneWidget);

    await tester.tap(find.text('Resume session'));
    await tester.pumpAndSettle();

    // The launcher is skipped: the live session's own screen comes up.
    expect(find.text('What do you want to do?'), findsNothing);
    expect(find.text('Session ended'), findsOneWidget);
  });
}
