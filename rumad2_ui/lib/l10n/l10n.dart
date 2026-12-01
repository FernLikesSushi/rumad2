import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'remote_labels.g.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// A remote term string with a year: an ordinal period ("1er"/"2do"), an
/// optional "Sem"/"Ver" abbreviation, and whatever year follows
/// ("2026-2027", or a bare "'24" in the curriculum's term column).
final _remoteTermPattern = RegExp(r'^(1er|2do)(?: (Sem|Ver))? (\S+)$');

extension L10nHelpers on AppLocalizations {
  /// Translates a button label that comes from the remote TUI (Matricula's
  /// actions, term codes, menu options). Unlisted labels come back unchanged.
  String remoteLabel(String label) {
    for (final table in [actionLabels, periodLabels, menuLabels]) {
      final hit = table[localeName]?[label];
      if (hit != null) return hit;
    }
    return label;
  }

  /// The name of a curriculum year page ("PRIMER ANO" -> "1st Year"), or the
  /// raw heading if it isn't a known one.
  String curriculumYear(String heading) => switch (heading) {
    'PRIMER ANO' => curriculumYearsFirst,
    'SEGUNDO ANO' => curriculumYearsSecond,
    'TERCER ANO' => curriculumYearsThird,
    'CUARTO ANO' => curriculumYearsFourth,
    'QUINTO ANO' => curriculumYearsFifth,
    'SEXTO ANO' => curriculumYearsSixth,
    _ => heading,
  };

  /// Translates a remote term string that carries a year — the results
  /// headers' "1er Sem 2026-2027", the curriculum term column's "1er 24" —
  /// which no lookup table keys exactly. Anything unmatched comes back
  /// unchanged.
  String remoteTerm(String term) {
    final match = _remoteTermPattern.firstMatch(term);
    if (match == null) return term;
    final parts = [
      match[1] == '1er' ? remoteTermOrdinalFirst : remoteTermOrdinalSecond,
      switch (match[2]) {
        'Sem' => remoteTermPeriodSemester,
        'Ver' => remoteTermPeriodSummer,
        _ => null,
      },
      // "24" is the remote's abbreviation of "'24"; keep it readable.
      match[3]!.length == 2 ? "'${match[3]}" : match[3],
    ];
    return parts.nonNulls.join(' ');
  }

  /// The name of a curriculum legend marker ("^", "+", ...), or null if the
  /// marker isn't a known one.
  String? curriculumCategory(String marker) => switch (marker) {
    '^' => curriculumCategoryMajor,
    '+' => curriculumCategoryFreeElective,
    '!' => curriculumCategoryNaturalSciences,
    '@' => curriculumCategoryProfessionalElective,
    '%' => curriculumCategoryPhysicalEducation,
    '&' => curriculumCategorySocialSciencesHumanities,
    '?' => curriculumCategoryRecommendedElective,
    '/' => curriculumCategoryLanguageElective,
    _ => null,
  };

  /// Short weekday labels, Monday to Saturday (remote schedules have no
  /// Sunday).
  List<String> get weekdaysShort => [
    weekdaysShortMon,
    weekdaysShortTue,
    weekdaysShortWed,
    weekdaysShortThu,
    weekdaysShortFri,
    weekdaysShortSat,
  ];

  /// The terms of service, one string per paragraph.
  List<String> get termsOfServiceBody => [
    termsOfServiceBody1,
    termsOfServiceBody2,
    termsOfServiceBody3,
    termsOfServiceBody4,
    termsOfServiceBody5,
    termsOfServiceBody6,
    termsOfServiceBody7,
  ];
}
