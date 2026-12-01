//! The student's curriculum evaluation (`MENU DESPLIEGUE` -> "Curriculo"): a
//! paged "HOJA DE EVALUACION" with one page per year of the program, then
//! courses not used, courses not yet taken, and a credits/GPA summary. Every
//! page shares the same footer, paged with single keystrokes:
//! "Indique Pantalla: Proxima (P), Anterior (A), Ultima (U) o Finalizar (F)".

use async_trait::async_trait;
use regex::Regex;
use serde::Serialize;
use std::sync::OnceLock;

use super::interact::select_listed;
use super::{MenuOption, RumadScreen};
use crate::ssh::session::TuiSession;

pub(super) const DETECT_HINT: &str = "Indique Pantalla:";

#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct CurriculumScreen {
    pub page: CurriculumPage,
    /// Paging keys from the footer (Proxima/Anterior/Ultima/Finalizar).
    pub options: Vec<MenuOption>,
}

#[derive(Debug, Clone, PartialEq, Serialize)]
#[serde(tag = "page")]
pub enum CurriculumPage {
    /// One year of the program, e.g. "PRIMER ANO", split into its two semesters.
    Year {
        year: String,
        first: Vec<CurriculumCourse>,
        second: Vec<CurriculumCourse>,
    },
    /// "Cursos que NO se usaron en el Curriculo".
    NotUsed {
        courses: Vec<CurriculumCourse>,
    },
    /// "Cursos del curriculo que NO ha tomado".
    NotTaken {
        courses: Vec<PendingCourse>,
    },
    Summary(CurriculumSummary),
}

#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct CurriculumCourse {
    /// Legend markers before the code, e.g. "^" (especialidad), "@^", "+", or "".
    pub category: String,
    /// "QUIM 3814", or an elective placeholder like "LIBR ****".
    pub course: String,
    pub credits: u8,
    pub status: CourseStatus,
}

#[derive(Debug, Clone, PartialEq, Serialize)]
#[serde(tag = "kind")]
pub enum CourseStatus {
    /// "328   B   12  1er 24"
    #[serde(rename_all = "camelCase")]
    Graded {
        section: String,
        grade: String,
        honor_points: u16,
        term: String,
    },
    /// "080  MATRICULADO"
    Enrolled { section: String },
    /// "---  --   --  --- --": not taken yet.
    Pending,
    /// Anything else, as printed, e.g. "APROB.- NIV.AV.".
    Note { text: String },
}

#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct PendingCourse {
    pub category: String,
    pub course: String,
    pub credits: u8,
}

#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct CurriculumSummary {
    pub credits: SummaryCredits,
    pub indices: SummaryIndices,
}

/// "CREDITOS:  CURRICULO = .. APROBADOS = .. LE FALTAN = .. MATRICULADOS = ..".
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct SummaryCredits {
    pub curriculum: u16,
    pub approved: u16,
    pub remaining: u16,
    pub enrolled: u16,
}

/// The "Indice" table's "^ESPECIALIDAD", "GRADUACION" and "GENERAL" rows.
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct SummaryIndices {
    pub major: SummaryIndex,
    pub graduation: SummaryIndex,
    pub general: SummaryIndex,
}

#[derive(Debug, Clone, PartialEq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct SummaryIndex {
    pub credits: u16,
    pub honor_points: u16,
    pub gpa: f64,
}

#[async_trait]
impl RumadScreen for CurriculumScreen {
    /// "Finalizar (F)" ends the evaluation (confirmed live: F -> PROCESO CONCLUIDO).
    async fn exit(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.select(session, "F").await
    }
}

/// Paging, from the footer's "Proxima (P), Anterior (A), Ultima (U) o
/// Finalizar (F)". Each errors if the current page doesn't list its key.
/// Finalizar is `exit()`.
impl CurriculumScreen {
    pub async fn next_page(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        select_listed(self, session, &self.options, "P").await
    }

    pub async fn previous_page(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        select_listed(self, session, &self.options, "A").await
    }

    pub async fn last_page(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        select_listed(self, session, &self.options, "U").await
    }
}

