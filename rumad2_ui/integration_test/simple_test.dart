import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rumad2_ui/main.dart';
import 'package:rumad2_ui/pages/connect_page.dart';
import 'package:rumad2_ui/src/rust/frb_generated.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => await RustLib.init());
  testWidgets('App starts with the Rust library loaded', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    // By type, since the label depends on the device's locale.
    expect(find.byType(ConnectPage), findsOneWidget);
  });
}
