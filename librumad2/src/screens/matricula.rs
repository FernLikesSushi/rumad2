//! The student's course schedule -- a `C U R S O` table under a header
//! reading `M A T R I C U L A` in the older captures and `SELECCION DE
//! SECCIONES` in the current live one -- plus whichever sub-mode is
//! currently active.

use async_trait::async_trait;
use regex::Regex;
use serde::Serialize;
use std::sync::OnceLock;

use super::interact::select_listed;
use super::{Dialog, MenuOption, RumadScreen};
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
    /// listing the course's sections (`alta_seccion.txt`). Like the course
    /// prompt it follows, this one reads a free-text line, Enter-terminated
    /// (confirmed live) -- entering a section is a `line`, not a bare
    /// keystroke. Afterwards the remote is back on the `[Altas]`/`[Bajas]`/
    /// `[Cambio]` course prompt (confirmed live) -- the mode is still in
    /// progress -- with a "transaccion procesada" notice marking success.
    /// Its footer's "CAN=Regresar" leaves it (see `MatriculaScreen`'s
    /// `RumadScreen::exit`).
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
/// 3    S" under the `C U R S O` table header (the screen title above it
/// reads "M A T R I C U L A" in the older captures, "SELECCION DE
/// SECCIONES" in the current live one -- see `detect`), plus whichever
/// `MatriculaMode` sub-prompt is currently active underneath it.
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct MatriculaScreen {
    pub courses: Vec<ScheduleCourse>,
    pub mode: MatriculaMode,
}

#[async_trait]
impl RumadScreen for MatriculaScreen {
    /// Every mode leaves via the keystroke its own footer advertises.
    /// `Actions` exits via its own `S`=Salir option -- a normal `select`,
    /// same as `MenuScreen`'s "0"/"S=salir" (see that impl's `exit` doc
    /// comment for why that still counts as a real exit destination, not
    /// a bail). `Bajas`/`Altas`/`Cambio` have no such listed option --
    /// they exit via the free-text "FIN" their prompt names
    /// ("Abreviatura y numero de curso o FIN"). `Section` exits the same
    /// way by typing the literal word "CAN" (with Enter) that its footer
    /// names ("CAN=Regresar"), not the ASCII cancel control character.
    /// When the "no open sections" notice is still waiting on Enter, the
    /// Enter goes first.
    async fn exit(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        match self.mode {
            MatriculaMode::Actions { .. } => self.select(session, "S").await,
            MatriculaMode::Bajas | MatriculaMode::Altas | MatriculaMode::Cambio => {
                self.line(session, "FIN").await
            }
            MatriculaMode::Section { .. } => {
                // A course with no open sections first holds the empty panel
                // on "Oprima <<Enter>> para continuar" (`alta_sin_secciones.txt`):
                // the remote takes CAN only after that Enter.
                if session.screen_text().contains(ENTER_PROMPT) {
                    self.continue_screen(session).await?;
                }
                self.line(session, "CAN").await
            }
        }
    }
}

/// Each step of an add, drop or section change, from the `Actions` prompt
/// ("A=Alta B=Baja C=Cambio ... S=Salir") and the `[Altas]`/`[Bajas]`/
/// `[Cambio]` course prompt that follows. A transaction is
/// `start_add`/`start_drop`/`start_change`, then `enter_course(code)`,
/// then `choose_section` if the `Section` prompt follows. Entering the
/// section lands back on the *same* `[Altas]`/`[Bajas]`/`[Cambio]` course
/// prompt (confirmed live) -- the mode is still in progress, ready for
/// another course code or "FIN" -- it does not fall back to `Actions` on
/// its own. Success shows a "transaccion procesada" notice.
///
/// Leaving a mode is `exit()`: `S` from `Actions`, "FIN" on a course
/// prompt, the word "CAN" on the section prompt.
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

    /// On the `Section` prompt: submits one of the listed open sections as
    /// an Enter-terminated line, e.g. "096" -- both this prompt and the
    /// course-code prompt before it expect a line, confirmed live. The
    /// prompt only knows bare numbers, so a section carried in with the
    /// search screen's decorations ("015L*") is matched and typed as what
    /// `typed_section` leaves of it, "015".
    pub async fn choose_section(
        &self,
        session: &mut TuiSession,
        section: &str,
    ) -> anyhow::Result<()> {
        let MatriculaMode::Section { sections, .. } = &self.mode else {
            anyhow::bail!("not on the section prompt; enter_course first");
        };
        let section = typed_section(section);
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
        self.line(session, &section).await
    }

    /// On the `[Altas]`/`[Bajas]`/`[Cambio]` prompt ("Abreviatura y numero
    /// de curso o FIN"): submits the course code, e.g. "FILO3001".
    ///
    /// The prompt reads compact codes ("HIST3455"); codes carried with the
    /// table's display spacing ("HIST 3455") are rejected outright --
    /// observed live: typing "HIST 3455" for a course that exists answers
    /// "Curso NO se ofrece: HIST 3455" -- so the spacing is stripped here.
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
        self.line(session, &typed_course_code(course)).await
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