fn regex(cell: &'static OnceLock<Regex>, pattern: &str) -> &'static Regex {
    cell.get_or_init(|| Regex::new(pattern).unwrap())
}

const COURSE: &str = r"([A-Z]{4} ?(?:\d{4}[A-Z]?|\*{4}))";

fn course_cell() -> &'static Regex {
    static P: OnceLock<Regex> = OnceLock::new();
    regex(
        &P,
        &format!(r"^\s*([+&@%!?/^]*)\s*{COURSE}\s+(\d{{1,2}})\s*(.*?)\s*$"),
    )
}

fn status(rest: &str) -> CourseStatus {
    static GRADED: OnceLock<Regex> = OnceLock::new();
    static ENROLLED: OnceLock<Regex> = OnceLock::new();
    let graded = regex(&GRADED, r"^(\S{3})\s+(\S{1,2})\s+(\d+)\s+(\w{3} \d{2})$");
    let enrolled = regex(&ENROLLED, r"^(\S{3})\s+MATRICULADO$");
    if let Some(c) = graded.captures(rest) {
        return CourseStatus::Graded {
            section: c[1].to_string(),
            grade: c[2].to_string(),
            honor_points: c[3].parse().unwrap_or(0),
            term: c[4].to_string(),
        };
    }
    if let Some(c) = enrolled.captures(rest) {
        return CourseStatus::Enrolled {
            section: c[1].to_string(),
        };
    }
    if rest.chars().all(|c| c == '-' || c.is_whitespace()) {
        return CourseStatus::Pending;
    }
    CourseStatus::Note {
        text: rest.to_string(),
    }
}

fn parse_course(cell: &str) -> Option<CurriculumCourse> {
    let c = course_cell().captures(cell)?;
    Some(CurriculumCourse {
        category: c[1].to_string(),
        course: c[2].to_string(),
        credits: c[3].parse().ok()?,
        status: status(&c[4]),
    })
}

/// Rows of the two-column "Curso Crs Sec Nota H.P. Sesion || ..." table.
fn two_column_courses(raw: &str) -> (Vec<CurriculumCourse>, Vec<CurriculumCourse>) {
    let mut first = Vec::new();
    let mut second = Vec::new();
    for line in raw.lines() {
        let Some((left, right)) = line.split_once("||") else {
            continue;
        };
        first.extend(parse_course(left));
        second.extend(parse_course(right));
    }
    (first, second)
}

fn year_label(raw: &str) -> Option<String> {
    static P: OnceLock<Regex> = OnceLock::new();
    let pattern = regex(
        &P,
        r"(?m)^\s*(PRIMER|SEGUNDO|TERCER|CUARTO|QUINTO|SEXTO)\s+ANO\s*$",
    );
    pattern.captures(raw).map(|c| format!("{} ANO", &c[1]))
}

fn not_taken(raw: &str) -> Vec<PendingCourse> {
    static P: OnceLock<Regex> = OnceLock::new();
    let cell = regex(
        &P,
        &format!(r"^\s*([+&@%!?/^]*)\s*{COURSE}\s+(\d{{1,2}})\s*$"),
    );
    raw.lines()
        .filter(|line| line.contains("||"))
        .flat_map(|line| line.split("||"))
        .filter_map(|text| {
            let c = cell.captures(text)?;
            Some(PendingCourse {
                category: c[1].to_string(),
                course: c[2].to_string(),
                credits: c[3].parse().ok()?,
            })
        })
        .collect()
}

/// `None` if any expected label is missing, so the page falls back to `Unknown` instead of showing zeros.
fn summary(raw: &str) -> Option<CurriculumSummary> {
    static COUNT: OnceLock<Regex> = OnceLock::new();
    static INDEX: OnceLock<Regex> = OnceLock::new();
    let count_pattern = regex(&COUNT, r"([A-Z][A-Z ]*?)\s*=\s*(\d+)");
    let index_pattern = regex(
        &INDEX,
        // An empty index prints its promedio as ".00", without a leading zero.
        r"(?m)^\s*\^?([A-Z]+)\s*:\s+(\d+)\s+(\d+)\s+(\d*\.\d+)\s*$",
    );

    let count = |label: &str| {
        count_pattern
            .captures_iter(raw)
            .find(|c| c[1].trim() == label)
            .and_then(|c| c[2].parse().ok())
    };
    let index = |label: &str| {
        let c = index_pattern.captures_iter(raw).find(|c| &c[1] == label)?;
        Some(SummaryIndex {
            credits: c[2].parse().ok()?,
            honor_points: c[3].parse().ok()?,
            gpa: c[4].parse().ok()?,
        })
    };

    Some(CurriculumSummary {
        credits: SummaryCredits {
            curriculum: count("CURRICULO")?,
            approved: count("APROBADOS")?,
            remaining: count("LE FALTAN")?,
            enrolled: count("MATRICULADOS")?,
        },
        indices: SummaryIndices {
            major: index("ESPECIALIDAD")?,
            graduation: index("GRADUACION")?,
            general: index("GENERAL")?,
        },
    })
}

