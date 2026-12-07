import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'RUMAD 2 (Experimental)'**
  String get title;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @loginHint.
  ///
  /// In en, this message translates to:
  /// **'SSH credentials for the RUMAD system. If left empty, defaults to the \"estudiante\" account. Estudiante account does not use a password.'**
  String get loginHint;

  /// No description provided for @usernamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'SSH Username'**
  String get usernamePlaceholder;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'SSH Password'**
  String get passwordPlaceholder;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @resumeSession.
  ///
  /// In en, this message translates to:
  /// **'Resume session'**
  String get resumeSession;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @connectTagline1.
  ///
  /// In en, this message translates to:
  /// **'A friendly face to what you\'ve already known.'**
  String get connectTagline1;

  /// No description provided for @connectTagline2.
  ///
  /// In en, this message translates to:
  /// **'A fresh coat of paint on a rusty old machine.'**
  String get connectTagline2;

  /// No description provided for @connectTagline3.
  ///
  /// In en, this message translates to:
  /// **'With a touch of modernity and a dash of nostalgia.'**
  String get connectTagline3;

  /// No description provided for @lokiModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Loki Mode'**
  String get lokiModeBadge;

  /// No description provided for @lokiModeToast.
  ///
  /// In en, this message translates to:
  /// **'Loki mode enabled.'**
  String get lokiModeToast;

  /// No description provided for @disconnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session ended'**
  String get disconnectedTitle;

  /// No description provided for @disconnectedHint.
  ///
  /// In en, this message translates to:
  /// **'The remote system ended the session (PROCESO CONCLUIDO).'**
  String get disconnectedHint;

  /// No description provided for @connectionLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection lost'**
  String get connectionLostTitle;

  /// No description provided for @connectionLostHint.
  ///
  /// In en, this message translates to:
  /// **'The connection to the student system was interrupted. Connect again to continue.'**
  String get connectionLostHint;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @unknownHint.
  ///
  /// In en, this message translates to:
  /// **'Screen not recognized yet:'**
  String get unknownHint;

  /// No description provided for @sendPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Send text...'**
  String get sendPlaceholder;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get noticeTitle;

  /// No description provided for @courseRefusalTitle.
  ///
  /// In en, this message translates to:
  /// **'Course not accepted'**
  String get courseRefusalTitle;

  /// No description provided for @requisitePrerequisite.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get requisitePrerequisite;

  /// No description provided for @requisiteCorequisite.
  ///
  /// In en, this message translates to:
  /// **'Corequisites'**
  String get requisiteCorequisite;

  /// No description provided for @requisiteOther.
  ///
  /// In en, this message translates to:
  /// **'Other requirements'**
  String get requisiteOther;

  /// No description provided for @courseRefusalDirectorApproval.
  ///
  /// In en, this message translates to:
  /// **'DIR: requires authorization from the department director.'**
  String get courseRefusalDirectorApproval;

  /// No description provided for @authTitle.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get authTitle;

  /// No description provided for @developerMode.
  ///
  /// In en, this message translates to:
  /// **'Developer mode'**
  String get developerMode;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @devScreens.
  ///
  /// In en, this message translates to:
  /// **'Dev screens'**
  String get devScreens;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a bug'**
  String get reportBug;

  /// No description provided for @artCredit.
  ///
  /// In en, this message translates to:
  /// **'Logo and assets by Paola Alessandra'**
  String get artCredit;

  /// No description provided for @artCreditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send them bird pics!'**
  String get artCreditSubtitle;

  /// No description provided for @developerModeOff.
  ///
  /// In en, this message translates to:
  /// **'Developer mode is off.'**
  String get developerModeOff;

  /// No description provided for @navConnect.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navConnect;

  /// No description provided for @navClassEditor.
  ///
  /// In en, this message translates to:
  /// **'Class Profiles'**
  String get navClassEditor;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @mapNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location available'**
  String get mapNoLocation;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @closeMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get closeMenu;

  /// No description provided for @madeWith.
  ///
  /// In en, this message translates to:
  /// **'Made with'**
  String get madeWith;

  /// No description provided for @footerBio.
  ///
  /// In en, this message translates to:
  /// **'By a software engineer who loves sushi, cake and exploding kittens.'**
  String get footerBio;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @screenExit.
  ///
  /// In en, this message translates to:
  /// **'Leave this screen'**
  String get screenExit;

  /// No description provided for @weeklyScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Class Schedule'**
  String get weeklyScheduleTitle;

  /// No description provided for @universalHour.
  ///
  /// In en, this message translates to:
  /// **'Universal Hour'**
  String get universalHour;

  /// No description provided for @weekdaysShortMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdaysShortMon;

  /// No description provided for @weekdaysShortTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdaysShortTue;

  /// No description provided for @weekdaysShortWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdaysShortWed;

  /// No description provided for @weekdaysShortThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdaysShortThu;

  /// No description provided for @weekdaysShortFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdaysShortFri;

  /// No description provided for @weekdaysShortSat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaysShortSat;

  /// No description provided for @loginFieldsIdNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'ID Number'**
  String get loginFieldsIdNumberLabel;

  /// No description provided for @loginFieldsIdNumberHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 802-99-9999'**
  String get loginFieldsIdNumberHint;

  /// No description provided for @loginFieldsAccessCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Permanent Access Code'**
  String get loginFieldsAccessCodeLabel;

  /// No description provided for @loginFieldsAccessCodeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1234'**
  String get loginFieldsAccessCodeHint;

  /// No description provided for @loginFieldsSsnLast4Label.
  ///
  /// In en, this message translates to:
  /// **'Social Security (last 4)'**
  String get loginFieldsSsnLast4Label;

  /// No description provided for @loginFieldsSsnLast4Hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1234'**
  String get loginFieldsSsnLast4Hint;

  /// No description provided for @loginFieldsBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get loginFieldsBirthDateLabel;

  /// No description provided for @loginFieldsBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. MMDDYYYY'**
  String get loginFieldsBirthDateHint;

  /// No description provided for @loginPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'This data is not stored or transmitted anywhere except to the official TUI backend, and is only used to log in and fetch your schedule.'**
  String get loginPrivacyNotice;

  /// No description provided for @menuTitlesMainMenu.
  ///
  /// In en, this message translates to:
  /// **'MAIN MENU'**
  String get menuTitlesMainMenu;

  /// No description provided for @menuTitlesMenuDespliegue.
  ///
  /// In en, this message translates to:
  /// **'OTHER INFORMATION'**
  String get menuTitlesMenuDespliegue;

  /// No description provided for @menuTitlesSelectPeriod.
  ///
  /// In en, this message translates to:
  /// **'Select Semester'**
  String get menuTitlesSelectPeriod;

  /// No description provided for @horarioMatriculaTitle.
  ///
  /// In en, this message translates to:
  /// **'Enrollment Schedule'**
  String get horarioMatriculaTitle;

  /// No description provided for @searchHintsHorarioCurso.
  ///
  /// In en, this message translates to:
  /// **'Course (e.g. QUIM3001L) - you may enter just the subject (QUIM) to see all courses in that subject'**
  String get searchHintsHorarioCurso;

  /// No description provided for @searchHintsHorarioSeccion.
  ///
  /// In en, this message translates to:
  /// **'Section (e.g. 001#) Leave blank to see all sections'**
  String get searchHintsHorarioSeccion;

  /// No description provided for @processingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still processing...'**
  String get processingTitle;

  /// No description provided for @matriculaTitle.
  ///
  /// In en, this message translates to:
  /// **'E N R O L L M E N T'**
  String get matriculaTitle;

  /// No description provided for @ajustesTicketLink.
  ///
  /// In en, this message translates to:
  /// **'Ajustes Ticket Link'**
  String get ajustesTicketLink;

  /// No description provided for @sectionClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get sectionClosed;

  /// No description provided for @matriculaNoSections.
  ///
  /// In en, this message translates to:
  /// **'No sections available'**
  String get matriculaNoSections;

  /// No description provided for @matriculaSectionPrompt.
  ///
  /// In en, this message translates to:
  /// **'Section for {course}'**
  String matriculaSectionPrompt(String course);

  /// No description provided for @matriculaColumnsCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get matriculaColumnsCourse;

  /// No description provided for @matriculaColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get matriculaColumnsSection;

  /// No description provided for @matriculaColumnsCredits.
  ///
  /// In en, this message translates to:
  /// **'Cr.'**
  String get matriculaColumnsCredits;

  /// No description provided for @matriculaColumnsStatus.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get matriculaColumnsStatus;

  /// No description provided for @courseResultsColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Sec.'**
  String get courseResultsColumnsSection;

  /// No description provided for @courseResultsColumnsRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get courseResultsColumnsRoom;

  /// No description provided for @courseResultsColumnsSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get courseResultsColumnsSchedule;

  /// No description provided for @courseResultsColumnsCredits.
  ///
  /// In en, this message translates to:
  /// **'Cr.'**
  String get courseResultsColumnsCredits;

  /// No description provided for @courseResultsColumnsProfessor.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get courseResultsColumnsProfessor;

  /// No description provided for @courseResultsColumnsCapacity.
  ///
  /// In en, this message translates to:
  /// **'Cap.'**
  String get courseResultsColumnsCapacity;

  /// No description provided for @courseResultsColumnsUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get courseResultsColumnsUsed;

  /// No description provided for @courseResultsColumnsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Avail.'**
  String get courseResultsColumnsAvailable;

  /// No description provided for @confirmedScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmed Schedule'**
  String get confirmedScheduleTitle;

  /// No description provided for @unconfirmedScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed Schedule'**
  String get unconfirmedScheduleTitle;

  /// No description provided for @confirmedScheduleColumnsCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get confirmedScheduleColumnsCourse;

  /// No description provided for @confirmedScheduleColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get confirmedScheduleColumnsSection;

  /// No description provided for @confirmedScheduleColumnsCredits.
  ///
  /// In en, this message translates to:
  /// **'Cr.'**
  String get confirmedScheduleColumnsCredits;

  /// No description provided for @confirmedScheduleColumnsRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get confirmedScheduleColumnsRoom;

  /// No description provided for @confirmedScheduleColumnsProfessor.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get confirmedScheduleColumnsProfessor;

  /// No description provided for @curriculumTitle.
  ///
  /// In en, this message translates to:
  /// **'Curriculum Evaluation'**
  String get curriculumTitle;

  /// No description provided for @curriculumSemestersFirst.
  ///
  /// In en, this message translates to:
  /// **'First Semester'**
  String get curriculumSemestersFirst;

  /// No description provided for @curriculumSemestersSecond.
  ///
  /// In en, this message translates to:
  /// **'Second Semester'**
  String get curriculumSemestersSecond;

  /// No description provided for @curriculumYearsFirst.
  ///
  /// In en, this message translates to:
  /// **'1st Year'**
  String get curriculumYearsFirst;

  /// No description provided for @curriculumYearsSecond.
  ///
  /// In en, this message translates to:
  /// **'2nd Year'**
  String get curriculumYearsSecond;

  /// No description provided for @curriculumYearsThird.
  ///
  /// In en, this message translates to:
  /// **'3rd Year'**
  String get curriculumYearsThird;

  /// No description provided for @curriculumYearsFourth.
  ///
  /// In en, this message translates to:
  /// **'4th Year'**
  String get curriculumYearsFourth;

  /// No description provided for @curriculumYearsFifth.
  ///
  /// In en, this message translates to:
  /// **'5th Year'**
  String get curriculumYearsFifth;

  /// No description provided for @curriculumYearsSixth.
  ///
  /// In en, this message translates to:
  /// **'6th Year'**
  String get curriculumYearsSixth;

  /// No description provided for @curriculumPagesNotUsed.
  ///
  /// In en, this message translates to:
  /// **'Courses not used in the curriculum'**
  String get curriculumPagesNotUsed;

  /// No description provided for @curriculumPagesNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Curriculum courses not yet taken'**
  String get curriculumPagesNotTaken;

  /// No description provided for @curriculumPagesSummary.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get curriculumPagesSummary;

  /// No description provided for @curriculumPagesIndices.
  ///
  /// In en, this message translates to:
  /// **'Indices'**
  String get curriculumPagesIndices;

  /// No description provided for @curriculumColumnsCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get curriculumColumnsCourse;

  /// No description provided for @curriculumColumnsCredits.
  ///
  /// In en, this message translates to:
  /// **'Cr.'**
  String get curriculumColumnsCredits;

  /// No description provided for @curriculumColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Sec.'**
  String get curriculumColumnsSection;

  /// No description provided for @curriculumColumnsGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get curriculumColumnsGrade;

  /// No description provided for @curriculumColumnsHonorPoints.
  ///
  /// In en, this message translates to:
  /// **'H.P.'**
  String get curriculumColumnsHonorPoints;

  /// No description provided for @curriculumColumnsTerm.
  ///
  /// In en, this message translates to:
  /// **'Term'**
  String get curriculumColumnsTerm;

  /// No description provided for @curriculumColumnsGpa.
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get curriculumColumnsGpa;

  /// No description provided for @curriculumStatusEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get curriculumStatusEnrolled;

  /// No description provided for @curriculumStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get curriculumStatusPending;

  /// No description provided for @curriculumCreditsCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get curriculumCreditsCurriculum;

  /// No description provided for @curriculumCreditsApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get curriculumCreditsApproved;

  /// No description provided for @curriculumCreditsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get curriculumCreditsRemaining;

  /// No description provided for @curriculumCreditsEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get curriculumCreditsEnrolled;

  /// No description provided for @curriculumIndicesMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get curriculumIndicesMajor;

  /// No description provided for @curriculumIndicesGraduation.
  ///
  /// In en, this message translates to:
  /// **'Graduation'**
  String get curriculumIndicesGraduation;

  /// No description provided for @curriculumIndicesGeneral.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get curriculumIndicesGeneral;

  /// No description provided for @curriculumCategoryMajor.
  ///
  /// In en, this message translates to:
  /// **'Major course'**
  String get curriculumCategoryMajor;

  /// No description provided for @curriculumCategoryFreeElective.
  ///
  /// In en, this message translates to:
  /// **'Free elective'**
  String get curriculumCategoryFreeElective;

  /// No description provided for @curriculumCategoryNaturalSciences.
  ///
  /// In en, this message translates to:
  /// **'Natural sciences'**
  String get curriculumCategoryNaturalSciences;

  /// No description provided for @curriculumCategoryProfessionalElective.
  ///
  /// In en, this message translates to:
  /// **'Professional elective'**
  String get curriculumCategoryProfessionalElective;

  /// No description provided for @curriculumCategoryPhysicalEducation.
  ///
  /// In en, this message translates to:
  /// **'Physical education'**
  String get curriculumCategoryPhysicalEducation;

  /// No description provided for @curriculumCategorySocialSciencesHumanities.
  ///
  /// In en, this message translates to:
  /// **'Social sciences & humanities'**
  String get curriculumCategorySocialSciencesHumanities;

  /// No description provided for @curriculumCategoryRecommendedElective.
  ///
  /// In en, this message translates to:
  /// **'Recommended elective'**
  String get curriculumCategoryRecommendedElective;

  /// No description provided for @curriculumCategoryLanguageElective.
  ///
  /// In en, this message translates to:
  /// **'Language elective'**
  String get curriculumCategoryLanguageElective;

  /// No description provided for @remoteTermOrdinalFirst.
  ///
  /// In en, this message translates to:
  /// **'1st'**
  String get remoteTermOrdinalFirst;

  /// No description provided for @remoteTermOrdinalSecond.
  ///
  /// In en, this message translates to:
  /// **'2nd'**
  String get remoteTermOrdinalSecond;

  /// No description provided for @remoteTermPeriodSemester.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get remoteTermPeriodSemester;

  /// No description provided for @remoteTermPeriodSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get remoteTermPeriodSummer;

  /// No description provided for @syncQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Sync limit reached: profile changes will only be saved on this device.'**
  String get syncQuotaExceeded;

  /// No description provided for @syncConflictCopy.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" was edited on another device; your version was saved as \"{copy}\".'**
  String syncConflictCopy(String name, String copy);

  /// No description provided for @customSectionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add section manually'**
  String get customSectionDialogTitle;

  /// No description provided for @customSectionDialogCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get customSectionDialogCredits;

  /// No description provided for @customSectionDialogOptional.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get customSectionDialogOptional;

  /// No description provided for @customSectionDialogStart.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get customSectionDialogStart;

  /// No description provided for @customSectionDialogEnd.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get customSectionDialogEnd;

  /// No description provided for @customSectionDialogAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get customSectionDialogAddTime;

  /// No description provided for @customSectionDialogRemoveTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get customSectionDialogRemoveTime;

  /// No description provided for @customSectionDialogAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get customSectionDialogAdd;

  /// No description provided for @customSectionDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get customSectionDialogCancel;

  /// No description provided for @customSectionDialogDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'This section is already in the profile.'**
  String get customSectionDialogDuplicateError;

  /// No description provided for @customSectionDialogTimeError.
  ///
  /// In en, this message translates to:
  /// **'End time must be after start time.'**
  String get customSectionDialogTimeError;

  /// No description provided for @enrollAll.
  ///
  /// In en, this message translates to:
  /// **'Enroll all'**
  String get enrollAll;

  /// No description provided for @launcherTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get launcherTitle;

  /// No description provided for @launcherFlowsCurriculumLabel.
  ///
  /// In en, this message translates to:
  /// **'Curriculum'**
  String get launcherFlowsCurriculumLabel;

  /// No description provided for @launcherFlowsCurriculumDescription.
  ///
  /// In en, this message translates to:
  /// **'Your curriculum evaluation'**
  String get launcherFlowsCurriculumDescription;

  /// No description provided for @launcherFlowsRegistrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get launcherFlowsRegistrationLabel;

  /// No description provided for @launcherFlowsRegistrationDescription.
  ///
  /// In en, this message translates to:
  /// **'The courses you\'re registered in'**
  String get launcherFlowsRegistrationDescription;

  /// No description provided for @launcherFlowsCourseSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Course search'**
  String get launcherFlowsCourseSearchLabel;

  /// No description provided for @launcherFlowsCourseSearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Open sections of a course'**
  String get launcherFlowsCourseSearchDescription;

  /// No description provided for @launcherFlowsMatriculateLabel.
  ///
  /// In en, this message translates to:
  /// **'Matriculate'**
  String get launcherFlowsMatriculateLabel;

  /// No description provided for @launcherFlowsMatriculateDescription.
  ///
  /// In en, this message translates to:
  /// **'Add, drop or change sections'**
  String get launcherFlowsMatriculateDescription;

  /// No description provided for @launcherAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced mode'**
  String get launcherAdvanced;

  /// No description provided for @launcherAdvancedDescription.
  ///
  /// In en, this message translates to:
  /// **'Browse the system screen by screen'**
  String get launcherAdvancedDescription;

  /// No description provided for @launcherHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get launcherHome;

  /// No description provided for @termPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Which term?'**
  String get termPromptTitle;

  /// No description provided for @enrollDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enroll profile'**
  String get enrollDialogTitle;

  /// No description provided for @enrollDialogTermsFirstSemester.
  ///
  /// In en, this message translates to:
  /// **'1st semester'**
  String get enrollDialogTermsFirstSemester;

  /// No description provided for @enrollDialogTermsSecondSemester.
  ///
  /// In en, this message translates to:
  /// **'2nd semester'**
  String get enrollDialogTermsSecondSemester;

  /// No description provided for @enrollDialogTermsFirstSummer.
  ///
  /// In en, this message translates to:
  /// **'1st summer or extended summer'**
  String get enrollDialogTermsFirstSummer;

  /// No description provided for @enrollDialogTermsSecondSummer.
  ///
  /// In en, this message translates to:
  /// **'2nd summer or early admission'**
  String get enrollDialogTermsSecondSummer;

  /// No description provided for @enrollDialogCredentials.
  ///
  /// In en, this message translates to:
  /// **'Login details'**
  String get enrollDialogCredentials;

  /// No description provided for @enrollDialogCredentialsSaved.
  ///
  /// In en, this message translates to:
  /// **'Kept in memory until you close the app.'**
  String get enrollDialogCredentialsSaved;

  /// No description provided for @enrollDialogCredentialsMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your login details to enroll.'**
  String get enrollDialogCredentialsMissing;

  /// No description provided for @enrollDialogCredentialsRejected.
  ///
  /// In en, this message translates to:
  /// **'The system rejected your login details. Enter them again.'**
  String get enrollDialogCredentialsRejected;

  /// No description provided for @enrollDialogChangeCredentials.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get enrollDialogChangeCredentials;

  /// No description provided for @enrollDialogForgetCredentials.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get enrollDialogForgetCredentials;

  /// No description provided for @enrollDialogSaveCredentials.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get enrollDialogSaveCredentials;

  /// No description provided for @enrollDialogStart.
  ///
  /// In en, this message translates to:
  /// **'Enroll'**
  String get enrollDialogStart;

  /// No description provided for @enrollDialogStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get enrollDialogStop;

  /// No description provided for @enrollDialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get enrollDialogClose;

  /// No description provided for @enrollDialogAttempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt {attempt} of {max}'**
  String enrollDialogAttempt(int attempt, int max);

  /// No description provided for @enrollDialogRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying: {reason}'**
  String enrollDialogRetrying(String reason);

  /// No description provided for @enrollDialogDone.
  ///
  /// In en, this message translates to:
  /// **'Finished.'**
  String get enrollDialogDone;

  /// No description provided for @enrollDialogCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped.'**
  String get enrollDialogCancelled;

  /// No description provided for @enrollDialogFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {reason}'**
  String enrollDialogFailed(String reason);

  /// No description provided for @enrollDialogTermUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Registration is not open for {term} right now. Try again later, or pick another term.'**
  String enrollDialogTermUnavailable(String term);

  /// No description provided for @enrollDialogErrorDetails.
  ///
  /// In en, this message translates to:
  /// **'Show full error'**
  String get enrollDialogErrorDetails;

  /// No description provided for @enrollDialogError.
  ///
  /// In en, this message translates to:
  /// **'Error: {course}'**
  String enrollDialogError(String course);

  /// No description provided for @enrollDialogStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get enrollDialogStatusPending;

  /// No description provided for @enrollDialogStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get enrollDialogStatusRunning;

  /// No description provided for @enrollDialogStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get enrollDialogStatusDone;

  /// No description provided for @enrollDialogStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Already enrolled'**
  String get enrollDialogStatusSkipped;

  /// No description provided for @enrollDialogStatusSectionConflict.
  ///
  /// In en, this message translates to:
  /// **'Already in other section'**
  String get enrollDialogStatusSectionConflict;

  /// No description provided for @enrollDialogStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get enrollDialogStatusFailed;

  /// No description provided for @enrollDialogAllowSectionChanges.
  ///
  /// In en, this message translates to:
  /// **'Allow section changes'**
  String get enrollDialogAllowSectionChanges;

  /// No description provided for @enrollDialogProgress.
  ///
  /// In en, this message translates to:
  /// **'{resolved, plural, =1{1 of {total} course processed} other{{resolved} of {total} courses processed}}'**
  String enrollDialogProgress(int resolved, int total);

  /// No description provided for @newProfileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'New class profile'**
  String get newProfileDialogTitle;

  /// No description provided for @newProfileDialogNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get newProfileDialogNamePlaceholder;

  /// No description provided for @newProfileDialogCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get newProfileDialogCreate;

  /// No description provided for @newProfileDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get newProfileDialogCancel;

  /// No description provided for @newProfileDialogDuplicateError.
  ///
  /// In en, this message translates to:
  /// **'A profile with that name already exists.'**
  String get newProfileDialogDuplicateError;

  /// No description provided for @classPreviewPicker.
  ///
  /// In en, this message translates to:
  /// **'Select a class profile'**
  String get classPreviewPicker;

  /// No description provided for @exportProfile.
  ///
  /// In en, this message translates to:
  /// **'Export profile'**
  String get exportProfile;

  /// No description provided for @importProfile.
  ///
  /// In en, this message translates to:
  /// **'Import profile'**
  String get importProfile;

  /// No description provided for @profileExported.
  ///
  /// In en, this message translates to:
  /// **'Exported \"{name}\".'**
  String profileExported(String name);

  /// No description provided for @profileExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the profile: {error}'**
  String profileExportFailed(String error);

  /// No description provided for @profileImported.
  ///
  /// In en, this message translates to:
  /// **'Imported \"{name}\".'**
  String profileImported(String name);

  /// No description provided for @profileImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import the profile: {error}'**
  String profileImportFailed(String error);

  /// No description provided for @classPreviewViewTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get classPreviewViewTable;

  /// No description provided for @classPreviewViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get classPreviewViewCalendar;

  /// No description provided for @classPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Select or create a profile to see its courses.'**
  String get classPreviewEmpty;

  /// No description provided for @totalCredits.
  ///
  /// In en, this message translates to:
  /// **'Total credits'**
  String get totalCredits;

  /// No description provided for @classProfileColumnsCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get classProfileColumnsCourse;

  /// No description provided for @classProfileColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get classProfileColumnsSection;

  /// No description provided for @classProfileColumnsRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get classProfileColumnsRoom;

  /// No description provided for @classProfileColumnsSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get classProfileColumnsSchedule;

  /// No description provided for @classProfileColumnsCredits.
  ///
  /// In en, this message translates to:
  /// **'Cr.'**
  String get classProfileColumnsCredits;

  /// No description provided for @classProfileColumnsProfessor.
  ///
  /// In en, this message translates to:
  /// **'Professor'**
  String get classProfileColumnsProfessor;

  /// No description provided for @addToClassProfile.
  ///
  /// In en, this message translates to:
  /// **'Add to {profileName}'**
  String addToClassProfile(String profileName);

  /// No description provided for @addToClassProfileDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Select a class profile first'**
  String get addToClassProfileDisabledHint;

  /// No description provided for @removeFromClassProfile.
  ///
  /// In en, this message translates to:
  /// **'Remove from class profile'**
  String get removeFromClassProfile;

  /// No description provided for @courseAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Course added to class profile.'**
  String get courseAddedToast;

  /// No description provided for @courseRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Course removed from class profile.'**
  String get courseRemovedToast;

  /// No description provided for @openInMapsGoogle.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInMapsGoogle;

  /// No description provided for @openInMapsApple.
  ///
  /// In en, this message translates to:
  /// **'Open in Apple Maps'**
  String get openInMapsApple;

  /// No description provided for @openInMapsWaze.
  ///
  /// In en, this message translates to:
  /// **'Open in Waze'**
  String get openInMapsWaze;

  /// No description provided for @roomCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Room code (e.g. S200)'**
  String get roomCodePlaceholder;

  /// No description provided for @roomCodeListButton.
  ///
  /// In en, this message translates to:
  /// **'View all rooms'**
  String get roomCodeListButton;

  /// No description provided for @roomCodeListTitle.
  ///
  /// In en, this message translates to:
  /// **'Room codes'**
  String get roomCodeListTitle;

  /// No description provided for @disclaimerNotice.
  ///
  /// In en, this message translates to:
  /// **'RUMAD2 is not affiliated with, endorsed by, or sponsored by the University of Puerto Rico at Mayagüez (UPRM). \"RUMAD\", \"UPRM\", and the university\'s other names and marks are the property of UPRM.'**
  String get disclaimerNotice;

  /// No description provided for @termsOfServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfServiceTitle;

  /// No description provided for @termsOfServiceBody1.
  ///
  /// In en, this message translates to:
  /// **'RUMAD2 is an unofficial, independent client for the University of Puerto Rico at Mayagüez\'s (UPRM) student registration system. It is not affiliated with, endorsed by, or sponsored by UPRM or the University of Puerto Rico. \"UPRM\", \"RUMAD\" (as the official system\'s own name), and any other university name, logo, or mark referenced in this app are the property of their respective owners and are used here strictly to describe the system this app connects to.'**
  String get termsOfServiceBody1;

  /// No description provided for @termsOfServiceBody2.
  ///
  /// In en, this message translates to:
  /// **'This app works by connecting, over SSH, directly to UPRM\'s own official system using the credentials you provide. Those credentials are sent only to that official system and are not stored or transmitted anywhere else.'**
  String get termsOfServiceBody2;

  /// No description provided for @termsOfServiceBody3.
  ///
  /// In en, this message translates to:
  /// **'This app is provided \"as is\", without warranty of any kind, express or implied, including but not limited to warranties of uninterrupted operation, accuracy of the information displayed, or availability of the remote system, which is entirely outside our control.'**
  String get termsOfServiceBody3;

  /// No description provided for @termsOfServiceBody4.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for verifying any critical information (registration, schedule, deadlines, balances, etc.) directly against UPRM\'s official systems before acting on it.'**
  String get termsOfServiceBody4;

  /// No description provided for @termsOfServiceBody5.
  ///
  /// In en, this message translates to:
  /// **'To the fullest extent permitted by law, this app\'s developers and maintainers are not liable for any damages, losses, or harm of any kind arising from the use of, or inability to use, this app, including registration errors.'**
  String get termsOfServiceBody5;

  /// No description provided for @termsOfServiceBody6.
  ///
  /// In en, this message translates to:
  /// **'Use of this app is also subject to UPRM\'s own applicable terms, policies, and regulations governing use of its systems.'**
  String get termsOfServiceBody6;

  /// No description provided for @termsOfServiceBody7.
  ///
  /// In en, this message translates to:
  /// **'These terms may be updated at any time; continued use of the app after a change constitutes acceptance of the revised terms.'**
  String get termsOfServiceBody7;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionTitle;

  /// No description provided for @notPortedYet.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get notPortedYet;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
