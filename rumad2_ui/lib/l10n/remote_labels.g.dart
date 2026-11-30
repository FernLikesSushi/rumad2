// Originally ported from the old web frontend's catalogs; edit by hand.
//
// Lookups keyed by the remote TUI's own raw labels. Their keys are remote
// text (spaces, parentheses), so they can't be ARB keys. Callers fall back to
// the raw label for anything not listed; see [localizeRemoteLabel].

const Map<String, Map<String, String>> actionLabels = {
  'en': {
    'Alta': 'Add',
    'Baja': 'Drop',
    'Cambio': 'Change',
    'HorEst': 'Course Schedule',
    'EvaluoPago': 'Payment Estimate',
    'MatEvaluo': 'Enrollment Summary',
    'HorEstGrafico': 'Schedule Grid',
    'CodigoReservar': 'Reservation Code',
    'Salir': 'Exit',
  },
  'es': {
    'HorEst': 'Horario Estudiantil',
    'EvaluoPago': 'Evalúo de Pago',
    'MatEvaluo': 'Matrícula Evaluada',
    'HorEstGrafico': 'Horario Estudiantil Gráfico',
    'CodigoReservar': 'Código de Reservación',
  },
};

const Map<String, Map<String, String>> periodLabels = {
  'en': {
    '1erVer': '1st Summer',
    '1erSem': '1st Semester',
    '2doSem': '2nd Semester',
    '2doVer': '2nd Summer',
  },
  'es': {
    '1erVer': '1er Verano',
    '1erSem': '1er Semestre',
    '2doSem': '2do Semestre',
    '2doVer': '2do Verano',
  },
};

const Map<String, Map<String, String>> menuLabels = {
  'en': {
    'Proxima': 'Next',
    'Anterior': 'Previous',
    'Ultima': 'Last',
    '***>>>  LEE tu Correo Electronico en ->  outlook.com':
        '***>>>  CHECK your Email at ->  outlook.com',
    'Seleccion de Secciones  (Matricula)': 'Section Selection (Registration)',
    'Modificar Codigo de Acceso Permanente': 'Change Permanent Access Code',
    'Informacion Correo Electronico': 'Email Information',
    'Ver otra informacion': 'View Other Information',
    'Seleccion de Modalidad P/D/F': 'Select P/D/F Grading Mode',
    'SALIR DEL SISTEMA': 'EXIT SYSTEM',
    'Evaluacion certificacion de Ayuda Economica':
        'Financial Aid Certification Evaluation',
    'Curriculo': 'Curriculum',
    'Evaluo de facturacion de matricula': 'Tuition Billing Estimate',
    'Matricula': 'Registration',
    'Turno de seleccion de cursos/secciones o Examenes finales':
        'Course/Section Selection Time Slot or Final Exams',
    'Horario de cursos disponibles en Matricula':
        'Available Course Schedule in Registration',
    'Titulo de cursos disponibles en Horario': 'Course Title List in Schedule',
    'Horario de matricula grafico': 'Graphical Registration Schedule',
    'Evaluo de matricula e indicadores': 'Registration Estimate and Indicators',
    'Finalizar': 'Finish',
    '1er Sem': '1st Semester',
    '2do Sem': '2nd Semester',
    '1er Verano o Verano Extendido': '1st Summer or Extended Summer',
    '2do Verano o Admision Temprana': '2nd Summer or Early Admission',
    'salir': 'exit',
  },
  'es': {},
};
