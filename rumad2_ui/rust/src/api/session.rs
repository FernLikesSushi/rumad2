//! A live RUMAD session for the Flutter app. Every screen the session sees
//! goes out on [`RumadSession::screens`], in order; commands only report
//! whether they worked. Sharing the stream and tracking pending commands are
//! left to the Dart side.

use std::sync::{Arc, Mutex as StdMutex, Weak};
use std::time::Duration;

use flutter_rust_bridge::frb;
use librumad2::config;
use librumad2::flows::{self, CredentialsRejected};
use librumad2::puppet::{Puppet, Step};
use librumad2::screens::{ClassifiedScreen, TuiScreen};
use librumad2::ssh::session::{TuiConfig, TuiSession};
use tokio::sync::Mutex;
use tokio::task::JoinHandle;

use crate::api::mirror_types::{Credentials, Flow, OperationProgress, Term, Transaction};
use crate::frb_generated::StreamSink;

/// A connected session. Commands run one at a time; a second call waits for
/// the first.
#[frb(opaque)]
pub struct RumadSession {
    inner: Arc<Inner>,
}

impl RumadSession {
    /// Connects and settles the first screen.
    pub async fn connect(options: ConnectOptions) -> Result<RumadSession, SessionError> {
        // Open SSH; missing credentials fall back to the shared account.
        let session = TuiSession::connect(TuiConfig {
            username: options
                .username
                .unwrap_or_else(|| config::DEFAULT_USERNAME.to_string()),
            password: options
                .password
                .unwrap_or_else(|| config::DEFAULT_PASSWORD.to_string()),
            ..Default::default()
        })
        .await?;
        // Wait out any "Programa en Proceso" so the first screen is real.
        let timeout = Duration::from_secs(options.settle_timeout_secs.into());
        let mut puppet = Puppet::new(session, timeout).await?;

        // Every screen the puppet records goes to the outbox from here on,
        // starting with the current one.
        let out = Arc::new(StdMutex::new(Outbox::default()));
        let observer_out = out.clone();
        puppet.observe(Box::new(move |screen| send(&observer_out, screen)));

        let inner = Arc::new(Inner {
            puppet: Mutex::new(Some(puppet)),
            out,
            watcher: StdMutex::new(None),
        });
        // The watcher only holds a `Weak`, so dropping the session stops it.
        let watcher = tokio::spawn(watch(Arc::downgrade(&inner)));
        *inner.watcher.lock().unwrap() = Some(watcher);
        Ok(RumadSession { inner })
    }

    /// Every screen from now on, starting with the current one; ends after
    /// `Disconnected`. Listen once and share it on the Dart side: calling
    /// this again replaces the earlier stream.
    pub fn screens(&self, sink: StreamSink<ClassifiedScreen>) {
        let mut out = self.inner.out.lock().unwrap();
        // Start the new stream from the screen already showing.
        if let Some(latest) = &out.latest {
            let _ = sink.add(latest.clone());
            // Already ended: leave the stream with just `Disconnected`.
            if latest.screen == TuiScreen::Disconnected {
                return;
            }
        }
        out.sink = Some(sink);
    }

    /// Picks a numbered or lettered option (no Enter).
    pub async fn select(&self, key: String) -> Result<(), SessionError> {
        self.step(Step::Select(&key)).await
    }

    /// Submits a line of free text.
    pub async fn line(&self, text: String) -> Result<(), SessionError> {
        self.step(Step::Line(&text)).await
    }

    /// Advances a paged or "press Enter" screen.
    pub async fn continue_screen(&self) -> Result<(), SessionError> {
        self.step(Step::Continue).await
    }

    /// Goes back, the way the current screen exits.
    pub async fn exit(&self) -> Result<(), SessionError> {
        self.step(Step::Exit).await
    }

    /// Re-reads the screen without sending anything.
    pub async fn refresh(&self) -> Result<(), SessionError> {
        self.run(async |p| p.refresh().await.map(drop)).await
    }

    /// Fills in the `Login` form. A rejected login fails with
    /// [`SessionError::CredentialsRejected`].
    pub async fn login(&self, credentials: Credentials) -> Result<(), SessionError> {
        self.run(async |p| flows::login(p, &credentials).await)
            .await
    }

