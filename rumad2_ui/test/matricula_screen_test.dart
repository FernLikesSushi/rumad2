import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rumad2_ui/components/screens/matricula_screen.dart';
import 'package:rumad2_ui/l10n/l10n.dart';
import 'package:rumad2_ui/src/rust/api/mirror_types.dart';

Future<void> _pumpSection(
  WidgetTester tester, {
  required List<PanelSection> sections,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MatriculaScreenView(
            screen: MatriculaScreen(
              courses: const [],
              mode: MatriculaMode.section(
                course: 'FILO 3001',
                sections: sections,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('an empty section panel says no sections are available', (
    tester,
  ) async {
    await _pumpSection(tester, sections: const []);

    expect(find.text('No sections available'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('listed sections render instead of the empty message', (
    tester,
  ) async {
    await _pumpSection(
      tester,
      sections: const [
        PanelSection(section: '030', open: true),
        PanelSection(section: '060', open: false),
      ],
    );

    expect(find.text('030'), findsOneWidget);
    expect(find.text('060'), findsOneWidget);
    expect(find.text('No sections available'), findsNothing);
  });

  testWidgets('the empty message follows the app locale', (tester) async {
    await _pumpSection(tester, sections: const [], locale: const Locale('es'));

    expect(find.text('No hay secciones disponibles'), findsOneWidget);
  });
}
