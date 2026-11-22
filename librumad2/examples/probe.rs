//! Live probe: runs a scripted sequence of actions and prints each screen.
//! Args: `s:<key>` select, `l:<text>` line, `c` continue, `x` exit.

use librumad2::config;
use librumad2::screens::{self, Dialog};
use librumad2::ssh::session::TuiSession;

async fn settle(session: &mut TuiSession) -> screens::ClassifiedScreen {
    let mut classified = screens::classify(&session.screen_text());
    for _ in 0..20 {
        if !matches!(classified.dialog, Some(Dialog::Processing)) {
            break;
        }
        session.refresh().await.unwrap();
        classified = screens::classify(&session.screen_text());
    }
    classified
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let mut session = TuiSession::connect(
        (config::DEFAULT_HOST, config::SSH_PORT),
        config::DEFAULT_USERNAME,
        config::DEFAULT_PASSWORD,
        80,
        24,
    )
    .await?;
    let mut classified = settle(&mut session).await;
    for step in std::env::args().skip(1) {
        let screen = classified.screen.as_rumad_screen().expect("not interactive");
        match step.split_once(':') {
            Some(("s", key)) => screen.select(&mut session, key).await?,
            Some(("l", text)) => screen.line(&mut session, text).await?,
            _ if step == "c" => screen.continue_screen(&mut session).await?,
            _ if step == "x" => screen.exit(&mut session).await?,
            _ => anyhow::bail!("bad step {step}"),
        }
        classified = settle(&mut session).await;
        println!("===== after {step}: {:?} / {:?}", kind(&classified.screen), classified.dialog.as_ref().map(|d| format!("{d:?}").chars().take(120).collect::<String>()));
        println!("{}", session.screen_text());
    }
    session.close().await;
    Ok(())
}

fn kind(screen: &screens::TuiScreen) -> String {
    format!("{screen:?}").chars().take(60).collect()
}
