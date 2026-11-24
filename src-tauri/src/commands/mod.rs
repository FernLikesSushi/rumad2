use tauri::{AppHandle, Emitter, Manager};
use tauri::async_runtime::JoinHandle;
use tokio::sync::Mutex;

mod exec;

// `pub`, not a `pub use` re-export: `#[tauri::command]` expands to hidden
// sibling items alongside `login`/`send` that `generate_handler!` needs to
// find at their actual path -- a re-export only carries the function name,
// not those macro-generated companions.
pub mod interact;
pub mod login;

use exec::{act, finish, log_invoked, log_screen, spawn_screen_watcher, stamp, ScreenUpdate, SCREEN_CHANGED_EVENT};
pub use exec::ScreenSeq;

use librumad2::config;
use librumad2::screens::{self, ClassifiedScreen, TuiScreen};
use librumad2::ssh::session::{TuiConfig, TuiSession};

/// Holds the one live TUI session for this app instance, if connected.
/// `tokio::sync::Mutex`, not `std::sync::Mutex` -- `act`/`spawn_screen_watcher`
/// hold the lock across `.await` points (the SSH calls themselves), and a
/// std mutex guard held across an await can stall other tasks on the same
/// worker thread rather than just yielding.
#[derive(Default)]
pub struct AppState {
    pub session: Mutex<Option<TuiSession>>,
    /// The running `spawn_screen_watcher` task for `session`, if any. Only
    /// held briefly (never across an await), so a std mutex is fine here.
    watcher: std::sync::Mutex<Option<JoinHandle<()>>>,
}

impl AppState {
    /// Stops the current watcher, if any. Aborting is safe even mid-tick:
    /// dropping its session guard just releases the lock.
    fn stop_watcher(&self) {
        if let Some(watcher) = self.watcher.lock().unwrap().take() {
            watcher.abort();
        }
    }

    fn set_watcher(&self, watcher: JoinHandle<()>) {
        if let Some(old) = self.watcher.lock().unwrap().replace(watcher) {
            old.abort();
        }
    }
}

/// Connect over SSH and return the first screen. `username`/`password`
/// default to the shared demo account (see `config`) when omitted, which
/// only ever renders `MENU PRINCIPAL` -- a real student's own credentials
/// are required to reach account-specific screens.
#[tauri::command]
pub async fn connect(
    app: AppHandle,
    username: Option<String>,
    password: Option<String>,
) -> Result<ScreenUpdate, String> {
    log_invoked(&format!(
        "connect(username={:?}, password={})",
        username,
        if password.is_some() {
            "<redacted>"
        } else {
            "None"
        }
    ));
    let username = username.unwrap_or_else(|| config::DEFAULT_USERNAME.to_string());
    let password = password.unwrap_or_else(|| config::DEFAULT_PASSWORD.to_string());

    let session = TuiSession::connect(TuiConfig {
        username,
        password,
        ..Default::default()
    })
    .await
    .map_err(|e| e.to_string())?;
    let raw = session.screen_text();
    log_screen(&raw);
    let result = screens::classify(&raw);

    // Reconnecting replaces any live session: stop its watcher first so it
    // can't keep polling the new one, then log the old one out below.
    let state = app.state::<AppState>();
    state.stop_watcher();
    let mut guard = state.session.lock().await;
    let old = guard.replace(session);
    let result = finish(&mut guard, result);
    let update = result.as_ref().ok().map(|r| stamp(&app, r.clone()));
    let live = guard.is_some();
    drop(guard);

    // Even if the first screen is an `or_err` rejection, the session is
    // live and its async redraws still need watching.
    if live {
        state.set_watcher(spawn_screen_watcher(app.clone()));
    }
    if let Some(old) = old {
        old.close().await;
    }
    result.map(|_| update.expect("stamped above when Ok"))
}

/// Re-read the current screen without sending any input, e.g. to poll for
/// a redraw that's still settling.
#[tauri::command]
pub async fn get_screen(app: AppHandle) -> Result<ScreenUpdate, String> {
    log_invoked("get_screen()");
    act(app, async |session| session.refresh().await).await
}

/// Whether a TUI session is currently live -- the frontend uses this to
/// decide where a "go back to the app" link should point (`/` vs
/// `/session`) without tracking connection state itself; `AppState` is the
/// real source of truth for that, not anything the frontend derives on its
/// own from e.g. the current route.
#[tauri::command]
pub async fn is_connected(app: AppHandle) -> Result<bool, String> {
    log_invoked("is_connected()");
    let state = app.state::<AppState>();
    let guard = state.session.lock().await;
    Ok(guard.is_some())
}

