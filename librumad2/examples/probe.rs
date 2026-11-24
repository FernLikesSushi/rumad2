//! Live probe: runs a scripted sequence of actions and prints each screen.
//! Args: `s:<key>` select, `l:<text>` line, `c` continue, `x` exit.

use std::time::Duration;

use librumad2::puppet::{Puppet, Step};
use librumad2::screens;

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let steps = args
        .iter()
        .map(|arg| match arg.split_once(':') {
            Some(("s", key)) => Ok(Step::Select(key)),
            Some(("l", text)) => Ok(Step::Line(text)),
            _ if arg == "c" => Ok(Step::Continue),
            _ if arg == "x" => Ok(Step::Exit),
            _ => anyhow::bail!("bad step {arg}"),
        })
        .collect::<anyhow::Result<Vec<_>>>()?;

    let mut p = Puppet::connect(Duration::from_secs(120)).await?;
    for (arg, step) in args.iter().zip(steps) {
        let classified = p.step(step).await?;
        println!(
            "===== after {arg}: {:?} / {:?}",
            kind(&classified.screen),
            classified
                .dialog
                .as_ref()
                .map(|d| format!("{d:?}").chars().take(120).collect::<String>())
        );
        println!("{}", p.session().screen_text());
    }
    p.close().await;
    Ok(())
}

fn kind(screen: &screens::TuiScreen) -> String {
    format!("{screen:?}").chars().take(60).collect()
}
