//! `librumad2`'s screen model, mirrored so codegen emits matching Dart
//! classes (Rust enums become sealed classes).
//!
//! Why mirror: codegen only reads source under `crate::api`, so it can't see
//! types defined in `librumad2`. Each `#[frb(mirror(Name))] _Name` restates
//! one real type's fields for codegen; `_Name` itself is never used, and the
//! generated code reads and builds the real `Name`, so no conversions are
//! needed. Scanning all of `librumad2` instead would also expose `TuiSession`,
//! `Puppet` and the screens' session methods to Dart.
//!
//! Each `_Name` must list the real type's fields exactly. If they drift, the
//! generated code won't compile, so update the mirror and rerun
//! `flutter_rust_bridge_codegen generate`.

// Re-exported so the generated code can name the real types at `crate::api`.
pub use librumad2::flows::{Credentials, Flow};
pub use librumad2::screens::{
    ClassifiedScreen, ConfirmedCourse, ConfirmedScheduleScreen, CourseResultsScreen, CourseSection,
    CourseStatus, CurriculumCourse, CurriculumPage, CurriculumScreen, CurriculumSummary, Dialog,
    LoginField, LoginScreen, MatriculaMode, MatriculaScreen, Meeting, MenuKind, MenuOption,
    MenuScreen, PanelSection, PendingCourse, Requisite, RequisiteKind, ScheduleCourse, ScheduleRow,
    ScheduledCourse, SearchKind, SearchScreen, SummaryCredits, SummaryIndex, SummaryIndices, Term,
    TuiScreen, UnknownScreen, WeeklyScheduleScreen,
};
pub use librumad2::transactions::{
    OperationProgress, OperationStatus, Transaction, TransactionKind,
};

use flutter_rust_bridge::frb;

#[frb(mirror(ClassifiedScreen))]
pub struct _ClassifiedScreen {
    pub screen: TuiScreen,
    pub dialog: Option<Dialog>,
    pub can_exit: bool,
    pub can_continue: bool,
}

#[frb(mirror(TuiScreen))]
pub enum _TuiScreen {
    Menu(MenuScreen),
    Login(LoginScreen),
    Matricula(MatriculaScreen),
    CourseResults(CourseResultsScreen),
    ConfirmedSchedule(ConfirmedScheduleScreen),
    WeeklySchedule(WeeklyScheduleScreen),
    Search(SearchScreen),
    Curriculum(CurriculumScreen),
    Disconnected,
    Unknown(UnknownScreen),
}

#[frb(mirror(Dialog))]
pub enum _Dialog {
    Notice {
        message: String,
        raw: String,
        input_required: bool,
    },
    Processing,
    CourseRefusal {
        reasons: Vec<String>,
        requisites: Vec<Requisite>,
        director_approval: bool,
    },
}

#[frb(mirror(RequisiteKind))]
pub enum _RequisiteKind {
    Prerequisite,
    Corequisite,
    Other,
}

#[frb(mirror(Requisite))]
pub struct _Requisite {
    pub kind: RequisiteKind,
    pub text: String,
}

#[frb(mirror(MenuOption))]
pub struct _MenuOption {
    pub key: String,
    pub label: String,
}

#[frb(mirror(UnknownScreen))]
pub struct _UnknownScreen {
    pub raw: String,
    pub options: Vec<MenuOption>,
}

#[frb(mirror(MenuKind))]
pub enum _MenuKind {
    MainMenu,
    MenuDespliegue,
    SelectPeriod,
    HorarioSemester,
}

#[frb(mirror(MenuScreen))]
pub struct _MenuScreen {
    pub menu: MenuKind,
    pub options: Vec<MenuOption>,
}

#[frb(mirror(LoginField))]
pub struct _LoginField {
    pub key: String,
    pub label: String,
    pub hint: String,
}

#[frb(mirror(LoginScreen))]
pub struct _LoginScreen {
    pub fields: Vec<LoginField>,
}

#[frb(mirror(ScheduleCourse))]
pub struct _ScheduleCourse {
    pub slot: String,
    pub course: String,
    pub section: String,
    pub credits: String,
    pub status: String,
}

#[frb(mirror(PanelSection))]
pub struct _PanelSection {
    pub section: String,
    pub open: bool,
}

#[frb(mirror(MatriculaMode))]
pub enum _MatriculaMode {
    Actions {
        options: Vec<MenuOption>,
    },
    Bajas,
    Altas,
    Cambio,
    Section {
        course: String,
        sections: Vec<PanelSection>,
    },
}

#[frb(mirror(MatriculaScreen))]
pub struct _MatriculaScreen {
    pub courses: Vec<ScheduleCourse>,
    pub mode: MatriculaMode,
}

#[frb(mirror(Meeting))]
pub struct _Meeting {
    pub day: u8,
    pub start_minutes: u32,
    pub end_minutes: u32,
}

