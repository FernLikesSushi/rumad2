import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/line_prompt.dart';

Future<void> _pump(
  WidgetTester tester, {
  required TextEditingController controller,
  required VoidCallback onSubmit,
  bool enabled = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: LinePrompt(
          controller: controller,
          hintText: 'Send text...',
          sendLabel: 'Send',
          enabled: enabled,
          onSubmit: onSubmit,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('submits both from the keyboard and the button', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var submits = 0;
    await _pump(tester, controller: controller, onSubmit: () => submits++);

    await tester.enterText(find.byType(TextField), 'HIST 3455');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    expect(submits, 1);

    await tester.tap(find.text('Send'));
    expect(submits, 2);
  });

  testWidgets('does nothing while disabled', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var submits = 0;
    await _pump(
      tester,
      controller: controller,
      enabled: false,
      onSubmit: () => submits++,
    );

    await tester.tap(find.text('Send'));
    expect(submits, 0);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });
}
