import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/connection_lost_notice.dart';
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/provider/session.dart';

void main() {
  test('the flag raises on loss and clears on acknowledge', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(connectionLostProvider.notifier);

    expect(container.read(connectionLostProvider), isFalse);
    notifier.reportLost();
    expect(container.read(connectionLostProvider), isTrue);
    notifier.acknowledge();
    expect(container.read(connectionLostProvider), isFalse);
  });

  Future<ProviderContainer> pumpNotice(WidgetTester tester) async {
    // Mounted in `builder`, above the Navigator, as the app does.
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) =>
              ConnectionLostNotice(navigatorKey: navigatorKey, child: child!),
          home: const SizedBox(),
        ),
      ),
    );
    return ProviderScope.containerOf(
      tester.element(find.byType(ConnectionLostNotice)),
    );
  }

  testWidgets('a lost connection shows a dialog that re-arms once dismissed', (
    tester,
  ) async {
    final container = await pumpNotice(tester);
    final notifier = container.read(connectionLostProvider.notifier);

    notifier.reportLost();
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsOneWidget);
    expect(
      find.text(
        'The connection to the student system was interrupted. '
        'Connect again to continue.',
      ),
      findsOneWidget,
    );

    // Another drop while the dialog is up must not stack a second one.
    notifier.reportLost();
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsNothing);
    expect(container.read(connectionLostProvider), isFalse);

    // A fresh drop after acknowledging raises the dialog again.
    notifier.reportLost();
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsOneWidget);
  });

  testWidgets('barrier dismissal also re-arms the dialog', (tester) async {
    final container = await pumpNotice(tester);
    final notifier = container.read(connectionLostProvider.notifier);

    notifier.reportLost();
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Connection lost'), findsNothing);
    expect(container.read(connectionLostProvider), isFalse);
  });
}