#[frb(mirror(CourseSection))]
pub struct _CourseSection {
    pub section: String,
    pub room: String,
    pub schedule: String,
    pub credits: u8,
    pub professor: String,
    pub capacity: u8,
    pub used: u8,
    pub available: i16,
    pub meetings: Vec<Meeting>,
}

#[frb(mirror(CourseResultsScreen))]
pub struct _CourseResultsScreen {
    pub term: String,
    pub course_code: String,
    pub course_title: String,
    pub sections: Vec<CourseSection>,
}

#[frb(mirror(ConfirmedCourse))]
pub struct _ConfirmedCourse {
    pub course: String,
    pub section: String,
    pub credits: u8,
    pub room: String,
    pub professor: String,
    pub meetings: Vec<Meeting>,
}

#[frb(mirror(ConfirmedScheduleScreen))]
pub struct _ConfirmedScheduleScreen {
    pub courses: Vec<ConfirmedCourse>,
    pub confirmed: bool,
}

#[frb(mirror(ScheduleRow))]
pub struct _ScheduleRow {
    pub period: String,
    pub days: Vec<String>,
}

#[frb(mirror(WeeklyScheduleScreen))]
pub struct _WeeklyScheduleScreen {
    pub days: Vec<String>,
    pub rows: Vec<ScheduleRow>,
    pub courses: Vec<ScheduledCourse>,
}

#[frb(mirror(ScheduledCourse))]
pub struct _ScheduledCourse {
    pub label: String,
    pub meetings: Vec<Meeting>,
}

#[frb(mirror(SearchKind))]
pub enum _SearchKind {
    HorarioCurso,
    HorarioSeccion,
}

#[frb(mirror(SearchScreen))]
pub struct _SearchScreen {
    pub search: SearchKind,
}

#[frb(mirror(CurriculumScreen))]
pub struct _CurriculumScreen {
    pub page: CurriculumPage,
    pub options: Vec<MenuOption>,
}

#[frb(mirror(CurriculumPage))]
pub enum _CurriculumPage {
    Year {
        year: String,
        first: Vec<CurriculumCourse>,
        second: Vec<CurriculumCourse>,
    },
    NotUsed {
        courses: Vec<CurriculumCourse>,
    },
    NotTaken {
        courses: Vec<PendingCourse>,
    },
    Summary(CurriculumSummary),
}

#[frb(mirror(CurriculumCourse))]
pub struct _CurriculumCourse {
    pub category: String,
    pub course: String,
    pub credits: u8,
    pub status: CourseStatus,
}

#[frb(mirror(CourseStatus))]
pub enum _CourseStatus {
    Graded {
        section: String,
        grade: String,
        honor_points: u16,
        term: String,
    },
    Enrolled {
        section: String,
    },
    Pending,
    Note {
        text: String,
    },
}

#[frb(mirror(PendingCourse))]
pub struct _PendingCourse {
    pub category: String,
    pub course: String,
    pub credits: u8,
}

#[frb(mirror(CurriculumSummary))]
pub struct _CurriculumSummary {
    pub credits: SummaryCredits,
    pub indices: SummaryIndices,
}

#[frb(mirror(SummaryCredits))]
pub struct _SummaryCredits {
    pub curriculum: u16,
    pub approved: u16,
    pub remaining: u16,
    pub enrolled: u16,
}

#[frb(mirror(SummaryIndices))]
pub struct _SummaryIndices {
    pub major: SummaryIndex,
    pub graduation: SummaryIndex,
    pub general: SummaryIndex,
}

#[frb(mirror(SummaryIndex))]
pub struct _SummaryIndex {
    pub credits: u16,
    pub honor_points: u16,
    pub gpa: f64,
}

#[frb(mirror(Term))]
pub enum _Term {
    FirstSemester,
    SecondSemester,
    FirstSummer,
    SecondSummer,
}

#[frb(mirror(Flow))]
pub enum _Flow {
    Curriculum,
    RegistrationInfo,
    CourseSearch,
    Matriculate,
}

#[frb(mirror(Credentials))]
pub struct _Credentials {
    pub id_number: String,
    pub access_code: String,
    pub ssn_last4: String,
    pub birth_date: String,
}

#[frb(mirror(TransactionKind))]
pub enum _TransactionKind {
    Add,
    Drop,
    Change,
}

#[frb(mirror(Transaction))]
pub struct _Transaction {
    pub kind: TransactionKind,
    pub course_code: String,
    pub section: String,
}

#[frb(mirror(OperationStatus))]
pub enum _OperationStatus {
    Pending,
    Running,
    Done,
    Skipped,
    Failed,
    SectionConflict,
}

#[frb(mirror(OperationProgress))]
pub struct _OperationProgress {
    pub operation: Transaction,
    pub status: OperationStatus,
    pub message: Option<String>,
}
