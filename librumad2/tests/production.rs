//! Integration tests that hit the real, live RUMAD system
//! (`config::DEFAULT_HOST`) over an actual SSH connection -- a canary for
//! the remote changing its screen format under us, not a general test
//! harness. Opt-in only: every test here is `#[ignore]`d so a plain
//! `cargo test` (per CLAUDE.md) never touches the network or a third
//! party's server. Run them explicitly with:
//!
//!   cargo test --test production -- --ignored
//!
//! `#[tokio::test]`, not `#[test]` -- `TuiSession`/`RumadScreen` are
//! `async fn` (russh, this app's SSH library, is async-only), so this
//! integration crate needs its own runtime to drive them.
//!
//! Drives screens through `librumad2::puppet::Puppet`, which dispatches
//! through `RumadScreen` (the same path the app uses)
//! and settles each result, rather than poking `TuiSession` directly.
//!
//! Most tests here use only `config::DEFAULT_USERNAME`/`DEFAULT_PASSWORD`
//! -- the shared, unauthenticated "estudiante" account, empty password,
//! público by design (see `config`'s own doc comment) -- and only
//! read-only navigation (menu selection, course-schedule search, itself
//! public information). None of them ever attempt Altas/Bajas/Cambio or
//! anything else that could mutate a real student's enrollment.
//!
//! `reaches_login_screen_with_real_account` is the one exception: it
//! needs a real student's own SSH-level credentials (the shared account
//! gets turned away before ever reaching `Login` -- see that test's own
//! doc comment), supplied only via env vars the *runner* sets locally,
//! never hardcoded here. It stops at classifying the `Login` screen and
//! backs out immediately -- it never actually submits `Login`'s 4 fields,
//! so no real login attempt (successful or not) ever happens.

use std::time::Duration;

use anyhow::Context;
use librumad2::puppet::{Puppet, Step};
use librumad2::screens::{ClassifiedScreen, Dialog, MenuKind, SearchKind, TuiScreen};
use librumad2::ssh::session::{TuiConfig, TuiSession};

/// Bounds each settle so a stuck remote fails the test instead of hanging it.
const SETTLE_TIMEOUT: Duration = Duration::from_secs(120);

async fn connect_as_shared_account() -> anyhow::Result<Puppet> {
    Puppet::connect(SETTLE_TIMEOUT)
        .await
        .context("failed to connect to the live RUMAD system")
}

fn is_menu(c: &ClassifiedScreen, kind: MenuKind) -> bool {
    matches!(&c.screen, TuiScreen::Menu(m) if m.menu == kind)
}

fn notice(c: &ClassifiedScreen) -> anyhow::Result<&str> {
    match &c.dialog {
        Some(Dialog::Notice { message, .. }) => Ok(message),
        other => anyhow::bail!("expected a Notice, got dialog: {other:?}"),
    }
}

