import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/app_shell.dart';
import 'package:rumad2_ui/components/side_rail.dart';
import 'package:rumad2_ui/l10n/l10n.dart';

final _destinations = [
  for (final (label, icon) in [
    ('A', Icons.home),
    ('B', Icons.calendar_today),
    ('C', Icons.map),
  ])
    NavDestination(label: (_) => label, icon: icon),
];

Future<List<int>> _pumpRail(
  WidgetTester tester, {
  NavigationRailThemeData? theme,
}) async {
  final selected = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(navigationRailTheme: theme),
      home: Scaffold(
        body: Row(
          children: [
            SideRail(
              selectedIndex: 0,
              onSelected: selected.add,
              destinations: _destinations,
            ),
          ],
        ),
      ),
    ),
  );
  return selected;
}

/// The label of the item that has keyboard focus.
String? _focusedLabel() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused?.findAncestorWidgetOfExactType<Tooltip>()?.message;
}

void main() {
  testWidgets('arrow keys, Home and End move focus; Enter selects', (
    tester,
  ) async {
    final selected = await _pumpRail(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focusedLabel(), 'A');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_focusedLabel(), 'B');

    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(_focusedLabel(), 'C');

    // Stops at the ends instead of wrapping.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_focusedLabel(), 'C');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_focusedLabel(), 'B');

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(_focusedLabel(), 'A');

    // Moving focus alone doesn't switch tabs.
    expect(selected, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, [1]);
  });

  testWidgets('uses navigationRailTheme', (tester) async {
    const shape = BeveledRectangleBorder();
    await _pumpRail(
      tester,
      theme: const NavigationRailThemeData(
        backgroundColor: Colors.pink,
        indicatorColor: Colors.orange,
        indicatorShape: shape,
        minWidth: 72,
        selectedIconTheme: IconThemeData(color: Colors.purple, size: 30),
        unselectedIconTheme: IconThemeData(color: Colors.teal),
      ),
    );

    final rail = find.byType(SideRail);
    expect(tester.getSize(rail).width, 72);
    expect(
      tester
          .widget<Material>(
            find.descendant(of: rail, matching: find.byType(Material)).first,
          )
          .color,
      Colors.pink,
    );

    Material itemMaterial(String label) => tester.widget<Material>(
      find
          .ancestor(
            of: find.byIcon(_iconFor(label)),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(itemMaterial('A').color, Colors.orange);
    expect(itemMaterial('A').shape, shape);
    expect(itemMaterial('B').color, Colors.transparent);

    IconThemeData iconTheme(String label) =>
        IconTheme.of(tester.element(find.byIcon(_iconFor(label))));
    expect(iconTheme('A').color, Colors.purple);
    expect(iconTheme('A').size, 30);
    expect(iconTheme('B').color, Colors.teal);
  });
}

IconData _iconFor(String label) => switch (label) {
  'A' => Icons.home,
  'B' => Icons.calendar_today,
  _ => Icons.map,
};
