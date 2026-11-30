//! The student's course schedule (`M A T R I C U L A`) plus whichever
//! sub-mode is currently active.

use async_trait::async_trait;
use regex::Regex;
use serde::Serialize;
use std::sync::OnceLock;

use super::interact::select_listed;
use super::{MenuOption, RumadScreen};
use crate::ssh::session::TuiSession;

/// One row of the student's schedule on the `Matricula` screen, e.g.
/// "1.  INSO 4101      080     3    S". Empty slots (just "N." with
/// nothing after -- the real form has 12) aren't included.
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct ScheduleCourse {
    pub slot: String,
    pub course: String,
    pub section: String,
    pub credits: String,
    pub status: String,
}

/// Which sub-mode `Matricula` is currently showing. The header and
/// course list stay identical across these -- only the bottom prompt (and
/// what input it expects) changes.
#[derive(Debug, Clone, PartialEq, Serialize)]
#[serde(tag = "kind")]
pub enum MatriculaMode {
    /// When the student first enters `Matricula`, we have actions to invoke.
    /// "Indique: A=Alta B=Baja C=Cambio ..." -- pick a top-level action.
    Actions { options: Vec<MenuOption> },
    /// "Abreviatura y numero de curso  o  FIN" (tagged `[Bajas]`) -- a drop
    /// is in progress; expects a free-text course code, or "FIN" to stop.
    Bajas,
    /// Same prompt shape as `Bajas` (tagged `[Altas]` instead) -- an add is
    /// in progress.
    Altas,
    /// Same prompt shape again (tagged `[Cambio]`) -- a section change is
    /// in progress.
    Cambio,
    /// An add's/remove/change second step, after the course code: "Seccion seleccionada,
    /// (PF3=(8)Secciones Disponibles  CAN=Regresar)", with a side panel
    /// listing the course's sections (`alta_seccion.txt`). Picking one
    /// is a `select` of the section number. On success the remote shows a
    /// "transaccion procesada" notice; on failure it returns here or leaves
    /// the add.
    Section {
        course: String,
        sections: Vec<PanelSection>,
    },
}

/// One section listed in the `Section` prompt's side panel.
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct PanelSection {
    pub section: String,
    /// Whether it can be picked. Always `true` for now: how the panel marks a
    /// full or closed section hasn't been seen yet, so `scrape_section_prompt`
    /// is the one place to teach once it is.
    pub open: bool,
}

/// The student's course schedule, e.g. rows like "1.  INSO 4101      080
/// 3    S" under a header reading "M A T R I C U L A", plus whichever
/// `MatriculaMode` sub-prompt is currently active underneath it.
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct MatriculaScreen {
    pub courses: Vec<ScheduleCourse>,
    pub mode: MatriculaMode,
}

#[async_trait]
impl RumadScreen for MatriculaScreen {
    /// `Actions` exits via its own `S`=Salir option -- a normal `select`,
    /// same as `MenuScreen`'s "0"/"S=salir" (see that impl's `exit` doc
    /// comment for why that still counts as a real exit destination, not
    /// a bail). `Bajas`/`Altas`/`Cambio` have no such listed option --
    /// they exit via the free-text "FIN" instead.
    ///
    /// `Section` has no confirmed exit: its footer offers "CAN=Regresar",
    /// but which keystroke CAN is hasn't been recorded, and "FIN" or "S"
    /// would be typed into the section field.
    async fn exit(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        match self.mode {
            MatriculaMode::Actions { .. } => self.select(session, "S").await,
            MatriculaMode::Bajas | MatriculaMode::Altas | MatriculaMode::Cambio => {
                self.line(session, "FIN").await
            }
            MatriculaMode::Section { .. } => {
                anyhow::bail!("the section prompt's exit (CAN) isn't confirmed live")
            }
        }
    }

    fn can_exit(&self) -> bool {
        !matches!(self.mode, MatriculaMode::Section { .. })
    }
}

/// Each step of an add, drop or section change, from the `Actions` prompt
/// ("A=Alta B=Baja C=Cambio ... S=Salir") and the `[Altas]`/`[Bajas]`/
/// `[Cambio]` course prompt that follows. Leaving either is `exit()`
/// (`S`, or "FIN" on the course prompt).
///
/// A transaction is `start_add`/`start_drop`/`start_change`, then
/// `enter_course(code)`, then `choose_section` if the `Section` prompt
/// follows. Success shows a "transaccion procesada" notice.
impl MatriculaScreen {
    /// `Actions` -> the `[Altas]` course prompt.
    pub async fn start_add(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.select_action(session, "A").await
    }