/// MainMenu -> "5. Ver otra informacion" -> "6. Horario de cursos
/// disponibles en Matricula" -> "1=1erVer" -> Search(HorarioCurso).
async fn open_course_search(p: &mut Puppet) -> anyhow::Result<()> {
    p.run(&[
        Step::Select("5"),
        Step::Expect("MenuDespliegue", |c| is_menu(c, MenuKind::MenuDespliegue)),
        Step::Select("6"),
        Step::Expect("HorarioSemester", |c| is_menu(c, MenuKind::HorarioSemester)),
        Step::Select("1"),
        Step::Expect(
            "Search(HorarioCurso)",
            |c| matches!(&c.screen, TuiScreen::Search(s) if s.search == SearchKind::HorarioCurso),
        ),
    ])
    .await?;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network -- opt in with `cargo test --test production -- --ignored`"]
async fn connects_and_classifies_main_menu() -> anyhow::Result<()> {
    let p = connect_as_shared_account().await?;
    p.expect("the shared account's MainMenu", |c| {
        is_menu(c, MenuKind::MainMenu)
    })?;
    p.close().await;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network -- opt in with `cargo test --test production -- --ignored`"]
async fn main_menu_matricula_option_rejected_for_shared_account() -> anyhow::Result<()> {
    let mut p = connect_as_shared_account().await?;

    // "2. Seleccion de Secciones (Matricula)" -- account-specific, so the
    // shared account gets turned away rather than ever reaching the real
    // `Login` screen. See `screens/mod.rs`'s top doc comment.
    let classified = p.select("2").await?.clone();
    let message = notice(&classified)?.to_lowercase();
    assert!(
        message.contains("no esta disponible") || message.contains("no está disponible"),
        "expected the shared-account rejection notice, got: {message}"
    );
    assert!(
        classified.or_err().is_err(),
        "this specific rejection should be promoted to an Err by or_err()"
    );

    p.close().await;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network -- opt in with `cargo test --test production -- --ignored`"]
async fn searches_course_schedule_and_continues() -> anyhow::Result<()> {
    let mut p = connect_as_shared_account().await?;
    open_course_search(&mut p).await?;

    // A bare subject prefix (not a full course code) reliably matches
    // multiple real sections without depending on any one course/section
    // still existing a given semester -- read-only, publicly published
    // schedule data, not tied to any student's own enrollment.
    let classified = p.line("HIST").await?;
    assert!(
        matches!(&classified.screen, TuiScreen::CourseResults(_)),
        "expected CourseResults, got {:?}",
        classified.screen
    );
    assert!(
        classified.can_continue,
        "CourseResults should report can_continue"
    );

    // "Enter to continue" -- confirms the keystroke is accepted rather
    // than left dangling.
    let classified = p.continue_screen().await?;
    assert!(
        matches!(
            &classified.screen,
            TuiScreen::CourseResults(_) | TuiScreen::Menu(_)
        ),
        "expected to still be on a recognized screen after continuing, got {:?}",
        classified.screen
    );

    p.close().await;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network -- opt in with `cargo test --test production -- --ignored`"]
async fn course_search_rejects_nonexistent_course() -> anyhow::Result<()> {
    let mut p = connect_as_shared_account().await?;
    open_course_search(&mut p).await?;

    // Not a real subject prefix -- exercises the "invalid subject"
    // rejection without querying (let alone touching) anything real. A
    // real-but-made-up catalog number (e.g. "HIST9999") turned out *not*
    // to trigger this: confirmed live, the search only ever looks at the
    // subject part ("Puede indicar solo MATERIA"), landing on
    // `HorarioSeccion` to narrow down among every real HIST section
    // instead of rejecting anything.
    let message = notice(p.line("ZZZZ").await?)?.to_uppercase();
    assert!(
        message.contains("MATERIA INCORRECTA"),
        "expected an \"invalid subject\" notice, got: {message}"
    );

    // This rejection is *not* one `or_err` promotes to an `Err` -- the
    // search prompt is still live underneath it (see `screens/mod.rs`'s
    // classification-priority doc comment), so exit out via the trait
    // rather than leaving the session sitting on it.
    p.exit().await.context("failed to exit the search prompt")?;

    p.close().await;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network -- opt in with `cargo test --test production -- --ignored`"]
async fn exits_menu_despliegue_back_to_main_menu() -> anyhow::Result<()> {
    let mut p = connect_as_shared_account().await?;

    // "0. Finalizar" -- MenuDespliegue's own exit key, confirmed live (see
    // `RumadScreen::exit`'s doc comment).
    p.run(&[
        Step::Select("5"),
        Step::Expect("MenuDespliegue", |c| is_menu(c, MenuKind::MenuDespliegue)),
        Step::Exit,
        Step::Expect("to be back at MainMenu", |c| is_menu(c, MenuKind::MainMenu)),
    ])
    .await?;

    p.close().await;
    Ok(())
}

#[tokio::test]
#[ignore = "hits the real production RUMAD system over the network, AND needs a real student's own SSH credentials -- opt in with `cargo test --test production -- --ignored`, with RUMAD_TEST_SSH_USER/RUMAD_TEST_SSH_PASSWORD set"]
async fn reaches_login_screen_with_real_account() -> anyhow::Result<()> {
    let (username, password) = match (
        std::env::var("RUMAD_TEST_SSH_USER"),
        std::env::var("RUMAD_TEST_SSH_PASSWORD"),
    ) {
        (Ok(u), Ok(p)) => (u, p),
        _ => {
            // No credentials to work with -- pass trivially rather than
            // fail, this test only makes sense when someone deliberately
            // opts into supplying their own real account.
            eprintln!("skipping: set RUMAD_TEST_SSH_USER/RUMAD_TEST_SSH_PASSWORD to run this test");
            return Ok(());
        }
    };

    let session = TuiSession::connect(TuiConfig {
        username,
        password,
        ..Default::default()
    })
    .await
    .context("failed to connect with the provided real account")?;
    let mut p = Puppet::new(session, SETTLE_TIMEOUT).await?;

    match &p.select("2").await?.screen {
        TuiScreen::Login(login) => {
            assert_eq!(login.fields.len(), 4, "expected Login's 4 fixed fields")
        }
        other => anyhow::bail!("expected the Login screen, got {other:?}"),
    }

    // Deliberately never calls `LoginScreen::login` -- this only confirms
    // the page is reachable and classifies correctly, not a real login
    // attempt. Back out the same way every other screen does.
    p.exit().await.context("failed to exit Login")?;

    p.close().await;
    Ok(())
}
