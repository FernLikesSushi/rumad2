//! `Puppet`: scripted driving of a live session for tools and tests. Each
//! action dispatches through the current screen's `RumadScreen` impl and
//! keeps the resulting screen. [`Puppet::send`] returns as soon as the
//! action's own redraw lands, which may still be the remote's "Programa en
//! Proceso" ([`Dialog::Processing`]); [`Puppet::wait_ready`] then waits
//! (bounded) for the real result. [`Puppet::step`] and the per-action
//! methods do both.
//!
//! [`Puppet::act`] runs one of a screen's own intent-level methods
//! (`LoginScreen::login`, `MenuScreen::open_curriculum`, ...) after
//! checking the current screen is that type:
//!
//! ```no_run
//! # async fn demo(p: &mut librumad2::puppet::Puppet) -> anyhow::Result<()> {
//! use librumad2::screens::{CurriculumScreen, MenuScreen};
//!
//! p.act(async |m: &MenuScreen, s| m.open_more_info(s).await).await?;
//! p.act(async |m: &MenuScreen, s| m.open_curriculum(s).await).await?;
//! p.act(async |c: &CurriculumScreen, s| c.next_page(s).await).await?;
//! # Ok(())
//! # }
//! ```

use std::time::Duration;

use anyhow::{bail, Context, Result};

use crate::screens::{self, ClassifiedScreen, Dialog, Screen};
use crate::ssh::session::TuiSession;

/// Called with every screen a [`Puppet`] records, in order.
pub type ScreenObserver = Box<dyn FnMut(&ClassifiedScreen) + Send>;

/// A session plus its most recently settled screen.
pub struct Puppet {
    session: TuiSession,
    screen: ClassifiedScreen,
    settle_timeout: Duration,
    observer: Option<ScreenObserver>,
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
        let mut puppet = Self {
            session,
            screen,
            settle_timeout,
            observer: None,
        };
        let screen = puppet.screen.clone();
        puppet.record(screen);
        Ok(puppet)
    }

    pub fn screen(&self) -> &ClassifiedScreen {
        &self.screen
    }

    pub fn session(&self) -> &TuiSession {
        &self.session
    }

    /// Calls `observer` with the current screen, then with every screen
    /// recorded after it, including intermediate "Programa en Proceso" ones.
    /// Replaces any earlier observer.
    pub fn observe(&mut self, mut observer: ScreenObserver) {
        observer(&self.screen);
        self.observer = Some(observer);
    }

    /// Whether the SSH channel has closed; the screen is then `Disconnected`.
    pub fn is_closed(&self) -> bool {
        self.session.is_closed()
    }

    /// Reads whatever output has already arrived, without sending or
    /// waiting. Returns whether the screen changed, e.g. the remote's own
    /// redraw after "Programa en Proceso".
    pub async fn poll(&mut self) -> Result<bool> {
        let changed = self.session.drain_available().await?;
        if changed || self.session.is_closed() {
            self.record(screens::classify(&self.session.screen_text()));
        }
        Ok(changed)
    }

    /// Whether the current screen is the remote's "Programa en Proceso"
    /// marquee, i.e. the last action's result hasn't arrived yet.
    pub fn is_processing(&self) -> bool {
        matches!(self.screen.dialog, Some(Dialog::Processing))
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

    /// Performs one step, waits out any processing, and returns the
    /// screen it leaves.
    pub async fn step(&mut self, step: Step<'_>) -> Result<&ClassifiedScreen> {
        self.send(step).await?;
        self.wait_ready().await
    }

    /// Performs one step and returns the screen right after the action's own
    /// redraw, without waiting out processing: check [`Self::is_processing`]
    /// and call [`Self::wait_ready`] for the real result. Errors if the
    /// previous step is still processing, since the remote isn't reading
    /// input yet.
    pub async fn send(&mut self, step: Step<'_>) -> Result<&ClassifiedScreen> {
        if let Step::Expect(what, pred) = step {
            self.expect(what, pred)?;
            return Ok(&self.screen);
        }
        self.ensure_ready()?;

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
        self.record(screens::classify(&self.session.screen_text()));
        Ok(&self.screen)
    }

    /// Runs one of screen `S`'s own methods, waits out any processing, and
    /// returns the screen it leaves. Errors without sending anything if the
    /// current screen isn't an `S`.
    pub async fn act<S: Screen>(
        &mut self,
        action: impl AsyncFnOnce(&S, &mut TuiSession) -> Result<()>,
    ) -> Result<&ClassifiedScreen> {
        self.send_act(action).await?;
        self.wait_ready().await
    }

    /// [`Self::act`] without waiting out processing, like [`Self::send`].
    pub async fn send_act<S: Screen>(
        &mut self,
        action: impl AsyncFnOnce(&S, &mut TuiSession) -> Result<()>,
    ) -> Result<&ClassifiedScreen> {
        self.ensure_ready()?;
        let screen = S::from_screen(&self.screen.screen)
            .with_context(|| format!("expected {}, got {:?}", S::NAME, self.screen.screen))?;
        action(screen, &mut self.session).await?;
        self.record(screens::classify(&self.session.screen_text()));
        Ok(&self.screen)
    }

    /// The remote isn't reading input while it's still processing.
    fn ensure_ready(&self) -> Result<()> {
        if self.is_processing() {
            bail!("remote is still processing the previous step; call wait_ready first");
        }
        Ok(())
    }

    /// Waits (up to the settle timeout) until the remote is done
    /// processing, and returns the settled screen. Returns at once if
    /// nothing is processing.
    pub async fn wait_ready(&mut self) -> Result<&ClassifiedScreen> {
        self.resettle().await
    }

    async fn resettle(&mut self) -> Result<&ClassifiedScreen> {
        let screen = settle(&mut self.session, self.settle_timeout).await?;
        self.record(screen);
        Ok(&self.screen)
    }

    /// Stores `screen` as current (as `Disconnected` once the channel has
    /// closed) and passes it to the observer.
    fn record(&mut self, screen: ClassifiedScreen) {
        self.screen = if self.session.is_closed() {
            ClassifiedScreen::disconnected()
        } else {
            screen
        };
        if let Some(observer) = &mut self.observer {
            observer(&self.screen);
        }
        self.debug_dump();
    }

    /// Debug builds (a `flutter run` console, `cargo test` output): print
    /// the raw text of every recorded screen and its classification. The
    /// remote's exact output around a rejected action is what scraping
    /// bugs hinge on, and some of it escapes dialog detection entirely.
    #[cfg(debug_assertions)]
    fn debug_dump(&self) {
        eprintln!("\n┌── librumad2 screen ──────────────────────────");
        for line in self.session.screen_text().lines() {
            // The VT pads every column; collapse runs of spacing so the
            // text is what's readable.
            eprintln!("│{}", line.split_whitespace().collect::<Vec<_>>().join(" "));
        }
        eprintln!(
            "└── {:?} dialog={:?}",
            self.screen.screen, self.screen.dialog
        );
    }

    #[cfg(not(debug_assertions))]
    fn debug_dump(&self) {}
}

async fn settle(session: &mut TuiSession, timeout: Duration) -> Result<ClassifiedScreen> {
    tokio::time::timeout(timeout, screens::settle_until_ready(session))
        .await
        .context("timed out waiting for the remote to finish processing")?
}