    /// Drives the session from wherever it is to `flow`'s destination,
    /// answering term prompts with `term` and `Login` with `credentials`.
    /// Without either it stops on that prompt. Holds the session for the
    /// whole flow, so nothing else interleaves with its steps.
    pub async fn run_flow(
        &self,
        flow: Flow,
        term: Option<Term>,
        credentials: Option<Credentials>,
    ) -> Result<(), SessionError> {
        self.run(async |p| {
            flows::run(p, flow, term, credentials.as_ref())
                .await
                .map(drop)
        })
        .await
    }

    /// Opens Matricula and runs every profile transaction, pushing each
    /// status change to `on_progress` as it happens; the stream ends when
    /// the last operation resolves, or right after a final
    /// [`TransactionEvent::Failed`]. `allow_section_changes` lets adds of
    /// courses enrolled in another section go through as section changes;
    /// otherwise those operations are reported `SectionConflict` untouched.
    pub async fn run_transactions(
        &self,
        operations: Vec<Transaction>,
        term: Term,
        credentials: Credentials,
        allow_section_changes: bool,
        on_progress: StreamSink<TransactionEvent>,
    ) {
        let outcome = self
            .run(async |p| {
                librumad2::transactions::run(
                    p,
                    &operations,
                    term,
                    &credentials,
                    allow_section_changes,
                    |item| {
                        // A dropped Dart receiver just stops the feed; the batch
                        // itself does not depend on the stream.
                        let _ = on_progress.add(TransactionEvent::Progress {
                            update: item.clone(),
                        });
                    },
                )
                .await
                .map(drop)
            })
            .await;
        // The generated Dart awaits only the stream, never this call's own
        // `Err`, so a failure -- e.g. the term never leaving `SelectPeriod`
        // -- travels as the stream's last event instead.
        if let Err(error) = outcome {
            let _ = on_progress.add(TransactionEvent::Failed { error });
        }
    }

    /// Logs out and closes the connection; the stream then sends
    /// `Disconnected` and ends.
    pub async fn close(&self) {
        // Take the puppet so later commands see `NotConnected`.
        let puppet = self.inner.puppet.lock().await.take();
        if let Some(puppet) = puppet {
            // Exit the remote menu, then disconnect.
            puppet.close().await;
        }
        self.end();
    }
}

/// How to connect. Leave both fields `None` for the shared student account.
pub struct ConnectOptions {
    pub username: Option<String>,
    pub password: Option<String>,
    /// How long to wait out "Programa en Proceso" before failing a step.
    pub settle_timeout_secs: u32,
}

impl Default for ConnectOptions {
    fn default() -> Self {
        Self {
            username: None,
            password: None,
            settle_timeout_secs: 120,
        }
    }
}

/// Why a command failed. Thrown on the Dart side.
/// One message on [`RumadSession::run_transactions`]'s stream.
#[derive(Debug)]
pub enum TransactionEvent {
    /// A step's latest status.
    Progress { update: OperationProgress },
    /// The batch ended without finishing, as the stream's final event.
    /// A session error travels this way because the generated Dart side
    /// awaits the stream only -- an `Err` from the call itself would go
    /// nowhere but an unhandled rejection.
    Failed { error: SessionError },
}

#[derive(Debug)]
pub enum SessionError {
    /// The session has ended.
    NotConnected,
    /// The remote said the service is down right now ("... no esta
    /// disponible ...").
    Unavailable(String),
    /// The remote rejected the `Login` details. Never retried automatically.
    CredentialsRejected(String),
    /// Anything else: a network error, a timeout, or a screen that didn't
    /// allow the action.
    Failed(String),
}

impl From<anyhow::Error> for SessionError {
    fn from(e: anyhow::Error) -> Self {
        match e.downcast_ref::<CredentialsRejected>() {
            Some(CredentialsRejected(message)) => Self::CredentialsRejected(message.clone()),
            None => Self::Failed(format!("{e:#}")),
        }
    }
}

// Internals below; `#[frb(ignore)]` keeps codegen from exposing them.

