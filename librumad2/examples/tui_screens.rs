//! Drives the TUI screen API directly, without `Puppet`: connect a
//! `TuiSession`, classify its raw screen, dispatch input through the
//! screen's `RumadScreen` impl, and settle before re-classifying.
//!
//!   cargo run -p librumad2 --example tui_screens
//!
//! Read-only: opens MenuDespliegue, lists its options, then exits back.

use std::time::Duration;

use anyhow::Context;
use librumad2::screens::{self, ClassifiedScreen, TuiScreen};
use librumad2::ssh::session::{TuiConfig, TuiSession};

/// Waits out "Programa en Proceso"; `settle_until_ready` itself never times out.
async fn settle(session: &mut TuiSession) -> anyhow::Result<ClassifiedScreen> {
    tokio::time::timeout(
        Duration::from_secs(120),
        screens::settle_until_ready(session),
    )
    .await
    .context("timed out waiting for the remote to finish processing")?
}

fn print_screen(label: &str, c: &ClassifiedScreen) {
    println!("== {label}");
    match &c.screen {
        TuiScreen::Menu(menu) => {
            println!("{:?} menu:", menu.menu);
            for option in &menu.options {
                println!("  {} = {}", option.key, option.label);
            }
        }
        other => println!("{other:?}"),
    }
    if let Some(dialog) = &c.dialog {
        println!("dialog: {dialog:?}");
    }
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    // `TuiConfig::default()` is the shared account; override fields as needed.
    let mut session = TuiSession::connect(TuiConfig::default()).await?;

    // `classify` turns raw VT100 text into a typed screen. Settle first in
    // case the remote is still drawing.
    let main_menu = settle(&mut session).await?;
    print_screen("main menu", &main_menu);

    // Input goes through the current screen's `RumadScreen` impl, which knows
    // that screen's keys (e.g. which exit key it uses).
    main_menu
        .as_rumad_screen()
        .context("main menu is not interactive")?
        .select(&mut session, "5")
        .await?;
    let despliegue = settle(&mut session).await?;
    print_screen("after selecting 5", &despliegue);

    despliegue
        .as_rumad_screen()
        .context("MenuDespliegue is not interactive")?
        .exit(&mut session)
        .await?;
    print_screen("after exit", &settle(&mut session).await?);

    // The raw text is always available too.
    println!("== raw screen\n{}", session.screen_text());

    session.close().await;
    Ok(())
}
