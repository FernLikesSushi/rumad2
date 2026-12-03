import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Dialog;
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/pages/session_page.dart';
import 'package:rumad2_ui/provider/session.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';

ClassifiedScreen _altas(Dialog dialog) => ClassifiedScreen(
  screen: const TuiScreen.matricula(
    MatriculaScreen(courses: [], mode: MatriculaMode.altas()),
  ),
  dialog: dialog,
  canExit: true,
  canContinue: false,
);

Future<void> _pumpSession(
  WidgetTester tester,
  ClassifiedScreen screen, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        rumadScreensProvider.overrideWith((ref) => Stream.value(screen)),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SessionPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const prerequisiteRefusal = Dialog.courseRefusal(
    reasons: [
      'NO es curso GRADO',
      'QUIM5091 * NO cumple con los prerrequisitos o correquisitos',
    ],
    requisites: [
      Requisite(kind: RequisiteKind.prerequisite, text: 'MATE4031 O DIR'),
      Requisite(kind: RequisiteKind.corequisite, text: 'MATE4057'),
    ],
    directorApproval: true,
  );

  testWidgets('shows the reasons, labeled requisites and what DIR means', (
    tester,
  ) async {
    await _pumpSession(tester, _altas(prerequisiteRefusal));

    expect(find.text('Course not accepted'), findsOneWidget);
    expect(find.text('NO es curso GRADO'), findsOneWidget);
    expect(
      find.text('QUIM5091 * NO cumple con los prerrequisitos o correquisitos'),
      findsOneWidget,
    );
    expect(find.text('Prerequisites: MATE4031 O DIR'), findsOneWidget);
    expect(find.text('Corequisites: MATE4057'), findsOneWidget);
    expect(
      find.text('DIR: requires authorization from the department director.'),
      findsOneWidget,
    );
  });

  testWidgets('a refusal without DIR has no director line', (tester) async {
    await _pumpSession(
      tester,
      _altas(
        const Dialog.courseRefusal(
          reasons: ['FISI4071 * Curso en expediente'],
          requisites: [],
          directorApproval: false,
        ),
      ),
    );

    expect(find.text('FISI4071 * Curso en expediente'), findsOneWidget);
    expect(find.textContaining('DIR:'), findsNothing);
    expect(find.textContaining('Prerequisites'), findsNothing);
  });

  testWidgets('labels and the DIR line follow the locale', (tester) async {
    await _pumpSession(
      tester,
      _altas(prerequisiteRefusal),
      locale: const Locale('es'),
    );

    expect(find.text('Curso no aceptado'), findsOneWidget);
    expect(find.text('Prerrequisitos: MATE4031 O DIR'), findsOneWidget);
    expect(
      find.text('DIR: requiere autorización del director del departamento.'),
      findsOneWidget,
    );
  });
}
