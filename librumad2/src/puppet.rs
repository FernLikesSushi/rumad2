//! `Puppet`: scripted driving of a live session for tools and tests. Each
//! action dispatches through the current screen's `RumadScreen` impl, then
//! waits (bounded) for the result to settle and keeps it as the new screen.

use std::time::Duration;

use anyhow::{bail, Context, Result};

use crate::screens::{self, ClassifiedScreen};
use crate::ssh::session::TuiSession;

/// A session plus its most recently settled screen.
pub struct Puppet {
    session: TuiSession,
    screen: ClassifiedScreen,
    settle_timeout: Duration,
}

/// One step of a [`Puppet::run`] sequence.
#[derive(Clone, Copy, Debug)]
pub enum Step<'a> {
    Select(&'a str),
    Line(&'a str),
    Continue,
    Exit,
    /// Sends nothing; fails the sequence unless the current screen matches.
    Expect(&'a str, fn(&ClassifiedScreen) -> bool),
}

impl Puppet {
    /// Connects to the default host with the shared account at 80x24.
    pub async fn connect(settle_timeout: Duration) -> Result<Self> {
        let session = TuiSession::connect(Default::default()).await?;
        Self::new(session, settle_timeout).await
    }

    /// Wraps an existing session, settling its current screen first.
    pub async fn new(mut session: TuiSession, settle_timeout: Duration) -> Result<Self> {
        let screen = settle(&mut session, settle_timeout).await?;
        Ok(Self {
            session,
            screen,
            settle_timeout,
        })
    }

    pub fn screen(&self) -> &ClassifiedScreen {
        &self.screen
    }

    pub fn session(&self) -> &TuiSession {
        &self.session
    }

    pub async fn select(&mut self, key: &str) -> Result<&ClassifiedScreen> {
        self.step(Step::Select(key)).await
    }

    pub async fn line(&mut self, text: &str) -> Result<&ClassifiedScreen> {
        self.step(Step::Line(text)).await
    }

    pub async fn continue_screen(&mut self) -> Result<&ClassifiedScreen> {
        self.step(Step::Continue).await
    }

    pub async fn exit(&mut self) -> Result<&ClassifiedScreen> {
        self.step(Step::Exit).await
    }

    /// Re-reads the screen without sending anything.
    pub async fn refresh(&mut self) -> Result<&ClassifiedScreen> {
        self.session.refresh().await?;
        self.resettle().await
    }

    /// Fails with `what` and the current screen unless `pred` holds.
    pub fn expect(&self, what: &str, pred: impl FnOnce(&ClassifiedScreen) -> bool) -> Result<()> {
        if !pred(&self.screen) {
            bail!("expected {what}, got {:?}", self.screen.screen);
        }
        Ok(())
    }

    /// Runs `steps` in order, stopping at the first failure.
    pub async fn run(&mut self, steps: &[Step<'_>]) -> Result<&ClassifiedScreen> {
        for (i, step) in steps.iter().enumerate() {
            self.step(*step)
                .await
                .with_context(|| format!("step {} ({step:?})", i + 1))?;
        }
        Ok(&self.screen)
    }

    pub async fn close(self) {
        self.session.close().await;
    }

    /// Performs one step and returns the screen it leaves.
    pub async fn step(&mut self, step: Step<'_>) -> Result<&ClassifiedScreen> {
        if let Step::Expect(what, pred) = step {
            self.expect(what, pred)?;
            return Ok(&self.screen);
        }

        let screen = self
            .screen
            .as_rumad_screen()
            .context("screen is not interactive")?;
        let session = &mut self.session;
        match step {
            Step::Select(key) => screen.select(session, key).await?,
            Step::Line(text) => screen.line(session, text).await?,
            Step::Continue => screen.continue_screen(session).await?,
            Step::Exit => screen.exit(session).await?,
            Step::Expect(..) => unreachable!("handled above"),
        }
        self.resettle().await
    }

    
    async fn resettle(&mut self) -> Result<&ClassifiedScreen> {
        self.screen = settle(&mut self.session, self.settle_timeout).await?;
        Ok(&self.screen)
    }
}

async fn settle(session: &mut TuiSession, timeout: Duration) -> Result<ClassifiedScreen> {
    tokio::time::timeout(timeout, screens::settle_until_ready(session))
        .await
        .context("timed out waiting for the remote to finish processing")?
}
