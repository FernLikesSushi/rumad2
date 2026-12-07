// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get title => 'RUMAD';

  @override
  String get loading => 'Cargando';

  @override
  String get close => 'Cerrar';

  @override
  String get loginHint =>
      'Deja el usuario y la contraseña en blanco para usar la cuenta compartida \"estudiante\" (solo menú principal). Ingresa tus propias credenciales de RUMAD para acceder a pantallas específicas de tu cuenta.';

  @override
  String get usernamePlaceholder => 'Usuario SSH';

  @override
  String get passwordPlaceholder => 'Contraseña SSH';

  @override
  String get connect => 'Conectar';

  @override
  String get resumeSession => 'Reanudar sesión';

  @override
  String get connecting => 'Conectando...';

  @override
  String get connectTagline1 =>
      'El RUMAD de siempre, ahora sin los dolores de cabeza.';

  @override
  String get connectTagline2 => 'Coger clases no debería ser doloroso.';

  @override
  String get connectTagline3 =>
      'Hecho con cariño boricua, para que matricules tranquilo.';

  @override
  String get lokiModeBadge => 'Modo Loki';

  @override
  String get lokiModeToast => 'Modo Loki activado.';

  @override
  String get disconnectedTitle => 'Sesión finalizada';

  @override
  String get disconnectedHint =>
      'El sistema remoto terminó la sesión (PROCESO CONCLUIDO).';

  @override
  String get connectionLostTitle => 'Conexión perdida';

  @override
  String get connectionLostHint =>
      'La conexión con el sistema estudiantil se interrumpió. Conéctate de nuevo para continuar.';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get unknownHint => 'Pantalla sin reconocer todavía:';

  @override
  String get sendPlaceholder => 'Enviar texto...';

  @override
  String get login => 'Autenticar';

  @override
  String get send => 'Enviar';

  @override
  String get logout => 'Salir';

  @override
  String get errorTitle => 'Error';

  @override
  String get noticeTitle => 'Aviso';

  @override
  String get courseRefusalTitle => 'Curso no aceptado';

  @override
  String get requisitePrerequisite => 'Prerrequisitos';

  @override
  String get requisiteCorequisite => 'Correquisitos';

  @override
  String get requisiteOther => 'Otros requisitos';

  @override
  String get courseRefusalDirectorApproval =>
      'DIR: requiere autorización del director del departamento.';

  @override
  String get authTitle => 'Autenticación';

  @override
  String get developerMode => 'Modo desarrollador';

  @override
  String get settings => 'Configuración';

  @override
  String get devScreens => 'Pantallas de prueba';

  @override
  String get reportBug => 'Reportar un error';

  @override
  String get artCredit => 'Logo y arte por Paola Alessandra';

  @override
  String get artCreditSubtitle => '¡Envíale fotos de pájaros!';

  @override
  String get developerModeOff => 'Modo desarrollador desactivado.';

  @override
  String get navConnect => 'Inicio';

  @override
  String get navClassEditor => 'Perfiles de Clases';

  @override
  String get navMap => 'Mapa';

  @override
  String get mapNoLocation => 'No hay ubicación disponible';

  @override
  String get openMenu => 'Abrir menú';

  @override
  String get closeMenu => 'Cerrar menú';

  @override
  String get madeWith => 'Hecho con';

  @override
  String get footerBio =>
      'Por un ingeniero de software que ama el sushi, el bizcocho y los gatitos explosivos.';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get screenExit => 'Salir de esta pantalla';

  @override
  String get weeklyScheduleTitle => 'Horario de Matrícula';

  @override
  String get universalHour => 'Hora Universal';

  @override
  String get weekdaysShortMon => 'Lun';

  @override
  String get weekdaysShortTue => 'Mar';

  @override
  String get weekdaysShortWed => 'Mié';

  @override
  String get weekdaysShortThu => 'Jue';

  @override
  String get weekdaysShortFri => 'Vie';

  @override
  String get weekdaysShortSat => 'Sáb';

  @override
  String get loginFieldsIdNumberLabel => 'Número de Identificación';

  @override
  String get loginFieldsIdNumberHint => 'Ej. 802-99-9999';

  @override
  String get loginFieldsAccessCodeLabel => 'Código de Acceso Permanente';

  @override
  String get loginFieldsAccessCodeHint => 'Ej. 1234';

  @override
  String get loginFieldsSsnLast4Label => 'Seguro Social (últimos 4)';

  @override
  String get loginFieldsSsnLast4Hint => 'Ej. 1234';

  @override
  String get loginFieldsBirthDateLabel => 'Fecha de Nacimiento';

  @override
  String get loginFieldsBirthDateHint => 'Ej. MMDDAAAA';

  @override
  String get loginPrivacyNotice =>
      'Estos datos no se almacenan ni se transmiten a ningún otro lugar salvo el backend oficial del TUI, y solo se usan para autenticar y obtener tu horario.';

  @override
  String get menuTitlesMainMenu => 'MENU PRINCIPAL';

  @override
  String get menuTitlesMenuDespliegue => 'MENU DESPLIEGUE';

  @override
  String get menuTitlesSelectPeriod => 'Indique Semestre';

  @override
  String get horarioMatriculaTitle => 'HORARIO DE MATRICULA';

  @override
  String get searchHintsHorarioCurso =>
      'Curso (Ej. QUIM3001L) - puede indicar solo la materia (QUIM) para ver todos sus cursos';

  @override
  String get searchHintsHorarioSeccion =>
      'Sección (Ej. 001#) - déjelo en blanco para ver todas las secciones';

  @override
  String get processingTitle => 'Programa en Proceso';

  @override
  String get matriculaTitle => 'M A T R I C U L A';

  @override
  String get ajustesTicketLink => 'Enlace al ticket de Ajustes';

  @override
  String get sectionClosed => 'Cerrada';

  @override
  String get matriculaNoSections => 'No hay secciones disponibles';

  @override
  String matriculaSectionPrompt(String course) {
    return 'Sección para $course';
  }

  @override
  String get matriculaColumnsCourse => 'Curso';

  @override
  String get matriculaColumnsSection => 'Sección';

  @override
  String get matriculaColumnsCredits => 'Cr.';

  @override
  String get matriculaColumnsStatus => 'Grado';

  @override
  String get courseResultsColumnsSection => 'Sec.';

  @override
  String get courseResultsColumnsRoom => 'Salón';

  @override
  String get courseResultsColumnsSchedule => 'Períodos';

  @override
  String get courseResultsColumnsCredits => 'Crd.';

  @override
  String get courseResultsColumnsProfessor => 'Profesor';

  @override
  String get courseResultsColumnsCapacity => 'Cap.';

  @override
  String get courseResultsColumnsUsed => 'Uti.';

  @override
  String get courseResultsColumnsAvailable => 'Disp.';

  @override
  String get confirmedScheduleTitle => 'Horario Confirmado';

  @override
  String get unconfirmedScheduleTitle => 'Horario sin Confirmar';

  @override
  String get confirmedScheduleColumnsCourse => 'Curso';

  @override
  String get confirmedScheduleColumnsSection => 'Sección';

  @override
  String get confirmedScheduleColumnsCredits => 'Cr.';

  @override
  String get confirmedScheduleColumnsRoom => 'Salón';

  @override
  String get confirmedScheduleColumnsProfessor => 'Profesor';

  @override
  String get curriculumTitle => 'Evaluación de Currículo';

  @override
  String get curriculumSemestersFirst => 'Primer Semestre';

  @override
  String get curriculumSemestersSecond => 'Segundo Semestre';

  @override
  String get curriculumYearsFirst => '1er Año';

  @override
  String get curriculumYearsSecond => '2do Año';

  @override
  String get curriculumYearsThird => '3er Año';

  @override
  String get curriculumYearsFourth => '4to Año';

  @override
  String get curriculumYearsFifth => '5to Año';

  @override
  String get curriculumYearsSixth => '6to Año';

  @override
  String get curriculumPagesNotUsed =>
      'Cursos que no se usaron en el currículo';

  @override
  String get curriculumPagesNotTaken => 'Cursos del currículo que no ha tomado';

  @override
  String get curriculumPagesSummary => 'Créditos';

  @override
  String get curriculumPagesIndices => 'Índices';

  @override
  String get curriculumColumnsCourse => 'Curso';

  @override
  String get curriculumColumnsCredits => 'Cr.';

  @override
  String get curriculumColumnsSection => 'Sec.';

  @override
  String get curriculumColumnsGrade => 'Nota';

  @override
  String get curriculumColumnsHonorPoints => 'H.P.';

  @override
  String get curriculumColumnsTerm => 'Sesión';

  @override
  String get curriculumColumnsGpa => 'Promedio';

  @override
  String get curriculumStatusEnrolled => 'Matriculado';

  @override
  String get curriculumStatusPending => 'Pendiente';

  @override
  String get curriculumCreditsCurriculum => 'Currículo';

  @override
  String get curriculumCreditsApproved => 'Aprobados';

  @override
  String get curriculumCreditsRemaining => 'Le faltan';

  @override
  String get curriculumCreditsEnrolled => 'Matriculados';

  @override
  String get curriculumIndicesMajor => 'Especialidad';

  @override
  String get curriculumIndicesGraduation => 'Graduación';

  @override
  String get curriculumIndicesGeneral => 'General';

  @override
  String get curriculumCategoryMajor => 'Curso de Especialidad';

  @override
  String get curriculumCategoryFreeElective => 'Electiva Libre';

  @override
  String get curriculumCategoryNaturalSciences => 'Ciencias Naturales';

  @override
  String get curriculumCategoryProfessionalElective => 'Electiva Profesional';

  @override
  String get curriculumCategoryPhysicalEducation => 'Educación Física';

  @override
  String get curriculumCategorySocialSciencesHumanities => 'Socio-Humanísticas';

  @override
  String get curriculumCategoryRecommendedElective => 'Electiva Recomendada';

  @override
  String get curriculumCategoryLanguageElective => 'Electiva Idiomas';

  @override
  String get remoteTermOrdinalFirst => '1er';

  @override
  String get remoteTermOrdinalSecond => '2do';

  @override
  String get remoteTermPeriodSemester => 'Semestre';

  @override
  String get remoteTermPeriodSummer => 'Verano';

  @override
  String get syncQuotaExceeded =>
      'Se alcanzó el límite de sincronización: los cambios a los perfiles solo se guardarán en este dispositivo.';

  @override
  String syncConflictCopy(String name, String copy) {
    return '«$name» se editó en otro dispositivo; tu versión se guardó como «$copy».';
  }

  @override
  String get customSectionDialogTitle => 'Añadir sección manualmente';

  @override
  String get customSectionDialogCredits => 'Créditos';

  @override
  String get customSectionDialogOptional => '(opcional)';

  @override
  String get customSectionDialogStart => 'Hora de inicio';

  @override
  String get customSectionDialogEnd => 'Hora de fin';

  @override
  String get customSectionDialogAddTime => 'Añadir otro horario';

  @override
  String get customSectionDialogRemoveTime => 'Quitar horario';

  @override
  String get customSectionDialogAdd => 'Añadir';

  @override
  String get customSectionDialogCancel => 'Cancelar';

  @override
  String get customSectionDialogDuplicateError =>
      'Esta sección ya está en el perfil.';

  @override
  String get customSectionDialogTimeError =>
      'La hora de fin debe ser después de la hora de inicio.';

  @override
  String get enrollAll => 'Matricular todo';

  @override
  String get launcherTitle => '¿Qué quieres hacer?';

  @override
  String get launcherFlowsCurriculumLabel => 'Currículo';

  @override
  String get launcherFlowsCurriculumDescription => 'Tu evaluación de currículo';

  @override
  String get launcherFlowsRegistrationLabel => 'Matrícula';

  @override
  String get launcherFlowsRegistrationDescription =>
      'Los cursos en que estás matriculado';

  @override
  String get launcherFlowsCourseSearchLabel => 'Buscar cursos';

  @override
  String get launcherFlowsCourseSearchDescription =>
      'Secciones disponibles de un curso';

  @override
  String get launcherFlowsMatriculateLabel => 'Matricularme';

  @override
  String get launcherFlowsMatriculateDescription =>
      'Añadir, dar de baja o cambiar secciones';

  @override
  String get launcherAdvanced => 'Modo avanzado';

  @override
  String get launcherAdvancedDescription =>
      'Navega el sistema pantalla por pantalla';

  @override
  String get launcherHome => 'Inicio';

  @override
  String get termPromptTitle => '¿Para qué semestre?';

  @override
  String get enrollDialogTitle => 'Matricular perfil';

  @override
  String get enrollDialogTermsFirstSemester => '1er Semestre';

  @override
  String get enrollDialogTermsSecondSemester => '2do Semestre';

  @override
  String get enrollDialogTermsFirstSummer => '1er Verano o Verano Extendido';

  @override
  String get enrollDialogTermsSecondSummer => '2do Verano o Admisión Temprana';

  @override
  String get enrollDialogCredentials => 'Datos de acceso';

  @override
  String get enrollDialogCredentialsSaved =>
      'Guardados en memoria hasta que cierres la aplicación.';

  @override
  String get enrollDialogCredentialsMissing =>
      'Entra tus datos de acceso para matricular.';

  @override
  String get enrollDialogCredentialsRejected =>
      'El sistema rechazó tus datos de acceso. Entra los de nuevo.';

  @override
  String get enrollDialogChangeCredentials => 'Cambiar';

  @override
  String get enrollDialogForgetCredentials => 'Olvidar';

  @override
  String get enrollDialogSaveCredentials => 'Guardar';

  @override
  String get enrollDialogStart => 'Matricular';

  @override
  String get enrollDialogStop => 'Detener';

  @override
  String get enrollDialogClose => 'Cerrar';

  @override
  String enrollDialogAttempt(int attempt, int max) {
    return 'Intento $attempt de $max';
  }

  @override
  String enrollDialogRetrying(String reason) {
    return 'Reintentando: $reason';
  }

  @override
  String get enrollDialogDone => 'Terminado.';

  @override
  String get enrollDialogCancelled => 'Detenido.';

  @override
  String enrollDialogFailed(String reason) {
    return 'Falló: $reason';
  }

  @override
  String enrollDialogTermUnavailable(String term) {
    return 'La matrícula no está abierta para $term en este momento. Intenta de nuevo más tarde, o escoge otro término.';
  }

  @override
  String get enrollDialogErrorDetails => 'Ver el error completo';

  @override
  String enrollDialogError(String course) {
    return 'Error: $course';
  }

  @override
  String get enrollDialogStatusPending => 'Pendiente';

  @override
  String get enrollDialogStatusRunning => 'En proceso';

  @override
  String get enrollDialogStatusDone => 'Matriculado';

  @override
  String get enrollDialogStatusSkipped => 'Ya estaba';

  @override
  String get enrollDialogStatusSectionConflict => 'Ya está en otra sección';

  @override
  String get enrollDialogStatusFailed => 'Falló';

  @override
  String get enrollDialogAllowSectionChanges => 'Permitir cambio de sección';

  @override
  String enrollDialogProgress(int resolved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      resolved,
      locale: localeName,
      other: '$resolved de $total cursos procesados',
      one: '$resolved de $total curso procesado',
    );
    return '$_temp0';
  }

  @override
  String get newProfileDialogTitle => 'Nuevo perfil de clases';

  @override
  String get newProfileDialogNamePlaceholder => 'Nombre del perfil';

  @override
  String get newProfileDialogCreate => 'Crear';

  @override
  String get newProfileDialogCancel => 'Cancelar';

  @override
  String get newProfileDialogDuplicateError =>
      'Ya existe un perfil con ese nombre.';

  @override
  String get classPreviewPicker => 'Selecciona una clase';

  @override
  String get exportProfile => 'Exportar perfil';

  @override
  String get importProfile => 'Importar perfil';

  @override
  String profileExported(String name) {
    return 'Perfil «$name» exportado.';
  }

  @override
  String profileExportFailed(String error) {
    return 'No se pudo exportar el perfil: $error';
  }

  @override
  String profileImported(String name) {
    return 'Perfil «$name» importado.';
  }

  @override
  String profileImportFailed(String error) {
    return 'No se pudo importar el perfil: $error';
  }

  @override
  String get classPreviewViewTable => 'Tabla';

  @override
  String get classPreviewViewCalendar => 'Calendario';

  @override
  String get classPreviewEmpty =>
      'Selecciona o crea un perfil para ver sus cursos.';

  @override
  String get totalCredits => 'Créditos totales';

  @override
  String get classProfileColumnsCourse => 'Curso';

  @override
  String get classProfileColumnsSection => 'Sección';

  @override
  String get classProfileColumnsRoom => 'Salón';

  @override
  String get classProfileColumnsSchedule => 'Períodos';

  @override
  String get classProfileColumnsCredits => 'Cr.';

  @override
  String get classProfileColumnsProfessor => 'Profesor';

  @override
  String addToClassProfile(String profileName) {
    return 'Añadir al perfil de clases ($profileName)';
  }

  @override
  String get addToClassProfileDisabledHint =>
      'Selecciona un perfil de clases primero';

  @override
  String get removeFromClassProfile => 'Quitar del perfil de clases';

  @override
  String get courseAddedToast => 'Curso añadido al perfil de clases.';

  @override
  String get courseRemovedToast => 'Curso removido del perfil de clases.';

  @override
  String get openInMapsGoogle => 'Abrir en Google Maps';

  @override
  String get openInMapsApple => 'Abrir en Apple Maps';

  @override
  String get openInMapsWaze => 'Abrir en Waze';

  @override
  String get roomCodePlaceholder => 'Codigo de salon (ej. S200)';

  @override
  String get roomCodeListButton => 'Ver todos los edificios';

  @override
  String get roomCodeListTitle => 'Codigos de edificios';

  @override
  String get disclaimerNotice =>
      'RUMAD2 no está afiliado a, respaldado por, ni patrocinado por la Universidad de Puerto Rico en Mayagüez (UPRM). \"RUMAD\", \"UPRM\" y demás nombres y marcas de la universidad son propiedad de la UPRM.';

  @override
  String get termsOfServiceTitle => 'Términos de Servicio';

  @override
  String get termsOfServiceBody1 =>
      'RUMAD2 es un cliente no oficial e independiente para el sistema de matrícula de la Universidad de Puerto Rico en Mayagüez (UPRM). No está afiliado a, respaldado por, ni patrocinado por la UPRM ni por la Universidad de Puerto Rico. \"UPRM\", \"RUMAD\" (como sistema oficial) y cualquier otro nombre, logo o marca de la universidad mencionados en esta aplicación son propiedad de sus respectivos dueños y se usan aquí únicamente con fines descriptivos.';

  @override
  String get termsOfServiceBody2 =>
      'Esta aplicación funciona conectándose, mediante SSH, directamente al sistema oficial de la UPRM con las credenciales que tú provees. Esas credenciales se envían únicamente a ese sistema oficial y no se almacenan ni se transmiten a ningún otro servidor.';

  @override
  String get termsOfServiceBody3 =>
      'La aplicación se ofrece \"tal cual\", sin garantía de ningún tipo, ya sea expresa o implícita, incluyendo -- pero sin limitarse a -- garantías de funcionamiento ininterrumpido, exactitud de la información mostrada o disponibilidad del sistema remoto, el cual está completamente fuera de nuestro control.';

  @override
  String get termsOfServiceBody4 =>
      'Eres responsable de verificar cualquier información crítica (matrícula, horario, fechas límite, balances, etc.) directamente en los sistemas oficiales de la UPRM antes de tomar decisiones basadas en ella.';

  @override
  String get termsOfServiceBody5 =>
      'En la máxima medida permitida por la ley, quienes desarrollan y mantienen esta aplicación no serán responsables por daños, pérdidas o perjuicios de ningún tipo que resulten del uso o la imposibilidad de uso de esta aplicación, incluyendo errores de matrícula.';

  @override
  String get termsOfServiceBody6 =>
      'El uso de esta aplicación está también sujeto a los términos, políticas y reglamentos de la propia UPRM que apliquen al uso de sus sistemas.';

  @override
  String get termsOfServiceBody7 =>
      'Estos términos pueden actualizarse en cualquier momento; el uso continuo de la aplicación después de un cambio constituye la aceptación de los términos revisados.';

  @override
  String get sessionTitle => 'Sesión';

  @override
  String get notPortedYet => 'Todavía no está disponible';
}
