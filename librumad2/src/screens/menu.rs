//! `MenuScreen` -- the shape shared by every screen that's just a
//! numbered/lettered list of options read one keystroke at a time. Four
//! real remote prompts render this way; rather than four near-identical
//! structs, `MenuKind` says which one a given `MenuScreen` is (the
//! frontend picks its own title/behavior off it) while the struct and its
//! `RumadScreen` impl stay shared. Three of the four are fully identical
//! in behavior too (default `select`/`line`/`exit`, exit key "0");
//! `HorarioSemester` is the one exception (no free-text prompt at all, and
//! exits via PF4 instead of "0"), so `RumadScreen for MenuScreen` branches
//! on `kind` for just those two methods.

use async_trait::async_trait;
use regex::Regex;
use serde::Serialize;
use std::sync::OnceLock;

use super::interact::select_listed;
use super::{MenuOption, RumadScreen};
use crate::ssh::key::Key;
use crate::ssh::session::TuiSession;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
pub enum MenuKind {
    /// `MENU PRINCIPAL:` -- the very first screen after connecting, e.g.
    /// "1.  Seleccion de Secciones  (Matricula)" ... "0.  SALIR DEL
    /// SISTEMA".
    MainMenu,
    /// `MENU PRINCIPAL`'s option 5 submenu ("Ver otra informacion"), e.g.
    /// "1.  Evaluacion certificacion de Ayuda Economica" ... "0.
    /// Finalizar". Structurally identical to `MainMenu` -- confirmed live,
    /// its own "0. Finalizar" is the same exit key `MainMenu`'s "0. SALIR
    /// DEL SISTEMA" uses -- but kept as its own `MenuKind` so the frontend
    /// renders its own title instead of relabeling it as "MENU PRINCIPAL".
    MenuDespliegue,
    /// `"Indique Semestre:"` -- which term to browse sections for, shown
    /// after a successful `Login`, e.g. "1=1er Sem   2=2do Sem   3=1er
    /// Verano o Verano Extendido   4=2do Verano o Admision Temprana
    /// S=salir".
    SelectPeriod,
    /// `MenuDespliegue` option 6's first step ("Horario de cursos
    /// disponibles en Matricula"): pick a semester before searching a
    /// course code, e.g. "Indique semestre  (1=1erVer   2=1erSem
    /// 3=2doSem   4=2doVer)      [PF4=(9)Fin]". Distinct from
    /// `SelectPeriod`'s own "Indique Semestre:" (capital S) in the
    /// `Login`/`Matricula` flow -- this one is lowercase, compact
    /// ("1=1erVer" rather than "1=1er Sem"), parenthesized, and exits via
    /// `[PF4=(9)Fin]` instead of a listed "S=salir" option (see
    /// `screens::tests::horario_semestre_is_not_mistaken_for_select_period`).
    HorarioSemester,
}

#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct MenuScreen {
    pub menu: MenuKind,
    pub options: Vec<MenuOption>,
}

#[async_trait]
impl RumadScreen for MenuScreen {
    /// `MainMenu`/`MenuDespliegue`/`SelectPeriod` all have a free-text
    /// prompt available (even if unused) via the default; `HorarioSemester`
    /// genuinely has none, just its four numbered/lettered options.
    async fn line(&self, session: &mut TuiSession, text: &str) -> anyhow::Result<()> {
        if self.menu == MenuKind::HorarioSemester {
            anyhow::bail!("HorarioSemester has no free-text prompt; use select()")
        }
        session.send_line(text).await
    }

    /// `MainMenu`/`MenuDespliegue`/`SelectPeriod` all exit via the default
    /// "0" (confirmed live for the first two; `SelectPeriod`'s own
    /// "S=salir" is just a normal `select`, not a separate exit keystroke,
    /// so the default "0" is simply never used there but is harmless).
    /// `HorarioSemester` is the one exception -- PF4 exits it specifically,
    /// per its own footer's "[PF4=(9)Fin]" hint. Either way `exit()`
    /// reaches a real destination for every kind, so `can_exit`'s default
    /// (`true`) needs no override here -- see that method's own doc
    /// comment on why this is deliberately still worth a dedicated
    /// control even for the three kinds whose exit key is also listed
    /// among `options`.
    async fn exit(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        match self.menu {
            MenuKind::HorarioSemester => session.send_key(Key::F4).await,
            _ => self.select(session, "0").await,
        }
    }
}

/// An academic term, as offered by `SelectPeriod` and `HorarioSemester`.
/// The two prompts number them differently, so callers name the term and
/// [`MenuScreen::choose_term`] picks the right key.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Term {
    FirstSemester,
    SecondSemester,
    /// "1er Verano o Verano Extendido" on `SelectPeriod`.
    FirstSummer,
    /// "2do Verano o Admision Temprana" on `SelectPeriod`.
    SecondSummer,
}

