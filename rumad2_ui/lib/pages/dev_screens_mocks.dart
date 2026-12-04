import '../src/rust/api/mirror_types.dart';

/// Fabricated, not scraped — realistic shapes for visually checking each
/// screen component without a live SSH session. Mirrors Solid's
/// `src/data/devScreens.ts`.

const mockMenu = MenuScreen(
  menu: MenuKind.mainMenu,
  options: [
    MenuOption(key: '1', label: 'Seleccion de Secciones  (Matricula)'),
    MenuOption(key: '2', label: 'Ver otra informacion'),
    MenuOption(key: '3', label: 'Curriculo'),
    MenuOption(key: '0', label: 'SALIR DEL SISTEMA'),
  ],
);

const mockLogin = LoginScreen(
  fields: [
    LoginField(key: 'id_number', label: 'ID Number', hint: 'Ej. 802999999'),
    LoginField(key: 'access_code', label: 'Codigo de Acceso', hint: '1234'),
    LoginField(key: 'ssn_last4', label: 'SSN', hint: '1234'),
    LoginField(key: 'birth_date', label: 'Fecha Nac.', hint: 'MMDDAAAA'),
  ],
);

const mockMatricula = MatriculaScreen(
  courses: [
    ScheduleCourse(
      slot: '1',
      course: 'MATE3031',
      section: '030',
      credits: '4',
      status: 'Matriculado',
    ),
    ScheduleCourse(
      slot: '2',
      course: 'INGL3103',
      section: '045',
      credits: '3',
      status: 'Matriculado',
    ),
    ScheduleCourse(
      slot: '3',
      course: 'HIST3220',
      section: '032',
      credits: '3',
      status: 'Baja',
    ),
  ],
  mode: MatriculaMode.actions(
    options: [
      MenuOption(key: 'A', label: 'Alta'),
      MenuOption(key: 'B', label: 'Baja'),
      MenuOption(key: 'C', label: 'Cambio'),
      MenuOption(key: 'H', label: 'HorEst'),
      MenuOption(key: 'S', label: 'Salir'),
    ],
  ),
);

const mockCourseResults = CourseResultsScreen(
  term: '1er Sem 2026-2027',
  courseCode: 'HIST 3220',
  courseTitle: 'INT HIST:ENF SOCIAL',
  sections: [
    CourseSection(
      section: '032',
      room: 'CH316',
      schedule: 'MJ       8:00- 9:15',
      credits: 3,
      professor: 'J PEREZ RIVERA',
      capacity: 32,
      used: 32,
      available: 0,
      meetings: [
        Meeting(day: 2, startMinutes: 480, endMinutes: 555),
        Meeting(day: 4, startMinutes: 480, endMinutes: 555),
      ],
    ),
    CourseSection(
      section: '045',
      room: 'CH120',
      schedule: 'LWV     10:00-10:50',
      credits: 3,
      professor: 'M TORRES DIAZ',
      capacity: 30,
      used: 25,
      available: 5,
      meetings: [
        Meeting(day: 1, startMinutes: 600, endMinutes: 650),
        Meeting(day: 3, startMinutes: 600, endMinutes: 650),
        Meeting(day: 5, startMinutes: 600, endMinutes: 650),
      ],
    ),
    CourseSection(
      section: '060',
      room: 'S 121',
      schedule: 'LWV      2:30- 3:20pm',
      credits: 3,
      professor: 'R RIVERA COLON',
      capacity: 25,
      used: 20,
      available: 5,
      meetings: [
        Meeting(day: 1, startMinutes: 870, endMinutes: 920),
        Meeting(day: 3, startMinutes: 870, endMinutes: 920),
        Meeting(day: 5, startMinutes: 870, endMinutes: 920),
      ],
    ),
    // "Por acuerdo" — no fixed room/time.
    CourseSection(
      section: '005D',
      room: '',
      schedule: 'Por acuerdo',
      credits: 3,
      professor: 'A MORALES CRUZ',
      capacity: 45,
      used: 40,
      available: 5,
      meetings: [],
    ),
  ],
);

