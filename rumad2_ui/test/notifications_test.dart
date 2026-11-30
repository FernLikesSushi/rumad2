import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/app_toast.dart';
import 'package:rumad2_ui/components/notice_dialog.dart';
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/src/rust/api/session.dart';

void main() {
  test('session errors expose the remote message', () {
    expect(
      errorMessage(const SessionError.failed('Rejected by remote system')),
      'Rejected by remote system',
    );
  });

  testWidgets('error dialog shows the error and can be dismissed', (
    tester,
  ) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              pageContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    showErrorDialog(pageContext, StateError('Connection failed'));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(find.text('Bad state: Connection failed'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Error'), findsNothing);
  });

  testWidgets('toasts are queued and shown in order', (tester) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              pageContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    showAppToast(pageContext, 'First message');
    showAppToast(pageContext, 'Second message');
    await tester.pumpAndSettle();
    expect(find.text('First message'), findsOneWidget);
    expect(find.text('Second message'), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Second message'), findsOneWidget);
  });
}
