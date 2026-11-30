import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rumad2_ui/l10n/l10n.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final es = lookupAppLocalizations(const Locale('es'));

  test('placeholders are filled in', () {
    expect(en.enrollDialogAttempt(2, 5), 'Attempt 2 of 5');
    expect(es.enrollDialogAttempt(2, 5), 'Intento 2 de 5');
    expect(es.matriculaSectionPrompt('QUIM3001'), 'Sección para QUIM3001');
  });

  test('remote labels translate, falling back to the raw text', () {
    expect(en.remoteLabel('1erSem'), '1st Semester');
    expect(es.remoteLabel('1erSem'), '1er Semestre');
    expect(en.remoteLabel('NotARealLabel'), 'NotARealLabel');
  });

  test('curriculum markers, weekdays and terms', () {
    expect(es.curriculumCategory('^'), 'Curso de Especialidad');
    expect(en.curriculumCategory('x'), isNull);
    expect(en.weekdaysShort, hasLength(6));
    expect(es.termsOfServiceBody, everyElement(isNotEmpty));
  });
}
