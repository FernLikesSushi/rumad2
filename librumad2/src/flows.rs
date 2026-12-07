//! Multi-step shortcuts on a [`Puppet`]: from wherever the session is, back
//! out to `MainMenu`, then through the menus to one destination screen.
//! Term prompts get the caller's chosen [`Term`], and `Login` gets the
//! caller's [`Credentials`]; without either, the flow stops on that prompt.

use std::fmt;

use anyhow::{bail, Result};

use crate::puppet::Puppet;
use crate::screens::{
    ClassifiedScreen, Dialog, LoginScreen, MenuKind, MenuScreen, RumadScreen, Term, TuiScreen,
};

/// Where a [`run`] ends up.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Flow {
    /// `MenuDespliegue` -> "Curriculo", the paged curriculum evaluation.
    Curriculum,
    /// `MenuDespliegue` -> "Matricula", the read-only registration report.
    RegistrationInfo,
    /// `MenuDespliegue` -> the course section search, past its term prompt.
    CourseSearch,
    /// `MainMenu` -> "Seleccion de Secciones", the interactive `Matricula`.
    Matriculate,
}

/// The student's own `Login` form details.
#[derive(Clone)]
pub struct Credentials {
    pub id_number: String,
    pub access_code: String,
    pub ssn_last4: String,
    pub birth_date: String,
}

impl fmt::Debug for Credentials {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str("Credentials(<redacted>)")
    }
}

/// The remote rejected the login details. Never retried: resending wrong
/// details risks locking the student out.
#[derive(Debug)]
pub struct CredentialsRejected(pub String);

impl fmt::Display for CredentialsRejected {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "login rejected: {}", self.0)
    }
}

impl std::error::Error for CredentialsRejected {}

/// Exits allowed while backing out to `MainMenu`.
const MAX_EXITS: usize = 8;
/// Term or `Login` prompts answered before the destination.
const MAX_PROMPTS: usize = 4;

/// Runs `flow` and returns the screen it lands on: the destination, the
/// term prompt if `term` is `None`, or `Login` if it was asked for and
/// `credentials` is `None`. A rejected
/// login fails with a [`CredentialsRejected`] (check with `downcast_ref`).
pub async fn run(
    p: &mut Puppet,
    flow: Flow,
    term: Option<Term>,
    credentials: Option<&Credentials>,
) -> Result<ClassifiedScreen> {
    p.refresh().await?;
    to_main_menu(p).await?;
    match flow {
        Flow::Matriculate => {
            p.act(async |m: &MenuScreen, s| m.open_registration(s).await)
                .await?;
        }
        Flow::Curriculum | Flow::RegistrationInfo | Flow::CourseSearch => {
            p.act(async |m: &MenuScreen, s| m.open_more_info(s).await)
                .await?;
            require_menu(p, MenuKind::MenuDespliegue)?;
            match flow {
                Flow::Curriculum => {
                    p.act(async |m: &MenuScreen, s| m.open_curriculum(s).await)
                        .await?
                }
                Flow::CourseSearch => {
                    p.act(async |m: &MenuScreen, s| m.open_course_search(s).await)
                        .await?
                }
                _ => {
                    p.act(async |m: &MenuScreen, s| open_registration_info(m, s).await)
                        .await?
                }
            };
        }
    }
    answer_prompts(p, term, credentials).await
}

/// From wherever the session is, exits until `MainMenu` shows.
pub async fn to_main_menu(p: &mut Puppet) -> Result<()> {
    p.wait_ready().await?;
    for _ in 0..MAX_EXITS {
        if is_menu(p.screen(), MenuKind::MainMenu) {
            return Ok(());
        }
        if !p.screen().can_exit {
            bail!(
                "can't get back to the main menu from {}",
                kind_name(p.screen())
            );
        }
        p.exit().await?;
    }
    bail!("still not on the main menu after {MAX_EXITS} exits")
}

/// Fills in the `Login` form. A wrong login redisplays the form instead of
/// erroring, so that fails with [`CredentialsRejected`].
pub async fn login(p: &mut Puppet, c: &Credentials) -> Result<()> {
    p.act(async |l: &LoginScreen, s| {
        l.login(s, &c.id_number, &c.access_code, &c.ssn_last4, &c.birth_date)
            .await
    })
    .await?;
    if let TuiScreen::Login(_) = p.screen().screen {
        let message = match &p.screen().dialog {
            Some(Dialog::Notice { message, .. }) => message.clone(),
            _ => "login details were rejected".to_string(),
        };
        return Err(CredentialsRejected(message).into());
    }
    Ok(())
}

/// `MenuDespliegue`'s "Matricula" option, matched exactly since
/// "matricula" is part of several other labels.
async fn open_registration_info(
    m: &MenuScreen,
    s: &mut crate::ssh::session::TuiSession,
) -> Result<()> {
    let Some(option) = m
        .options
        .iter()
        .find(|o| o.label.trim().eq_ignore_ascii_case("matricula"))
    else {
        bail!("no {:?} option labeled \"Matricula\"", m.menu);
    };
    m.select(s, &option.key).await
}

/// Answers term prompts and `Login` until some other screen shows, or one
/// shows that there is no answer for.
async fn answer_prompts(
    p: &mut Puppet,
    term: Option<Term>,
    credentials: Option<&Credentials>,
) -> Result<ClassifiedScreen> {
    for _ in 0..MAX_PROMPTS {
        // A rejection like "Semestre NO activo" re-shows the same prompt;
        // hand it back so the caller reports it instead of retrying.
        if p.screen().clone().or_err().is_err() {
            return Ok(p.screen().clone());
        }
        match &p.screen().screen {
            TuiScreen::Menu(m)
                if matches!(m.menu, MenuKind::SelectPeriod | MenuKind::HorarioSemester) =>
            {
                let Some(term) = term else {
                    bail!("no term provided for {:?}", m.menu)
                };
                p.act(async |m: &MenuScreen, s| m.choose_term(s, term).await)
                    .await?;
            }
            TuiScreen::Login(_) => {
                let Some(c) = credentials else {
                    return Ok(p.screen().clone());
                };
                login(p, c).await?;
            }
            _ => return Ok(p.screen().clone()),
        }
    }
    bail!(
        "still on {} after {MAX_PROMPTS} prompts",
        kind_name(p.screen())
    )
}

fn require_menu(p: &Puppet, kind: MenuKind) -> Result<()> {
    if !is_menu(p.screen(), kind) {
        bail!("expected {kind:?}, got {}", kind_name(p.screen()));
    }
    Ok(())
}

fn is_menu(s: &ClassifiedScreen, kind: MenuKind) -> bool {
    matches!(&s.screen, TuiScreen::Menu(m) if m.menu == kind)
}

fn kind_name(s: &ClassifiedScreen) -> String {
    match &s.screen {
        TuiScreen::Menu(m) => format!("{:?}", m.menu),
        other => format!("{other:?}")
            .split(['(', ' '])
            .next()
            .unwrap_or_default()
            .to_string(),
    }
}