/// "Proxima (P), Anterior (A), Ultima (U) o Finalizar (F)" -> key/label pairs.
fn footer_options(raw: &str) -> Vec<MenuOption> {
    static P: OnceLock<Regex> = OnceLock::new();
    let pattern = regex(&P, r"(\p{L}+) \(([A-Z])\)");
    let footer = raw.lines().find(|l| l.contains(DETECT_HINT)).unwrap_or("");
    pattern
        .captures_iter(footer)
        .map(|c| MenuOption {
            key: c[2].to_string(),
            label: c[1].to_string(),
        })
        .collect()
}

pub(super) fn scrape(raw: &str) -> Option<CurriculumScreen> {
    let page = if raw.contains("NO se usaron") {
        let (mut courses, right) = two_column_courses(raw);
        courses.extend(right);
        CurriculumPage::NotUsed { courses }
    } else if raw.contains("NO ha tomado") {
        CurriculumPage::NotTaken {
            courses: not_taken(raw),
        }
    } else if raw.contains("CREDITOS:") {
        CurriculumPage::Summary(summary(raw)?)
    } else {
        let year = year_label(raw)?;
        let (first, second) = two_column_courses(raw);
        CurriculumPage::Year {
            year,
            first,
            second,
        }
    };
    Some(CurriculumScreen {
        page,
        options: footer_options(raw),
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::screens::{classify, Dialog, TuiScreen};

    const COTEJO: &str = include_str!("../../../screens/menu_despliegue/006.txt");
    const FIRST_YEAR: &str = include_str!("../../../screens/menu_despliegue/007.txt");
    const THIRD_YEAR: &str = include_str!("../../../screens/menu_despliegue/011.txt");
    const FIFTH_YEAR: &str = include_str!("../../../screens/menu_despliegue/015.txt");
    const NOT_USED: &str = include_str!("../../../screens/menu_despliegue/016.txt");
    const NOT_TAKEN: &str = include_str!("../../../screens/menu_despliegue/017.txt");
    const SUMMARY: &str = include_str!("../../../screens/menu_despliegue/018.txt");
    const SUMMARY_EMPTY_MAJOR: &str =
        include_str!("../../../screens/menu_despliegue/resumen_sin_especialidad.txt");

    fn page(raw: &str) -> CurriculumPage {
        let classified = classify(raw);
        assert_eq!(
            classified.dialog, None,
            "no dialog expected over a curriculum page"
        );
        let TuiScreen::Curriculum(screen) = classified.screen else {
            panic!("expected Curriculum");
        };
        screen.page
    }

    #[test]
    fn cotejo_in_progress_is_processing_not_a_rejection() {
        assert_eq!(classify(COTEJO).dialog, Some(Dialog::Processing));
    }

    #[test]
    fn first_year_page_with_faculty_heading() {
        let CurriculumPage::Year {
            year,
            first,
            second,
        } = page(FIRST_YEAR)
        else {
            panic!("expected Year");
        };
        assert_eq!(year, "PRIMER ANO");
        assert_eq!(first.len(), 5);
        assert_eq!(second.len(), 6);
        assert_eq!(
            first[0],
            CurriculumCourse {
                category: String::new(),
                course: "QUIM 3814".into(),
                credits: 4,
                status: CourseStatus::Graded {
                    section: "328".into(),
                    grade: "B".into(),
                    honor_points: 12,
                    term: "1er 24".into(),
                },
            }
        );
        assert_eq!(
            first[3].status,
            CourseStatus::Note {
                text: "APROB.- NIV.AV.".into()
            }
        );
        assert_eq!(first[4].category, "^");
        assert_eq!(second[5].course, "CIIC 4656");
    }

    #[test]
    fn enrolled_and_pending_courses() {
        let CurriculumPage::Year {
            year,
            first,
            second,
        } = page(THIRD_YEAR)
        else {
            panic!("expected Year");
        };
        assert_eq!(year, "TERCER ANO");
        assert_eq!(
            first[0].status,
            CourseStatus::Enrolled {
                section: "080".into()
            }
        );
        assert_eq!(second[1].status, CourseStatus::Pending);
    }

    #[test]
    fn elective_placeholders_and_markers() {
        let CurriculumPage::Year { first, second, .. } = page(FIFTH_YEAR) else {
            panic!("expected Year");
        };
        assert_eq!(second[0].category, "@^");
        assert_eq!(second[0].course, "PROF ****");
        assert_eq!(first[2].category, "+");
        assert_eq!(first[2].course, "LIBR ****");
        assert_eq!(first[5].category, "%");
        assert_eq!(first.len(), 6);
        assert_eq!(second.len(), 5);
    }

    #[test]
    fn courses_not_used() {
        let CurriculumPage::NotUsed { courses } = page(NOT_USED) else {
            panic!("expected NotUsed");
        };
        assert_eq!(courses.len(), 1);
        assert_eq!(courses[0].credits, 5);
    }

    #[test]
    fn courses_not_taken() {
        let CurriculumPage::NotTaken { courses } = page(NOT_TAKEN) else {
            panic!("expected NotTaken");
        };
        assert_eq!(courses.len(), 13);
        assert_eq!(
            courses[10],
            PendingCourse {
                category: "&".into(),
                course: "SOHU****".into(),
                credits: 9
            }
        );
        assert_eq!(courses[12].category, "@");
    }

    #[test]
    fn summary_counts_and_indices() {
        let CurriculumPage::Summary(summary) = page(SUMMARY) else {
            panic!("expected Summary");
        };
        assert_eq!(
            summary.credits,
            SummaryCredits {
                curriculum: 153,
                approved: 99,
                remaining: 51,
                enrolled: 26
            }
        );
        assert_eq!(summary.indices.major.credits, 53);
        assert_eq!(summary.indices.major.honor_points, 73);
        assert!((summary.indices.graduation.gpa - 3.99).abs() < 1e-6);
        assert!((summary.indices.general.gpa - 2.74).abs() < 1e-6);
    }

    #[test]
    fn summary_index_printed_without_a_leading_zero() {
        let CurriculumPage::Summary(summary) = page(SUMMARY_EMPTY_MAJOR) else {
            panic!("expected Summary");
        };
        assert_eq!(
            summary.credits,
            SummaryCredits {
                curriculum: 152,
                approved: 56,
                remaining: 81,
                enrolled: 15,
            }
        );
        assert_eq!(
            summary.indices.major,
            SummaryIndex {
                credits: 0,
                honor_points: 0,
                gpa: 0.0,
            }
        );
        assert!((summary.indices.graduation.gpa - 3.42).abs() < 1e-6);
        assert!((summary.indices.general.gpa - 3.38).abs() < 1e-6);
    }

    #[test]
    fn every_recorded_page_is_a_curriculum_page() {
        let pages = [
            include_str!("../../../screens/menu_despliegue/008.txt"),
            include_str!("../../../screens/menu_despliegue/009.txt"),
            include_str!("../../../screens/menu_despliegue/010.txt"),
            include_str!("../../../screens/menu_despliegue/012.txt"),
            include_str!("../../../screens/menu_despliegue/013.txt"),
            include_str!("../../../screens/menu_despliegue/014.txt"),
            include_str!("../../../screens/menu_despliegue/019.txt"),
        ];
        for raw in pages {
            let CurriculumPage::Year { first, .. } = page(raw) else {
                panic!("expected Year");
            };
            assert!(!first.is_empty());
        }
    }

    #[test]
    fn footer_paging_options() {
        let TuiScreen::Curriculum(screen) = classify(SUMMARY).screen else {
            panic!("expected Curriculum");
        };
        let keys: Vec<_> = screen.options.iter().map(|o| o.key.as_str()).collect();
        assert_eq!(keys, ["P", "A", "U", "F"]);
        assert_eq!(screen.options[0].label, "Proxima");
    }
}