impl MenuScreen {
    /// Selects the one option whose label contains `label` (ignoring case),
    /// e.g. `choose(session, "Curriculo")`. Errors unless exactly one matches.
    pub async fn choose(&self, session: &mut TuiSession, label: &str) -> anyhow::Result<()> {
        let key = self.key_for_label(label)?.to_string();
        self.select(session, &key).await
    }

    fn key_for_label(&self, label: &str) -> anyhow::Result<&str> {
        let needle = label.to_lowercase();
        let matches: Vec<_> = self
            .options
            .iter()
            .filter(|o| o.label.to_lowercase().contains(&needle))
            .collect();
        match matches.as_slice() {
            [option] => Ok(&option.key),
            [] => anyhow::bail!("no {:?} option labeled {label:?}", self.menu),
            _ => anyhow::bail!("{label:?} matches several {:?} options", self.menu),
        }
    }

    /// `MainMenu` -> `SelectPeriod` -> `Login`: "Seleccion de Secciones (Matricula)".
    pub async fn open_registration(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.require(MenuKind::MainMenu)?;
        self.choose(session, "Seleccion de Secciones").await
    }

    /// `MainMenu` -> `MenuDespliegue` ("Ver otra informacion"): option 5,
    /// confirmed live by `tests/production.rs`.
    pub async fn open_more_info(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.require(MenuKind::MainMenu)?;
        select_listed(self, session, &self.options, "5").await
    }

    /// `MenuDespliegue` -> the paged `Curriculum` evaluation.
    pub async fn open_curriculum(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.require(MenuKind::MenuDespliegue)?;
        self.choose(session, "Curriculo").await
    }

    /// `MenuDespliegue` -> `HorarioSemester`, the first step of the course
    /// section search ("Horario de cursos disponibles en Matricula").
    pub async fn open_course_search(&self, session: &mut TuiSession) -> anyhow::Result<()> {
        self.require(MenuKind::MenuDespliegue)?;
        self.choose(session, "Horario de cursos disponibles").await
    }

    /// Picks `term` on `SelectPeriod` (then `Login`) or `HorarioSemester`
    /// (then the course search).
    pub async fn choose_term(&self, session: &mut TuiSession, term: Term) -> anyhow::Result<()> {
        let key = self.term_key(term)?;
        select_listed(self, session, &self.options, key).await
    }

    fn term_key(&self, term: Term) -> anyhow::Result<&'static str> {
        Ok(match (self.menu, term) {
            // "1=1er Sem, 2=2do Sem, 3=1er Verano o Verano Extendido, 4=2do Verano ..."
            (MenuKind::SelectPeriod, Term::FirstSemester) => "1",
            (MenuKind::SelectPeriod, Term::SecondSemester) => "2",
            (MenuKind::SelectPeriod, Term::FirstSummer) => "3",
            (MenuKind::SelectPeriod, Term::SecondSummer) => "4",
            // "1=1erVer 2=1erSem 3=2doSem 4=2doVer"
            (MenuKind::HorarioSemester, Term::FirstSummer) => "1",
            (MenuKind::HorarioSemester, Term::FirstSemester) => "2",
            (MenuKind::HorarioSemester, Term::SecondSemester) => "3",
            (MenuKind::HorarioSemester, Term::SecondSummer) => "4",
            (kind, _) => anyhow::bail!("{kind:?} doesn't offer terms"),
        })
    }

    fn require(&self, kind: MenuKind) -> anyhow::Result<()> {
        if self.menu != kind {
            anyhow::bail!("expected {kind:?}, but this is {:?}", self.menu);
        }
        Ok(())
    }
}

/// Unique to `HorarioSemester`'s prompt: lowercase "semestre", unlike
/// `SelectPeriod`'s "Indique Semestre:".
pub(super) const HORARIO_SEMESTER_DETECT_HINT: &str = "Indique semestre";

fn compact_equals_pattern() -> &'static Regex {
    static PATTERN: OnceLock<Regex> = OnceLock::new();
    // "1=1erVer   2=1erSem   3=2doSem   4=2doVer" -- no spaces around "=".
    // `scrape::scrape_equals_options`'s generic word-splitting would
    // misfire here: the enclosing parens glue onto the adjacent
    // digit/word ("(1=1erVer", "4=2doVer)"), and the line's own
    // "[PF4=(9)Fin]" hint isn't a real option. Anchoring the key to `\d+`
    // specifically (PF4's key is letters) and the label to `\w+` (which
    // stops at the ")" following the last option, and can never start a
    // match right after "PF4=" since a "(" immediately follows there)
    // sidesteps both without needing to special-case the parens at all.
    PATTERN.get_or_init(|| Regex::new(r"(\d+)=(\w+)").unwrap())
}