/// Fires a light haptic tap -- purely a native-feel nicety (same "no
/// `tauri.conf.json` knob for this, reach into UIKit directly"
/// situation `lib.rs`'s `enable_native_bounce` documents), so a no-op
/// everywhere but iOS. Called only from `data/tui.ts`'s `send`/
/// `connect`/`login`/`disconnect` -- the handful of frontend functions
/// that actually do something to the remote session -- not from every
/// `.btn` press, the way a real iOS app reserves haptics for meaningful
/// actions rather than every tap (nav/settings/close chrome included).
/// Deliberately not `async`/`spawn_blocking` like every other command
/// in this file despite the rule against sync commands doing I/O
/// (`CLAUDE.md`) -- this isn't I/O, it schedules a UIKit call onto the
/// main thread (`UIImpactFeedbackGenerator` requires it) and returns
/// immediately without blocking on that.
#[tauri::command]
pub fn haptic_light(_app: AppHandle) {
    #[cfg(target_os = "ios")]
    {
        let _ = _app.run_on_main_thread(|| {
            use objc2::rc::Retained;
            use objc2::runtime::AnyObject;
            use objc2::{class, msg_send};

            // SAFETY: `UIImpactFeedbackGenerator` is a plain Foundation
            // object -- `alloc]/initWithStyle:` follows the normal
            // Cocoa "owns a +1 reference" convention, handed to
            // `Retained::from_raw` so it's released on drop instead of
            // leaking one generator per tap. Style `0` is
            // `UIImpactFeedbackStyleLight`.
            unsafe {
                let cls = class!(UIImpactFeedbackGenerator);
                let generator: *mut AnyObject = msg_send![cls, alloc];
                let generator: *mut AnyObject = msg_send![generator, initWithStyle: 0isize];
                let Some(generator) = Retained::from_raw(generator) else {
                    return;
                };
                let _: () = msg_send![&*generator, prepare];
                let _: () = msg_send![&*generator, impactOccurred];
            }
        });
    }
}

/// `UINotificationFeedbackType`'s raw values, in order.
#[derive(serde::Deserialize, Clone, Copy)]
#[serde(rename_all = "lowercase")]
pub enum NotifyHaptic {
    Success = 0,
    Warning = 1,
    Error = 2,
}

/// Success/warning/error haptic for an action's outcome. iOS only, same
/// rationale as `haptic_light`.
#[tauri::command]
pub fn haptic_notify(_app: AppHandle, kind: NotifyHaptic) {
    #[cfg(target_os = "ios")]
    {
        let _ = _app.run_on_main_thread(move || {
            use objc2::rc::Retained;
            use objc2::runtime::AnyObject;
            use objc2::{class, msg_send};

            // SAFETY: same +1-reference `alloc]/init` pattern as `haptic_light`.
            unsafe {
                let cls = class!(UINotificationFeedbackGenerator);
                let generator: *mut AnyObject = msg_send![cls, alloc];
                let generator: *mut AnyObject = msg_send![generator, init];
                let Some(generator) = Retained::from_raw(generator) else {
                    return;
                };
                let _: () = msg_send![&*generator, prepare];
                let _: () = msg_send![&*generator, notificationOccurred: kind as isize];
            }
        });
    }
    #[cfg(not(target_os = "ios"))]
    let _ = kind;
}

/// Log out of the remote menu and drop the session. Emits
/// `SCREEN_CHANGED_EVENT` itself (`spawn_screen_watcher` only sees the
/// channel it's polling go away, not this) so the frontend's one
/// `screen-changed` listener is the single place that reacts to a session
/// ending, regardless of whether that was this explicit logout or the
/// backend's own EOF detection.
#[tauri::command]
pub async fn disconnect(app: AppHandle) -> Result<(), String> {
    log_invoked("disconnect()");
    let state = app.state::<AppState>();
    state.stop_watcher();
    let mut guard = state.session.lock().await;
    if let Some(session) = guard.take() {
        session.close().await;
    }
    let update = stamp(&app, ClassifiedScreen {
        screen: TuiScreen::Disconnected,
        dialog: None,
        can_exit: false,
        can_continue: false,
    });
    drop(guard);

    let _ = app.emit(SCREEN_CHANGED_EVENT, &update);
    Ok(())
}
