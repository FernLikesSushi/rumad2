import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/course_table.dart';
import 'package:rumad2_ui/components/layout.dart';

class _Section {
  const _Section({
    required this.section,
    required this.room,
    required this.schedule,
    required this.professor,
  });

  final String section;
  final String room;
  final String schedule;
  final String professor;
}

const _sections = [
  _Section(
    section: '101 *',
    room: 'CI103',
    schedule: 'LW 4:00- 5:15pm',
    professor: 'GRETCHEN BONILLA CARMEN',
  ),
];

/// The CourseResults table: the widest one the app renders (8 columns plus
/// the per-row action button).
Widget _resultsTable() => CourseTable<_Section>(
  rows: _sections,
  stretch: true,
  columns: [
    CourseColumn('Section', (s) => Text(s.section)),
    CourseColumn('Room', (s) => Text(s.room), flex: 2),
    CourseColumn('Schedule', (s) => Text(s.schedule), flex: 3),
    CourseColumn('Credits', (s) => const Text('4'), numeric: true),
    CourseColumn('Professor', (s) => Text(s.professor), flex: 4),
    CourseColumn('Capacity', (s) => const Text('57'), numeric: true),
    CourseColumn('Used', (s) => const Text('15'), numeric: true),
    CourseColumn('Available', (s) => const Text('42'), numeric: true),
  ],
  card: (s, action) => Text('card ${s.section}'),
  action: (_) => const Icon(Icons.add),
);

Future<void> _pumpAtWidth(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Padding(padding: const EdgeInsets.all(16), child: _resultsTable()),
    ),
  );
}

void main() {
  // The widths where the table shows but a natural-width table of this many
  // columns ran past the right edge of the window.
  for (final width in [961.0, 1010.0, 1200.0]) {
    testWidgets('stretched table fits a $width-wide window', (tester) async {
      await _pumpAtWidth(tester, width);

      expect(find.text('Available'), findsOneWidget);
      final table = tester.getRect(find.byType(Table));
      expect(table.left, greaterThanOrEqualTo(0));
      expect(table.right, lessThanOrEqualTo(width));
    });
  }

  testWidgets('shows cards below the table breakpoint', (tester) async {
    await _pumpAtWidth(tester, Breakpoint.md - 1);

    expect(find.byType(Table), findsNothing);
    expect(find.text('card 101 *'), findsOneWidget);
  });
}