impl RumadSession {
    #[frb(ignore)]
    async fn step(&self, step: Step<'_>) -> Result<(), SessionError> {
        self.run(async |p| p.step(step).await.map(drop)).await
    }

    /// Runs `action` on the puppet, then checks whether the session ended or
    /// the remote reported the service as down.
    #[frb(ignore)]
    async fn run<T>(
        &self,
        action: impl AsyncFnOnce(&mut Puppet) -> anyhow::Result<T>,
    ) -> Result<T, SessionError> {
        // Held for the whole action, so the watcher and other commands wait.
        let mut guard = self.inner.puppet.lock().await;
        let puppet = guard.as_mut().ok_or(SessionError::NotConnected)?;
        let result = action(puppet).await;

        // The channel closed during the action: drop the dead session. The
        // action itself may still have succeeded (e.g. exiting the main menu).
        if puppet.is_closed() {
            *guard = None;
            drop(guard);
            self.end();
            return result.map_err(Into::into);
        }
        let value = result?;

        // The action worked, but the remote may say the service is down.
        puppet
            .screen()
            .clone()
            .or_err()
            .map(drop)
            .map_err(SessionError::Unavailable)?;
        Ok(value)
    }

    /// Stops the watcher and sends `Disconnected` unless the puppet already did.
    #[frb(ignore)]
    fn end(&self) {
        // Nothing left to poll.
        if let Some(watcher) = self.inner.watcher.lock().unwrap().take() {
            watcher.abort();
        }
        send_disconnected(&self.inner.out);
    }
}

#[frb(ignore)]
struct Inner {
    /// `None` once the session has ended.
    puppet: Mutex<Option<Puppet>>,
    out: Arc<StdMutex<Outbox>>,
    watcher: StdMutex<Option<JoinHandle<()>>>,
}

/// Where screens go. Keeps the latest one so the stream can start from it.
#[frb(ignore)]
#[derive(Default)]
struct Outbox {
    latest: Option<ClassifiedScreen>,
    /// `None` before `screens` is called and after `Disconnected` is sent.
    sink: Option<StreamSink<ClassifiedScreen>>,
}

/// Sends `screen` to the stream, if any, and remembers it as the latest.
#[frb(ignore)]
fn send(out: &StdMutex<Outbox>, screen: &ClassifiedScreen) {
    let mut out = out.lock().unwrap();
    // Remembered for a stream that starts later.
    out.latest = Some(screen.clone());
    // A failed add means Dart stopped listening; nothing to do about it.
    if let Some(sink) = &out.sink {
        let _ = sink.add(screen.clone());
    }
    // Dropping the sink closes the Dart stream.
    if screen.screen == TuiScreen::Disconnected {
        out.sink = None;
    }
}

/// Sends `Disconnected` unless it was already the last screen sent.
#[frb(ignore)]
fn send_disconnected(out: &StdMutex<Outbox>) {
    let done = out
        .lock()
        .unwrap()
        .latest
        .as_ref()
        .is_some_and(|s| s.screen == TuiScreen::Disconnected);
    if !done {
        send(out, &ClassifiedScreen::disconnected());
    }
}

/// How often the watcher reads output nobody asked for, like the remote's
/// redraw after "Programa en Proceso".
const POLL_INTERVAL: Duration = Duration::from_millis(200);

/// Sends redraws that arrive between commands. Stops once the session ends
/// or the Dart side drops its `RumadSession`.
#[frb(ignore)]
async fn watch(inner: Weak<Inner>) {
    loop {
        tokio::time::sleep(POLL_INTERVAL).await;
        // The Dart side dropped its `RumadSession`.
        let Some(inner) = inner.upgrade() else {
            return;
        };
        // Waits while a command runs; that command sends its own screens.
        let mut guard = inner.puppet.lock().await;
        // Closed, or ended by a command.
        let Some(puppet) = guard.as_mut() else {
            return;
        };
        // New output reaches the stream through the puppet's observer. A
        // read error or a closed channel ends the session.
        if puppet.poll().await.is_err() || puppet.is_closed() {
            *guard = None;
            drop(guard);
            send_disconnected(&inner.out);
            return;
        }
    }
}
