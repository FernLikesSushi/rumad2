// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'RUMAD 2 (Experimental)';

  @override
  String get loading => 'Loading';

  @override
  String get close => 'Close';

  @override
  String get loginHint =>
      'SSH credentials for the RUMAD system. If left empty, defaults to the \"estudiante\" account. Estudiante account does not use a password.';

  @override
  String get usernamePlaceholder => 'SSH Username';

  @override
  String get passwordPlaceholder => 'SSH Password';

  @override
  String get connect => 'Connect';

  @override
  String get resumeSession => 'Resume session';

  @override
  String get connecting => 'Connecting...';

  @override
  String get connectTagline1 =>
      'A friendly face to what you\'ve already known.';

  @override
  String get connectTagline2 => 'A fresh coat of paint on a rusty old machine.';

  @override
  String get connectTagline3 =>
      'With a touch of modernity and a dash of nostalgia.';

  @override
  String get lokiModeBadge => 'Loki Mode';

  @override
  String get lokiModeToast => 'Loki mode enabled.';

  @override
  String get disconnectedTitle => 'Session ended';

  @override
  String get disconnectedHint =>
      'The remote system ended the session (PROCESO CONCLUIDO).';

  @override
  String get connectionLostTitle => 'Connection lost';

  @override
  String get connectionLostHint =>
      'The connection to the student system was interrupted. Connect again to continue.';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get unknownHint => 'Screen not recognized yet:';

  @override
  String get sendPlaceholder => 'Send text...';

  @override
  String get login => 'Log in';

  @override
  String get send => 'Send';

  @override
  String get logout => 'Log out';

  @override
  String get errorTitle => 'Error';

  @override
  String get noticeTitle => 'Notice';

  @override
  String get courseRefusalTitle => 'Course not accepted';

  @override
  String get requisitePrerequisite => 'Prerequisites';

  @override
  String get requisiteCorequisite => 'Corequisites';

  @override
  String get requisiteOther => 'Other requirements';

  @override
  String get courseRefusalDirectorApproval =>
      'DIR: requires authorization from the department director.';

  @override
  String get authTitle => 'Authentication';

  @override
  String get developerMode => 'Developer mode';

  @override
  String get settings => 'Settings';

  @override
  String get devScreens => 'Dev screens';

  @override
  String get reportBug => 'Report a bug';

  @override
  String get artCredit => 'Logo and assets by Paola Alessandra';

  @override
  String get artCreditSubtitle => 'Send them bird pics!';

  @override
  String get developerModeOff => 'Developer mode is off.';

  @override
  String get navConnect => 'Home';

  @override
  String get navClassEditor => 'Class Profiles';

  @override
  String get navMap => 'Map';

  @override
  String get mapNoLocation => 'No location available';

  @override
  String get openMenu => 'Open menu';

  @override
  String get closeMenu => 'Close menu';

  @override
  String get madeWith => 'Made with';

  @override
  String get footerBio =>
      'By a software engineer who loves sushi, cake and exploding kittens.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get screenExit => 'Leave this screen';

  @override
  String get weeklyScheduleTitle => 'Class Schedule';

  @override
  String get universalHour => 'Universal Hour';

  @override
  String get weekdaysShortMon => 'Mon';

  @override
  String get weekdaysShortTue => 'Tue';

  @override
  String get weekdaysShortWed => 'Wed';

  @override
  String get weekdaysShortThu => 'Thu';

  @override
  String get weekdaysShortFri => 'Fri';

  @override
  String get weekdaysShortSat => 'Sat';

  @override
  String get loginFieldsIdNumberLabel => 'ID Number';

  @override
  String get loginFieldsIdNumberHint => 'e.g. 802-99-9999';

  @override
  String get loginFieldsAccessCodeLabel => 'Permanent Access Code';

  @override
  String get loginFieldsAccessCodeHint => 'e.g. 1234';

  @override
  String get loginFieldsSsnLast4Label => 'Social Security (last 4)';

  @override
  String get loginFieldsSsnLast4Hint => 'e.g. 1234';

  @override
  String get loginFieldsBirthDateLabel => 'Date of Birth';

  @override
  String get loginFieldsBirthDateHint => 'e.g. MMDDYYYY';

  @override
  String get loginPrivacyNotice =>
      'This data is not stored or transmitted anywhere except to the official TUI backend, and is only used to log in and fetch your schedule.';

  @override
  String get menuTitlesMainMenu => 'MAIN MENU';

  @override
  String get menuTitlesMenuDespliegue => 'OTHER INFORMATION';

  @override
  String get menuTitlesSelectPeriod => 'Select Semester';

  @override
  String get horarioMatriculaTitle => 'Enrollment Schedule';

  @override
  String get searchHintsHorarioCurso =>
      'Course (e.g. QUIM3001L) - you may enter just the subject (QUIM) to see all courses in that subject';

  @override
  String get searchHintsHorarioSeccion =>
      'Section (e.g. 001#) Leave blank to see all sections';

  @override
  String get processingTitle => 'Still processing...';

  @override
  String get matriculaTitle => 'E N R O L L M E N T';

  @override
  String get ajustesTicketLink => 'Ajustes Ticket Link';

  @override
  String get sectionClosed => 'Closed';

  @override
  String get matriculaNoSections => 'No sections available';

  @override
  String matriculaSectionPrompt(String course) {
    return 'Section for $course';
  }

  @override
  String get matriculaColumnsCourse => 'Course';

  @override
  String get matriculaColumnsSection => 'Section';

  @override
  String get matriculaColumnsCredits => 'Cr.';

  @override
  String get matriculaColumnsStatus => 'Grade';

  @override
  String get courseResultsColumnsSection => 'Sec.';

  @override
  String get courseResultsColumnsRoom => 'Room';

  @override
  String get courseResultsColumnsSchedule => 'Schedule';

  @override
  String get courseResultsColumnsCredits => 'Cr.';

  @override
  String get courseResultsColumnsProfessor => 'Professor';

  @override
  String get courseResultsColumnsCapacity => 'Cap.';

  @override
  String get courseResultsColumnsUsed => 'Used';

  @override
  String get courseResultsColumnsAvailable => 'Avail.';

  @override
  String get confirmedScheduleTitle => 'Confirmed Schedule';

  @override
  String get unconfirmedScheduleTitle => 'Unconfirmed Schedule';

  @override
  String get confirmedScheduleColumnsCourse => 'Course';

  @override
  String get confirmedScheduleColumnsSection => 'Section';

  @override
  String get confirmedScheduleColumnsCredits => 'Cr.';

  @override
  String get confirmedScheduleColumnsRoom => 'Room';

  @override
  String get confirmedScheduleColumnsProfessor => 'Professor';

  @override
  String get curriculumTitle => 'Curriculum Evaluation';

  @override
  String get curriculumSemestersFirst => 'First Semester';

  @override
  String get curriculumSemestersSecond => 'Second Semester';

  @override
  String get curriculumYearsFirst => '1st Year';

  @override
  String get curriculumYearsSecond => '2nd Year';

  @override
  String get curriculumYearsThird => '3rd Year';

  @override
  String get curriculumYearsFourth => '4th Year';

  @override
  String get curriculumYearsFifth => '5th Year';

  @override
  String get curriculumYearsSixth => '6th Year';

  @override
  String get curriculumPagesNotUsed => 'Courses not used in the curriculum';

  @override
  String get curriculumPagesNotTaken => 'Curriculum courses not yet taken';

  @override
  String get curriculumPagesSummary => 'Credits';

  @override
  String get curriculumPagesIndices => 'Indices';

  @override
  String get curriculumColumnsCourse => 'Course';

  @override
  String get curriculumColumnsCredits => 'Cr.';

  @override
  String get curriculumColumnsSection => 'Sec.';

  @override
  String get curriculumColumnsGrade => 'Grade';

  @override
  String get curriculumColumnsHonorPoints => 'H.P.';

  @override
  String get curriculumColumnsTerm => 'Term';

  @override
  String get curriculumColumnsGpa => 'GPA';

  @override
  String get curriculumStatusEnrolled => 'Enrolled';

  @override
  String get curriculumStatusPending => 'Pending';

  @override
  String get curriculumCreditsCurriculum => 'Curriculum';

  @override
  String get curriculumCreditsApproved => 'Approved';

  @override
  String get curriculumCreditsRemaining => 'Remaining';

  @override
  String get curriculumCreditsEnrolled => 'Enrolled';

  @override
  String get curriculumIndicesMajor => 'Major';

  @override
  String get curriculumIndicesGraduation => 'Graduation';

  @override
  String get curriculumIndicesGeneral => 'Overall';

  @override
  String get curriculumCategoryMajor => 'Major course';

  @override
  String get curriculumCategoryFreeElective => 'Free elective';

  @override
  String get curriculumCategoryNaturalSciences => 'Natural sciences';

  @override
  String get curriculumCategoryProfessionalElective => 'Professional elective';

  @override
  String get curriculumCategoryPhysicalEducation => 'Physical education';

  @override
  String get curriculumCategorySocialSciencesHumanities =>
      'Social sciences & humanities';

  @override
  String get curriculumCategoryRecommendedElective => 'Recommended elective';

  @override
  String get curriculumCategoryLanguageElective => 'Language elective';

  @override
  String get remoteTermOrdinalFirst => '1st';

  @override
  String get remoteTermOrdinalSecond => '2nd';

  @override
  String get remoteTermPeriodSemester => 'Semester';

  @override
  String get remoteTermPeriodSummer => 'Summer';

  @override
  String get syncQuotaExceeded =>
      'Sync limit reached: profile changes will only be saved on this device.';

  @override
  String syncConflictCopy(String name, String copy) {
    return '\"$name\" was edited on another device; your version was saved as \"$copy\".';
  }

  @override
  String get customSectionDialogTitle => 'Add section manually';

  @override
  String get customSectionDialogCredits => 'Credits';

  @override
  String get customSectionDialogOptional => '(optional)';

  @override
  String get customSectionDialogStart => 'Start time';

  @override
  String get customSectionDialogEnd => 'End time';

  @override
  String get customSectionDialogAddTime => 'Add another time';

  @override
  String get customSectionDialogRemoveTime => 'Remove time';

  @override
  String get customSectionDialogAdd => 'Add';

  @override
  String get customSectionDialogCancel => 'Cancel';

  @override
  String get customSectionDialogDuplicateError =>
      'This section is already in the profile.';

  @override
  String get customSectionDialogTimeError =>
      'End time must be after start time.';

  @override
  String get enrollAll => 'Enroll all';

  @override
  String get launcherTitle => 'What do you want to do?';

  @override
  String get launcherFlowsCurriculumLabel => 'Curriculum';

  @override
  String get launcherFlowsCurriculumDescription => 'Your curriculum evaluation';

  @override
  String get launcherFlowsRegistrationLabel => 'Registration';

  @override
  String get launcherFlowsRegistrationDescription =>
      'The courses you\'re registered in';

  @override
  String get launcherFlowsCourseSearchLabel => 'Course search';

  @override
  String get launcherFlowsCourseSearchDescription =>
      'Open sections of a course';

  @override
  String get launcherFlowsMatriculateLabel => 'Matriculate';

  @override
  String get launcherFlowsMatriculateDescription =>
      'Add, drop or change sections';

  @override
  String get launcherAdvanced => 'Advanced mode';

  @override
  String get launcherAdvancedDescription =>
      'Browse the system screen by screen';

  @override
  String get launcherHome => 'Home';

  @override
  String get termPromptTitle => 'Which term?';

  @override
  String get enrollDialogTitle => 'Enroll profile';

  @override
  String get enrollDialogTermsFirstSemester => '1st semester';

  @override
  String get enrollDialogTermsSecondSemester => '2nd semester';

  @override
  String get enrollDialogTermsFirstSummer => '1st summer or extended summer';

  @override
  String get enrollDialogTermsSecondSummer => '2nd summer or early admission';

  @override
  String get enrollDialogCredentials => 'Login details';

  @override
  String get enrollDialogCredentialsSaved =>
      'Kept in memory until you close the app.';

  @override
  String get enrollDialogCredentialsMissing =>
      'Enter your login details to enroll.';

  @override
  String get enrollDialogCredentialsRejected =>
      'The system rejected your login details. Enter them again.';

  @override
  String get enrollDialogChangeCredentials => 'Change';

  @override
  String get enrollDialogForgetCredentials => 'Forget';

  @override
  String get enrollDialogSaveCredentials => 'Save';

  @override
  String get enrollDialogStart => 'Enroll';

  @override
  String get enrollDialogStop => 'Stop';

  @override
  String get enrollDialogClose => 'Close';

  @override
  String enrollDialogAttempt(int attempt, int max) {
    return 'Attempt $attempt of $max';
  }

  @override
  String enrollDialogRetrying(String reason) {
    return 'Retrying: $reason';
  }

  @override
  String get enrollDialogDone => 'Finished.';

  @override
  String get enrollDialogCancelled => 'Stopped.';

  @override
  String enrollDialogFailed(String reason) {
    return 'Failed: $reason';
  }

  @override
  String enrollDialogTermUnavailable(String term) {
    return 'Registration is not open for $term right now. Try again later, or pick another term.';
  }

  @override
  String get enrollDialogErrorDetails => 'Show full error';

  @override
  String enrollDialogError(String course) {
    return 'Error: $course';
  }

  @override
  String get enrollDialogStatusPending => 'Pending';

  @override
  String get enrollDialogStatusRunning => 'In progress';

  @override
  String get enrollDialogStatusDone => 'Enrolled';

  @override
  String get enrollDialogStatusSkipped => 'Already enrolled';

  @override
  String get enrollDialogStatusSectionConflict => 'Already in other section';

  @override
  String get enrollDialogStatusFailed => 'Failed';

  @override
  String get enrollDialogAllowSectionChanges => 'Allow section changes';

  @override
  String enrollDialogProgress(int resolved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      resolved,
      locale: localeName,
      other: '$resolved of $total courses processed',
      one: '1 of $total course processed',
    );
    return '$_temp0';
  }

  @override
  String get newProfileDialogTitle => 'New class profile';

  @override
  String get newProfileDialogNamePlaceholder => 'Profile name';

  @override
  String get newProfileDialogCreate => 'Create';

  @override
  String get newProfileDialogCancel => 'Cancel';

  @override
  String get newProfileDialogDuplicateError =>
      'A profile with that name already exists.';

  @override
  String get classPreviewPicker => 'Select a class profile';

  @override
  String get exportProfile => 'Export profile';

  @override
  String get importProfile => 'Import profile';

  @override
  String profileExported(String name) {
    return 'Exported \"$name\".';
  }

  @override
  String profileExportFailed(String error) {
    return 'Couldn\'t export the profile: $error';
  }

  @override
  String profileImported(String name) {
    return 'Imported \"$name\".';
  }

  @override
  String profileImportFailed(String error) {
    return 'Couldn\'t import the profile: $error';
  }

  @override
  String get classPreviewViewTable => 'Table';

  @override
  String get classPreviewViewCalendar => 'Calendar';

  @override
  String get classPreviewEmpty =>
      'Select or create a profile to see its courses.';

  @override
  String get totalCredits => 'Total credits';

  @override
  String get classProfileColumnsCourse => 'Course';

  @override
  String get classProfileColumnsSection => 'Section';

  @override
  String get classProfileColumnsRoom => 'Room';

  @override
  String get classProfileColumnsSchedule => 'Schedule';

  @override
  String get classProfileColumnsCredits => 'Cr.';

  @override
  String get classProfileColumnsProfessor => 'Professor';

  @override
  String addToClassProfile(String profileName) {
    return 'Add to $profileName';
  }

  @override
  String get addToClassProfileDisabledHint => 'Select a class profile first';

  @override
  String get removeFromClassProfile => 'Remove from class profile';

  @override
  String get courseAddedToast => 'Course added to class profile.';

  @override
  String get courseRemovedToast => 'Course removed from class profile.';

  @override
  String get openInMapsGoogle => 'Open in Google Maps';

  @override
  String get openInMapsApple => 'Open in Apple Maps';

  @override
  String get openInMapsWaze => 'Open in Waze';

  @override
  String get roomCodePlaceholder => 'Room code (e.g. S200)';

  @override
  String get roomCodeListButton => 'View all rooms';

  @override
  String get roomCodeListTitle => 'Room codes';

  @override
  String get disclaimerNotice =>
      'RUMAD2 is not affiliated with, endorsed by, or sponsored by the University of Puerto Rico at Mayagüez (UPRM). \"RUMAD\", \"UPRM\", and the university\'s other names and marks are the property of UPRM.';

  @override
  String get termsOfServiceTitle => 'Terms of Service';

  @override
  String get termsOfServiceBody1 =>
      'RUMAD2 is an unofficial, independent client for the University of Puerto Rico at Mayagüez\'s (UPRM) student registration system. It is not affiliated with, endorsed by, or sponsored by UPRM or the University of Puerto Rico. \"UPRM\", \"RUMAD\" (as the official system\'s own name), and any other university name, logo, or mark referenced in this app are the property of their respective owners and are used here strictly to describe the system this app connects to.';

  @override
  String get termsOfServiceBody2 =>
      'This app works by connecting, over SSH, directly to UPRM\'s own official system using the credentials you provide. Those credentials are sent only to that official system and are not stored or transmitted anywhere else.';

  @override
  String get termsOfServiceBody3 =>
      'This app is provided \"as is\", without warranty of any kind, express or implied, including but not limited to warranties of uninterrupted operation, accuracy of the information displayed, or availability of the remote system, which is entirely outside our control.';

  @override
  String get termsOfServiceBody4 =>
      'You are responsible for verifying any critical information (registration, schedule, deadlines, balances, etc.) directly against UPRM\'s official systems before acting on it.';

  @override
  String get termsOfServiceBody5 =>
      'To the fullest extent permitted by law, this app\'s developers and maintainers are not liable for any damages, losses, or harm of any kind arising from the use of, or inability to use, this app, including registration errors.';

  @override
  String get termsOfServiceBody6 =>
      'Use of this app is also subject to UPRM\'s own applicable terms, policies, and regulations governing use of its systems.';

  @override
  String get termsOfServiceBody7 =>
      'These terms may be updated at any time; continued use of the app after a change constitutes acceptance of the revised terms.';

  @override
  String get sessionTitle => 'Session';

  @override
  String get notPortedYet => 'Not available yet';
}