pub(super) fn scrape_horario_semester_options(raw: &str) -> Vec<MenuOption> {
    compact_equals_pattern()
        .captures_iter(raw)
        .map(|c| MenuOption {
            key: c[1].to_string(),
            label: c[2].to_string(),
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use crate::screens::{classify, MenuKind, MenuOption, MenuScreen, Term, TuiScreen};

    const MENU_DESPLIEGUE: &str = include_str!("../../../screens/menu_despliegue/menu.txt");
    const SELECT_PERIOD: &str = include_str!("../../../screens/matricula/select_period.txt");
    const HORARIO_SEMESTRE: &str =
        include_str!("../../../screens/menu_despliegue/horario_semestre.txt");

    #[test]
    fn classifies_menu_despliegue() {
        let TuiScreen::Menu(screen) = classify(MENU_DESPLIEGUE).screen else {
            panic!("expected Menu");
        };
        assert_eq!(screen.menu, MenuKind::MenuDespliegue);
        assert_eq!(
            screen.options[0],
            MenuOption {
                key: "1".into(),
                label: "Evaluacion certificacion de Ayuda Economica".into()
            }
        );
        assert_eq!(
            screen.options[5],
            MenuOption {
                key: "6".into(),
                label: "Horario de cursos disponibles en Matricula".into()
            }
        );
        assert_eq!(
            screen.options.last().unwrap(),
            &MenuOption {
                key: "0".into(),
                label: "Finalizar".into()
            }
        );
    }

    #[test]
    fn classifies_select_period() {
        let TuiScreen::Menu(screen) = classify(SELECT_PERIOD).screen else {
            panic!("expected Menu");
        };
        assert_eq!(screen.menu, MenuKind::SelectPeriod);
        assert_eq!(
            screen.options,
            vec![
                MenuOption {
                    key: "1".into(),
                    label: "1er Sem".into()
                },
                MenuOption {
                    key: "2".into(),
                    label: "2do Sem".into()
                },
                MenuOption {
                    key: "3".into(),
                    label: "1er Verano o Verano Extendido".into()
                },
                MenuOption {
                    key: "4".into(),
                    label: "2do Verano o Admision Temprana".into()
                },
                MenuOption {
                    key: "S".into(),
                    label: "salir".into()
                },
            ]
        );
    }

    #[test]
    fn classifies_horario_semester() {
        let TuiScreen::Menu(screen) = classify(HORARIO_SEMESTRE).screen else {
            panic!("expected Menu");
        };
        assert_eq!(screen.menu, MenuKind::HorarioSemester);
        assert_eq!(
            screen.options,
            vec![
                MenuOption {
                    key: "1".into(),
                    label: "1erVer".into()
                },
                MenuOption {
                    key: "2".into(),
                    label: "1erSem".into()
                },
                MenuOption {
                    key: "3".into(),
                    label: "2doSem".into()
                },
                MenuOption {
                    key: "4".into(),
                    label: "2doVer".into()
                },
            ]
        );
    }

    // `Indique semestre` here is lowercase and shaped differently
    // ("(1=1erVer   2=1erSem ...)" plus a `[PF4=(9)Fin]` hint) from the
    // Matricula flow's own period prompt (`Indique Semestre:`, capital
    // S) -- a different real screen that happens to share a similar
    // phrase, not the same prompt.
    #[test]
    fn horario_semestre_is_not_mistaken_for_select_period() {
        let TuiScreen::Menu(screen) = classify(HORARIO_SEMESTRE).screen else {
            panic!("expected Menu");
        };
        assert_ne!(screen.menu, MenuKind::SelectPeriod);
    }

    fn menu(raw: &str) -> MenuScreen {
        let TuiScreen::Menu(screen) = classify(raw).screen else {
            panic!("expected Menu");
        };
        screen
    }

    #[test]
    fn menu_despliegue_labels_resolve_to_their_keys() {
        let screen = menu(MENU_DESPLIEGUE);
        assert_eq!(screen.key_for_label("Curriculo").unwrap(), "2");
        // Matches the "6" `tests/production.rs` sends to reach HorarioSemester.
        assert_eq!(
            screen
                .key_for_label("Horario de cursos disponibles")
                .unwrap(),
            "6"
        );
        assert!(
            screen.key_for_label("Horario").is_err(),
            "ambiguous: options 6 and 8"
        );
        assert!(screen.key_for_label("Nada").is_err());
    }

    #[test]
    fn terms_resolve_to_each_prompts_own_numbering() {
        for (raw, first_semester, first_summer) in
            [(SELECT_PERIOD, "1", "3"), (HORARIO_SEMESTRE, "2", "1")]
        {
            let screen = menu(raw);
            let keys: Vec<_> = screen.options.iter().map(|o| o.key.as_str()).collect();
            for term in [
                Term::FirstSemester,
                Term::SecondSemester,
                Term::FirstSummer,
                Term::SecondSummer,
            ] {
                assert!(
                    keys.contains(&screen.term_key(term).unwrap()),
                    "{term:?} on {:?}",
                    screen.menu
                );
            }
            assert_eq!(
                screen.term_key(Term::FirstSemester).unwrap(),
                first_semester
            );
            assert_eq!(screen.term_key(Term::FirstSummer).unwrap(), first_summer);
        }
        assert!(menu(MENU_DESPLIEGUE).term_key(Term::FirstSemester).is_err());
    }
}
