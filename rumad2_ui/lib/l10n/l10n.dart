import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'remote_labels.g.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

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