/// The compact form of a course code for the course prompt: all whitespace
/// stripped, so both "HIST 3455" and "HIST3455" type as "HIST3455".
fn typed_course_code(course: &str) -> String {
    course.split_whitespace().collect()
}

/// The form of a section for the section prompt and for comparing against
/// the course list: digits only. The search screens decorate sections --
/// "101 *" marks a closed one, "015L*" a lab -- but Matricula's section
/// prompt and schedule table only ever carry the number itself.
pub(crate) fn typed_section(section: &str) -> String {
    section.chars().filter(|c| c.is_ascii_digit()).collect()
}

/// This screen has been seen wearing two title headers: the `screens/`
/// captures (1er Sem 2026-2027) read "M A T R I C U L A   1er Sem
/// 2026-2027    ESTUDIANTE", the live one (2do Sem 2026-2027) reads
/// "SELECCION DE SECCIONES 2do Sem 2026-2027  ESTUDIANTE" -- everything
/// below the title row is the same screen either way. The all-caps second
/// hint can't catch `MENU PRINCIPAL`: its own "Seleccion de Secciones
/// (Matricula)" option label is mixed-case (`screens::tests` locks that
/// both ways). `SelectPeriod` wears this same header (see
/// `select_period.txt`), which is why `classify_screen` must keep checking
/// its "Indique Semestre" prompt before this.
pub(super) fn detect(raw: &str) -> bool {
    raw.contains("M A T R I C U L A") || raw.contains("SELECCION DE SECCIONES")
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
///
/// A course with no open sections reaches it in two steps. First the empty
/// panel shows over "Curso NO tiene secciones disponibles (Cerradas y/o
/// Reservadas)" and "Oprima <<Enter>> para continuar" (`alta_sin_secciones.txt`;
/// the message is a `Dialog::Notice`, see `scrape_enter_notice`). Then
/// Enter brings up the usual prompt over the same empty panel
/// (`alta_sin_secciones_seccion.txt`). Both are this mode with no sections.
pub(super) fn scrape_section_prompt(raw: &str) -> Option<MatriculaMode> {
    const HEADER: &str = "SECCIONES DISPONIBLES CURSO:";
    let no_sections_notice = raw.contains(HEADER) && raw.contains(ENTER_PROMPT);
    if !raw.contains("Seccion seleccionada") && !no_sections_notice {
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

/// Which requirement a `Requisite` is, after the side panel's label.
#[derive(Debug, Clone, Copy, PartialEq, Serialize)]
pub enum RequisiteKind {
    /// "Prerq.:"
    Prerequisite,
    /// "Corrq.:"
    Corequisite,
    /// "Otrrq.:"
    Other,
}

/// One requirement of a refused course, from the side panel beside the
/// schedule table, e.g. "Prerq.:  CIIC4082 O INEL4206 O DIR".
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct Requisite {
    pub kind: RequisiteKind,
    /// The remote's own text after the label: course codes joined by "O"
    /// (or), possibly "DIR" -- see `Dialog::CourseRefusal`.
    pub text: String,
}

/// The remote's answer to a course code it refused, printed between the
/// schedule table's last row ("12.") and the `[Altas]`/`[Bajas]`/`[Cambio]`
/// course prompt it re-shows, e.g. "INEL4115 * Curso en expediente" (the
/// course is already on the student's record, `alta_curso_en_expediente.txt`)
/// or "Curso NO se ofrece: HIST 3455". Neither wears the `*** ... ***` /
/// `<< ... >>` markers `notice` looks for, so without this the refusal
/// reaches the app as a silent redraw of the same prompt. The remote can
/// print more than one reason ("NO es curso GRADO" above "... NO cumple con
/// los prerrequisitos ...", `alta_prerrequisitos_dir.txt`); each is its own
/// entry.
///
/// A prerequisite refusal also lists the refused course's requirements in a
/// side panel beside the table (`alta_prerrequisitos.txt`) -- see
/// `scrape_requisites`.
pub(super) fn scrape_course_refusal(raw: &str) -> Option<Dialog> {
    const PROMPT: &str = "Abreviatura y numero de curso";
    let lines: Vec<&str> = raw.lines().collect();
    let prompt = lines.iter().position(|l| l.contains(PROMPT))?;
    let last_row = lines[..prompt]
        .iter()
        .rposition(|l| l.trim_start().starts_with("12."))?;
    let reasons: Vec<String> = lines[last_row + 1..prompt]
        .iter()
        .map(|l| collapse(l))
        .filter(|l| !l.is_empty())
        .collect();
    if reasons.is_empty() {
        return None;
    }
    let requisites = scrape_requisites(&lines[..=last_row]);
    let director_approval = requisites
        .iter()
        .any(|r| r.text.split_whitespace().any(|word| word == "DIR"));
    Some(Dialog::CourseRefusal {
        reasons,
        requisites,
        director_approval,
    })
}

/// The line the remote waits on Enter with, under a Matricula message.
const ENTER_PROMPT: &str = "Oprima <<Enter>> para continuar";

/// A message printed under the schedule table that the remote holds on
/// screen until Enter ("Oprima <<Enter>> para continuar"), e.g. "Curso NO
/// tiene secciones disponibles (Cerradas y/o Reservadas)" after a course
/// code with no open sections (`alta_sin_secciones.txt`).
pub(super) fn scrape_enter_notice(raw: &str) -> Option<String> {
    let lines: Vec<&str> = raw.lines().collect();
    let prompt = lines.iter().position(|l| l.contains(ENTER_PROMPT))?;
    let last_row = lines[..prompt]
        .iter()
        .rposition(|l| l.trim_start().starts_with("12."))?;
    let message = lines[last_row + 1..prompt]
        .iter()
        .map(|l| collapse(l))
        .filter(|l| !l.is_empty())
        .collect::<Vec<_>>()
        .join(" ");
    (!message.is_empty()).then_some(message)
}

/// The requirements side panel on the table rows: "Prerq.:", "Corrq.:" and
/// "Otrrq.:" labels, all at one column, each followed by the requirement
/// ("CIIC4082 O INEL4206 O DIR"). Text in that column on a later row with no
/// label of its own continues the label above it. Labels the remote left
/// empty (a bare "Otrrq.:") are dropped.
fn scrape_requisites(rows: &[&str]) -> Vec<Requisite> {
    const LABELS: [(&str, RequisiteKind); 3] = [
        ("Prerq.:", RequisiteKind::Prerequisite),
        ("Corrq.:", RequisiteKind::Corequisite),
        ("Otrrq.:", RequisiteKind::Other),
    ];
    let Some(column) = rows
        .iter()
        .find_map(|l| LABELS.iter().find_map(|(label, _)| l.find(label)))
    else {
        return Vec::new();
    };
    let mut requisites: Vec<Requisite> = Vec::new();
    for row in rows {
        let panel = row.get(column..).unwrap_or("").trim();
        if let Some((label, kind)) = LABELS.iter().find(|(label, _)| panel.starts_with(label)) {
            requisites.push(Requisite {
                kind: *kind,
                text: collapse(&panel[label.len()..]),
            });
        } else if let (Some(last), false) = (requisites.last_mut(), panel.is_empty()) {
            last.text = format!("{} {}", last.text, collapse(panel))
                .trim()
                .to_string();
        }
    }
    requisites.retain(|r| !r.text.is_empty());
    requisites
}

/// `line` with every run of whitespace collapsed to one space, the VT's
/// column padding gone.
fn collapse(line: &str) -> String {
    line.split_whitespace().collect::<Vec<_>>().join(" ")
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
    use crate::screens::{classify, Dialog, MatriculaScreen, TuiScreen};

    const SELECT: &str = include_str!("../../../screens/matricula/select.txt");
    const BAJAS: &str = include_str!("../../../screens/matricula/bajas.txt");
    const ALTA: &str = include_str!("../../../screens/matricula/alta.txt");
    const CAMBIOS: &str = include_str!("../../../screens/matricula/cambios.txt");
    const ALTA_SECCION: &str = include_str!("../../../screens/matricula/alta_seccion.txt");
    const SELECCION_ACTIONS: &str =
        include_str!("../../../screens/matricula/seleccion_actions.txt");
    const SELECCION_ALTAS: &str = include_str!("../../../screens/matricula/seleccion_altas.txt");
    const SELECCION_SECCION: &str =
        include_str!("../../../screens/matricula/seleccion_seccion.txt");
    const ALTA_CURSO_EN_EXPEDIENTE: &str =
        include_str!("../../../screens/matricula/alta_curso_en_expediente.txt");
    const ALTA_PRERREQUISITOS: &str =
        include_str!("../../../screens/matricula/alta_prerrequisitos.txt");
    const ALTA_PRERREQUISITOS_DIR: &str =
        include_str!("../../../screens/matricula/alta_prerrequisitos_dir.txt");
    const ALTA_SIN_SECCIONES: &str =
        include_str!("../../../screens/matricula/alta_sin_secciones.txt");
    const ALTA_SIN_SECCIONES_SECCION: &str =
        include_str!("../../../screens/matricula/alta_sin_secciones_seccion.txt");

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
        for raw in [
            SELECT,
            ALTA,
            BAJAS,
            CAMBIOS,
            SELECCION_ACTIONS,
            SELECCION_ALTAS,
        ] {
            assert_eq!(scrape_section_prompt(raw), None);
        }
    }

    // The live remote (2do Sem 2026-2027) titles this screen "SELECCION DE
    // SECCIONES ..." instead of the "M A T R I C U L A ..." of the older
    // captures -- the table, course rows and every bottom prompt are the
    // same, so every mode must classify exactly as it does under the old
    // title. See `detect`.

    #[test]
    fn live_seleccion_de_secciones_title_classifies_as_matricula_in_every_mode() {
        for raw in [SELECCION_ACTIONS, SELECCION_ALTAS, SELECCION_SECCION] {
            assert!(
                matches!(classify(raw).screen, TuiScreen::Matricula(_)),
                "expected Matricula for:\n{raw}"
            );
        }
    }

    #[test]
    fn classifies_the_live_screen_with_actions_mode_and_an_empty_schedule() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) =
            classify(SELECCION_ACTIONS).screen
        else {
            panic!("expected Matricula");
        };
        assert!(
            courses.is_empty(),
            "a student who hasn't added any course yet has no rows"
        );
        let MatriculaMode::Actions { options } = mode else {
            panic!("expected Actions mode");
        };
        assert_eq!(
            options.iter().map(|o| o.key.as_str()).collect::<Vec<_>>(),
            ["A", "B", "C", "H", "P", "M", "F", "O", "S"]
        );
    }

    #[test]
    fn classifies_the_live_altas_prompt_with_a_just_added_course() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) =
            classify(SELECCION_ALTAS).screen
        else {
            panic!("expected Matricula");
        };
        assert_eq!(
            courses,
            vec![ScheduleCourse {
                slot: "1".into(),
                course: "FISI 4012".into(),
                section: "060".into(),
                credits: "3".into(),
                status: "S".into(),
            }]
        );
        assert_eq!(mode, MatriculaMode::Altas);
    }

    #[test]
    fn classifies_the_live_section_prompt_listing_several_sections() {
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) =
            classify(SELECCION_SECCION).screen
        else {
            panic!("expected Matricula");
        };
        // The panel is offered over the still-empty schedule row while
        // the add is in flight.
        assert!(courses.is_empty());
        assert_eq!(
            mode,
            MatriculaMode::Section {
                course: "FISI 4012".into(),
                sections: vec![
                    PanelSection {
                        section: "030".into(),
                        open: true
                    },
                    PanelSection {
                        section: "060".into(),
                        open: true
                    },
                    PanelSection {
                        section: "070".into(),
                        open: true
                    },
                ],
            }
        );
    }

    #[test]
    fn a_refused_course_code_surfaces_the_remotes_reason_as_a_notice() {
        // The remote re-shows the same [Altas] prompt with a plain-text
        // line under the table -- the course is already on the student's
        // record -- and no section panel.
        let result = classify(ALTA_CURSO_EN_EXPEDIENTE);
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = &result.screen else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 6);
        assert_eq!(*mode, MatriculaMode::Altas);
        assert_eq!(
            result.dialog,
            Some(Dialog::CourseRefusal {
                reasons: vec!["FISI4071 * Curso en expediente".into()],
                requisites: vec![],
                director_approval: false,
            })
        );
        // The remote is back on the course prompt, not waiting on Enter.
        assert!(!result.can_continue);
    }

    #[test]
    fn a_prerequisite_refusal_carries_the_side_panels_requisites() {
        let result = classify(ALTA_PRERREQUISITOS);
        let TuiScreen::Matricula(MatriculaScreen { courses, .. }) = &result.screen else {
            panic!("expected Matricula");
        };
        // The panel shares rows with the course list without breaking it.
        assert_eq!(courses.len(), 6);
        assert_eq!(courses[0].course, "QUIM 4102");
        assert_eq!(courses[0].status, "S");
        // The empty "Otrrq.:" is left out. "DIR" here is one option among
        // courses; it still means the director can clear the student.
        assert_eq!(
            result.dialog,
            Some(Dialog::CourseRefusal {
                reasons: vec!["QUIM5045 * NO cumple con los prerrequisitos o correquisitos".into()],
                requisites: vec![
                    Requisite {
                        kind: RequisiteKind::Prerequisite,
                        text: "MATE4031 O FISI4022 O DIR".into(),
                    },
                    Requisite {
                        kind: RequisiteKind::Corequisite,
                        text: "MATE4057 O FISI4063".into(),
                    },
                ],
                director_approval: true,
            })
        );
    }

    #[test]
    fn a_director_only_requisite_flags_director_approval_and_each_reason_keeps_its_line() {
        assert_eq!(
            classify(ALTA_PRERREQUISITOS_DIR).dialog,
            Some(Dialog::CourseRefusal {
                reasons: vec![
                    "NO es curso GRADO".into(),
                    "QUIM5091 * NO cumple con los prerrequisitos o correquisitos".into(),
                ],
                requisites: vec![Requisite {
                    kind: RequisiteKind::Prerequisite,
                    text: "DIR".into(),
                }],
                director_approval: true,
            })
        );
    }

    #[test]
    fn refusals_without_dir_dont_flag_director_approval() {
        let Some(Dialog::CourseRefusal {
            director_approval, ..
        }) = classify(ALTA_CURSO_EN_EXPEDIENTE).dialog
        else {
            panic!("expected a CourseRefusal");
        };
        assert!(!director_approval);
    }

    #[test]
    fn a_requisite_wrapped_onto_the_next_row_continues_its_label() {
        let rows = [
            " 1.  QUIM 4102      070     3    S      Prerq.:  MATE4031 O FISI4022 O",
            " 2.  MATE 4031      020     3    S               QUIM3002 O DIR",
            " 3.  GEOL 4015      050     3    S",
            " 4.  ECON 3021      036     3    S      Corrq.:  MATE4057",
        ];
        assert_eq!(
            scrape_requisites(&rows),
            [
                Requisite {
                    kind: RequisiteKind::Prerequisite,
                    text: "MATE4031 O FISI4022 O QUIM3002 O DIR".into(),
                },
                Requisite {
                    kind: RequisiteKind::Corequisite,
                    text: "MATE4057".into(),
                },
            ]
        );
    }

    #[test]
    fn other_refusal_wordings_surface_as_notices_too() {
        // Live-observed on the same spot under the table, with the remote's
        // own spacing; the course codes are stand-ins.
        let cases = [
            (
                "     MATE4031 *  NO  cumple con los prerrequisitos o correquisitos\n",
                "MATE4031 * NO cumple con los prerrequisitos o correquisitos",
            ),
            (
                "\n               Curso existe en matricula, NO se puede incluir\n",
                "Curso existe en matricula, NO se puede incluir",
            ),
            ("     NO  es curso GRADO\n", "NO es curso GRADO"),
        ];
        for (line, expected) in cases {
            let raw =
                ALTA_CURSO_EN_EXPEDIENTE.replace("     FISI4071 * Curso en expediente\n", line);
            let Some(Dialog::CourseRefusal { reasons, .. }) = classify(&raw).dialog else {
                panic!("expected a CourseRefusal for:\n{raw}");
            };
            assert_eq!(reasons, [expected]);
        }
    }

    #[test]
    fn course_prompts_without_a_message_have_no_notice() {
        for raw in [
            ALTA,
            BAJAS,
            CAMBIOS,
            SELECCION_ALTAS,
            SELECT,
            SELECCION_ACTIONS,
            ALTA_SECCION,
            SELECCION_SECCION,
        ] {
            assert_eq!(scrape_course_refusal(raw), None, "{raw}");
            assert_eq!(classify(raw).dialog, None, "{raw}");
        }
    }

    #[test]
    fn no_open_sections_is_an_empty_section_step_waiting_on_enter() {
        let result = classify(ALTA_SIN_SECCIONES);
        let TuiScreen::Matricula(MatriculaScreen { courses, mode }) = &result.screen else {
            panic!("expected Matricula");
        };
        assert_eq!(courses.len(), 6);
        assert_eq!(
            *mode,
            MatriculaMode::Section {
                course: "GEOL 4170".into(),
                sections: vec![],
            }
        );
        let Some(Dialog::Notice {
            message,
            input_required,
            ..
        }) = &result.dialog
        else {
            panic!("expected a Notice, got {:?}", result.dialog);
        };
        assert_eq!(
            message,
            "Curso NO tiene secciones disponibles (Cerradas y/o Reservadas)"
        );
        assert!(input_required);
        assert!(result.can_continue);
    }

    #[test]
    fn after_enter_the_section_prompt_lists_no_sections() {
        let result = classify(ALTA_SIN_SECCIONES_SECCION);
        let TuiScreen::Matricula(MatriculaScreen { mode, .. }) = &result.screen else {
            panic!("expected Matricula");
        };
        assert_eq!(
            *mode,
            MatriculaMode::Section {
                course: "GEOL 4170".into(),
                sections: vec![],
            }
        );
        assert_eq!(result.dialog, None);
    }

    #[test]
    fn course_codes_are_typed_compactly() {
        // The course prompt rejects the table's spaced display form.
        assert_eq!(typed_course_code("HIST 3455"), "HIST3455");
        assert_eq!(typed_course_code("  FILO  3001  "), "FILO3001");
        assert_eq!(typed_course_code("SOHU****"), "SOHU****");
    }

    #[test]
    fn sections_are_typed_as_bare_numbers() {
        // The search screen's "*" and lab "L" decorations are never part
        // of the section the remote knows.
        assert_eq!(typed_section("101 *"), "101");
        assert_eq!(typed_section("015L*"), "015");
        assert_eq!(typed_section("060"), "060");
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