    /// `Actions` -> the `[Bajas]` course prompt.
    pub async fn start_drop(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.select_action(session, "B").await
    }

    /// `Actions` -> the `[Cambio]` course prompt.
    pub async fn start_change(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.select_action(session, "C").await
    }

    /// On the `Section` prompt: picks one of the listed open sections, e.g. "096".
    pub async fn choose_section(
        &self,
        session: &mut TuiSession,
        section: &str,
    ) -> anyhow::Result<()> {
        let MatriculaMode::Section { sections, .. } = &self.mode else {
            anyhow::bail!("not on the section prompt; enter_course first");
        };
        match sections.iter().find(|s| s.section == section) {
            Some(s) if s.open => {}
            Some(_) => anyhow::bail!("section {section:?} is closed"),
            None => {
                let listed: Vec<_> = sections.iter().map(|s| s.section.as_str()).collect();
                anyhow::bail!(
                    "section {section:?} isn't listed (listed: {})",
                    listed.join(", ")
                );
            }
        }
        self.select(session, section).await
    }

    /// On the `[Altas]`/`[Bajas]`/`[Cambio]` prompt ("Abreviatura y numero
    /// de curso o FIN"): submits the course code, e.g. "FILO3001".
    pub async fn enter_course(&self, session: &mut TuiSession, course: &str) -> anyhow::Result<()> {
        if matches!(
            self.mode,
            MatriculaMode::Actions { .. } | MatriculaMode::Section { .. }
        ) {
            anyhow::bail!("not on a course prompt; call start_add/start_drop/start_change first");
        }
        if course.trim().eq_ignore_ascii_case("FIN") {
            anyhow::bail!("\"FIN\" leaves the prompt; use exit() for that");
        }
        self.line(session, course).await
    }

    async fn select_action(&self, session: &mut TuiSession, key: &str) -> anyhow::Result<()> {
        let MatriculaMode::Actions { options } = &self.mode else {
            anyhow::bail!(
                "not on the Actions prompt; exit() the current {:?} prompt first",
                self.mode
            );
        };
        select_listed(self, session, options, key).await
    }
}

fn course_pattern() -> &'static Regex {
    static PATTERN: OnceLock<Regex> = OnceLock::new();
    // Matches filled schedule rows like " 1.  INSO 4101      080     3    S".
    // Empty slots ("7.", "8.", ...) simply don't match, so they're
    // naturally excluded rather than needing separate handling. Not
    // anchored to end-of-line: a course-selection sub-flow (e.g.
    // `alta_seccion.txt`) overlays a "SECCIONES DISPONIBLES ..." side
    // panel on the same rows as the course list, so trailing content after
    // the status column must be tolerated rather than required absent.
    PATTERN.get_or_init(|| {
        Regex::new(r"(?m)^\s*(\d{1,2})\.\s+([A-Z]{2,4}\s+\d{3,4})\s+(\d{2,3})\s+(\d{1,2})\s+(\S+)")
            .unwrap()
    })
}

/// The `Section` prompt, if `raw` shows one: the course from the side
/// panel's "SECCIONES DISPONIBLES CURSO: FILO 3001" header, and the section
/// numbers listed in that panel's column below it.
pub(super) fn scrape_section_prompt(raw: &str) -> Option<MatriculaMode> {
    const HEADER: &str = "SECCIONES DISPONIBLES CURSO:";
    if !raw.contains("Seccion seleccionada") {
        return None;
    }
    let lines: Vec<&str> = raw.lines().collect();
    let Some((row, column)) = lines
        .iter()
        .enumerate()
        .find_map(|(i, l)| l.find(HEADER).map(|c| (i, c)))
    else {
        return Some(MatriculaMode::Section {
            course: String::new(),
            sections: Vec::new(),
        });
    };
    let course = lines[row][column + HEADER.len()..]
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ");
    let sections = lines[row + 1..]
        .iter()
        .map(|l| l.get(column..).unwrap_or("").trim())
        .take_while(|panel| !panel.is_empty())
        .flat_map(str::split_whitespace)
        .filter(|s| s.len() >= 3 && s.chars().all(|c| c.is_ascii_alphanumeric()))
        .map(|section| PanelSection {
            section: section.to_string(),
            open: true,
        })
        .collect();
    Some(MatriculaMode::Section { course, sections })
}