const mockConfirmedSchedule = ConfirmedScheduleScreen(
  confirmed: true,
  courses: [
    ConfirmedCourse(
      course: 'BIOL 3045',
      section: '1',
      credits: 0,
      room: 'S 104A',
      professor: '',
      meetings: [Meeting(day: 3, startMinutes: 750, endMinutes: 860)],
    ),
    ConfirmedCourse(
      course: 'EDFI 3645',
      section: '041',
      credits: 2,
      room: 'CM210',
      professor: 'FIGUEROA ROBLES, IRIS A.',
      meetings: [
        Meeting(day: 1, startMinutes: 600, endMinutes: 650),
        Meeting(day: 3, startMinutes: 600, endMinutes: 650),
      ],
    ),
    ConfirmedCourse(
      course: 'FILO 4045',
      section: '020',
      credits: 3,
      room: 'CH119',
      professor: 'THE LORAX',
      meetings: [
        Meeting(day: 1, startMinutes: 510, endMinutes: 560),
        Meeting(day: 3, startMinutes: 510, endMinutes: 560),
        Meeting(day: 5, startMinutes: 510, endMinutes: 560),
      ],
    ),
    ConfirmedCourse(
      course: 'INGE 3045',
      section: '086',
      credits: 3,
      room: 'S 305',
      professor: 'CAVE JOHNSON',
      meetings: [
        Meeting(day: 2, startMinutes: 840, endMinutes: 915),
        Meeting(day: 4, startMinutes: 840, endMinutes: 915),
      ],
    ),
  ],
);

const mockWeeklySchedule = WeeklyScheduleScreen(
  days: ['Lunes', 'Martes', 'Miercoles', 'Jueves', 'Viernes', 'Sabado'],
  rows: [
    ScheduleRow(
      period: '8:30- 9:20',
      days: [
        'MATE3031 - 030',
        '',
        'MATE3031 - 030',
        '',
        'MATE3031 - 030',
        '',
      ],
    ),
    ScheduleRow(
      period: '10:00-10:50',
      days: ['', 'INGL3103 - 045', '', 'INGL3103 - 045', '', ''],
    ),
  ],
  courses: [
    ScheduledCourse(
      label: 'MATE3031 - 030',
      meetings: [
        Meeting(day: 1, startMinutes: 510, endMinutes: 560),
        Meeting(day: 3, startMinutes: 510, endMinutes: 560),
        Meeting(day: 5, startMinutes: 510, endMinutes: 560),
      ],
    ),
    ScheduledCourse(
      label: 'INGL3103 - 045',
      meetings: [
        Meeting(day: 2, startMinutes: 600, endMinutes: 650),
        Meeting(day: 4, startMinutes: 600, endMinutes: 650),
      ],
    ),
  ],
);

const mockSearch = SearchScreen(search: SearchKind.horarioCurso);

final mockCurriculum = CurriculumScreen(
  page: CurriculumPage.year(
    year: 'PRIMER ANO',
    first: const [
      CurriculumCourse(
        category: '',
        course: 'MATE 3031',
        credits: 4,
        status: CourseStatus.graded(
          section: '030',
          grade: 'B',
          honorPoints: 12,
          term: '1er 24',
        ),
      ),
      CurriculumCourse(
        category: '',
        course: 'INGL 3101',
        credits: 3,
        status: CourseStatus.note(text: 'APROB.- NIV.AV.'),
      ),
      CurriculumCourse(
        category: '^',
        course: 'CIIC 3015',
        credits: 4,
        status: CourseStatus.enrolled(section: '080'),
      ),
    ],
    second: const [
      CurriculumCourse(
        category: '',
        course: 'MATE 3032',
        credits: 4,
        status: CourseStatus.pending(),
      ),
      CurriculumCourse(
        category: '+',
        course: 'LIBR ****',
        credits: 3,
        status: CourseStatus.pending(),
      ),
    ],
  ),
  options: const [
    MenuOption(key: 'P', label: 'Proxima'),
    MenuOption(key: 'A', label: 'Anterior'),
    MenuOption(key: 'U', label: 'Ultima'),
    MenuOption(key: 'F', label: 'Finalizar'),
  ],
);

const mockUnknown = UnknownScreen(
  raw: '*** Pantalla no reconocida ***\n\n1) Opcion 1\n2) Opcion 2',
  options: [
    MenuOption(key: '1', label: 'Opcion 1'),
    MenuOption(key: '2', label: 'Opcion 2'),
  ],
);
