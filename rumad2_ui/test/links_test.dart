import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/course_link.dart';
import 'package:rumad2_ui/components/room_link.dart';
import 'package:rumad2_ui/components/text_link.dart';
import 'package:rumad2_ui/provider/syllabi.dart';
import 'package:rumad2_ui/router/router.dart';

void main() {
  test('syllabi keep the first URL, keyed without spaces', () {
    final syllabi = parseSyllabi(
      '{"HIST 3455": ["a", "b"], "QUIM 3001": [], "INGL3101": ["c"]}',
    );
    expect(syllabi, {'HIST3455': 'a', 'INGL3101': 'c'});
    expect(normalizeCourseCode(' hist 3455 '), 'HIST3455');
  });

  test('the bundled syllabi parse', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(syllabiProvider.future), isNotEmpty);
  });

  Future<void> pump(WidgetTester tester, Widget child, {GoRouter? router}) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            syllabiProvider.overrideWith((ref) => {'HIST3455': 'https://x'}),
          ],
          child: router == null
              ? MaterialApp(home: Scaffold(body: child))
              : MaterialApp.router(routerConfig: router),
        ),
      );

  /// Whether the [TextLink] showing [text] can be tapped.
  bool linked(WidgetTester tester, String text) =>
      tester.widget<TextLink>(find.widgetWithText(TextLink, text)).onTap !=
      null;

  testWidgets('course codes link only when they have a syllabus', (
    tester,
  ) async {
    await pump(
      tester,
      const Column(
        children: [
          CourseLink(course: 'HIST 3455'),
          CourseLink(course: 'QUIM3001'),
        ],
      ),
    );
    await tester.pump();
    expect(linked(tester, 'HIST 3455'), isTrue);
    expect(linked(tester, 'QUIM3001'), isFalse);
  });

  testWidgets('rooms open the map on that room', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: RoomLink(room: 's 113')),
        ),
        GoRoute(
          path: '${Routes.map}/:room',
          builder: (_, state) => Text('map ${state.pathParameters['room']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pump(tester, const SizedBox(), router: router);

    await tester.tap(find.text('s 113'));
    await tester.pumpAndSettle();
    expect(find.text('map S113'), findsOneWidget);
  });
}