pub(super) fn scrape_courses(raw: &str) -> Vec<ScheduleCourse> {
    course_pattern()
        .captures_iter(raw)
        .map(|c| ScheduleCourse {
            slot: c[1].to_string(),
            course: c[2].split_whitespace().collect::<Vec<_>>().join(" "),
            section: c[3].to_string(),
            credits: c[4].to_string(),
            status: c[5].to_string(),
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::screens::{classify, MatriculaScreen, TuiScreen};

    const SELECT: &str = include_str!("../../../screens/matricula/select.txt");
    const BAJAS: &str = include_str!("../../../screens/matricula/bajas.txt");
    const ALTA: &str = include_str!("../../../screens/matricula/alta.txt");
    const CAMBIOS: &str = include_str!("../../../screens/matricula/cambios.txt");
    const ALTA_SECCION: &str = include_str!("../../../screens/matricula/alta_seccion.txt");

    #[test]
    fn classifies_matricula_with_actions_mode() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = classify(SELECT).screen
        else {
            panic!("expected Matricula");
        };
        assert_eq!(
            courses,
            vec![
                ScheduleCourse {
                    slot: "1".into(),
                    course: "INGE 3045".into(),
                    section: "086".into(),
                    credits: "3".into(),
                    status: "S".into(),
                },
                ScheduleCourse {
                    slot: "2".into(),
                    course: "BIOL 3031".into(),
                    section: "066".into(),
                    credits: "3".into(),
                    status: "S".into(),
                },
                ScheduleCourse {
                    slot: "3".into(),
                    course: "EDFI 3645".into(),
                    section: "041".into(),
                    credits: "2".into(),
                    status: "S".into(),
                },
                ScheduleCourse {
                    slot: "4".into(),
                    course: "FILO 4045".into(),
                    section: "020".into(),
                    credits: "3".into(),
                    status: "S".into(),
                },
            ]
        );
        let MatriculaMode::Actions { options } = mode else {
            panic!("expected Actions mode");
        };
        assert_eq!(
            options.iter().map(|o| o.key.as_str()).collect::<Vec<_>>(),
            ["A", "B", "C", "H", "P", "M", "F", "O", "S"]
        );
        assert_eq!(options[0].label, "Alta");
        // The single-space-separated tail ("...O=CodigoReservar S=Salir")
        // is the case that broke a whitespace-run-based split.
        assert_eq!(options[7].label, "CodigoReservar");
        assert_eq!(options[8].label, "Salir");
    }

    #[test]
    fn classifies_matricula_with_bajas_mode() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = classify(BAJAS).screen else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 4);
        assert_eq!(mode, MatriculaMode::Bajas);
    }

    #[test]
    fn classifies_matricula_with_altas_mode() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = classify(ALTA).screen else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 4);
        assert_eq!(mode, MatriculaMode::Altas);
    }

    #[test]
    fn classifies_matricula_with_cambio_mode() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = classify(CAMBIOS).screen
        else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 4);
        assert_eq!(mode, MatriculaMode::Cambio);
    }

    #[test]
    fn classifies_the_add_section_prompt() {
        let TuiScreen::Matricula(MatriculaScreen { mode, .. }) = classify(ALTA_SECCION).screen
        else {
            panic!("expected Matricula");
        };
        assert_eq!(
            mode,
            MatriculaMode::Section {
                course: "FILO 3001".into(),
                sections: vec![PanelSection {
                    section: "096".into(),
                    open: true
                }],
            }
        );
    }

    #[test]
    fn other_modes_are_not_the_section_prompt() {
        for raw in [SELECT, ALTA, BAJAS, CAMBIOS] {
            assert_eq!(scrape_section_prompt(raw), None);
        }
    }

    #[test]
    fn course_rows_tolerate_a_trailing_side_panel() {
        // alta_seccion.txt overlays "SECCIONES DISPONIBLES CURSO: ..." text
        // after the status column on some rows -- course_pattern must not
        // require end-of-line right after the status field.
        let TuiScreen::Matricula(MatriculaScreen { courses, .. }) = classify(ALTA_SECCION).screen
        else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 4);
        assert_eq!(courses[0].course, "INGE 3045");
        assert_eq!(courses[0].status, "S");
    }
}
