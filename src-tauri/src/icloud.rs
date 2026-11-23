//! AI-GENERATED FILE: written by Claude (Anthropic), not by a human.
//! Review it with that in mind before changing or relying on it.
//!
//! iCloud backend for profile sync (`src/data/sync/icloud.ts`), on top of
//! `NSUbiquitousKeyValueStore`: Apple's small key-value store (1 MB total,
//! 1024 keys of at most 64 bytes) that iCloud syncs on its own. It's called
//! through `objc2`, so one implementation covers iOS and macOS. Other
//! platforms report it as unavailable.
//!
//! This is a dumb name -> JSON string store. The merge logic lives in the
//! frontend's `data/sync/engine.ts` so every sync service shares it. Each
//! profile gets its own key, because the store resolves conflicts per key
//! (last writer wins). The key is a hash of the profile name, since names
//! can exceed 64 bytes, and the name itself is kept inside the stored value.

use std::collections::HashMap;

use serde::{Deserialize, Serialize};
use tauri::AppHandle;

const KEY_PREFIX: &str = "profile.";

#[derive(Serialize, Deserialize)]
struct Entry {
    name: String,
    json: String,
}

/// FNV-1a 128: unlike `std`'s `DefaultHasher`, stable across devices and
/// Rust versions, which a key shared between devices needs.
fn key_for(name: &str) -> String {
    let hash = name.bytes().fold(0x6c62272e07bb014262b821756295c58d_u128, |h, b| {
        (h ^ b as u128).wrapping_mul(0x0000000001000000000000000000013b)
    });
    format!("{KEY_PREFIX}{hash:032x}")
}

async fn blocking<T: Send + 'static>(f: impl FnOnce() -> T + Send + 'static) -> Result<T, String> {
    tauri::async_runtime::spawn_blocking(f).await.map_err(|e| e.to_string())
}

/// False off iOS/macOS, or without the iCloud entitlement (unsigned builds).
#[tauri::command]
pub async fn icloud_available() -> Result<bool, String> {
    blocking(|| platform::entries().is_some()).await
}

/// Every stored profile, as name -> JSON.
#[tauri::command]
pub async fn icloud_list_profiles() -> Result<HashMap<String, String>, String> {
    blocking(|| {
        platform::entries()
            .unwrap_or_default()
            .into_iter()
            .filter(|(key, _)| key.starts_with(KEY_PREFIX))
            .filter_map(|(_, raw)| serde_json::from_str::<Entry>(&raw).ok())
            .map(|entry| (entry.name, entry.json))
            .collect()
    })
    .await
}

#[tauri::command]
pub async fn icloud_put_profile(name: String, json: String) -> Result<(), String> {
    let raw = serde_json::to_string(&Entry { name: name.clone(), json }).map_err(|e| e.to_string())?;
    blocking(move || platform::set(&key_for(&name), Some(&raw))).await
}

#[tauri::command]
pub async fn icloud_remove_profile(name: String) -> Result<(), String> {
    blocking(move || platform::set(&key_for(&name), None)).await
}

/// Forwards iCloud's "changed on another device" notification to the
/// frontend as `icloud-profiles-changed`, with the reason as payload. Call
/// once, from `setup`.
pub fn init(app: &AppHandle) {
    platform::observe(app.clone());
}

#[cfg(any(target_os = "ios", target_os = "macos"))]
mod platform {
    use std::ptr::NonNull;

    use block2::RcBlock;
    use objc2::rc::{autoreleasepool, Retained};
    use objc2::runtime::AnyObject;
    use objc2::{class, msg_send};
    use objc2_foundation::{
        NSDictionary, NSNotification, NSNotificationCenter, NSNumber, NSString, NSUbiquitousKeyValueStore,
        NSUbiquitousKeyValueStoreAccountChange, NSUbiquitousKeyValueStoreChangeReasonKey,
        NSUbiquitousKeyValueStoreDidChangeExternallyNotification, NSUbiquitousKeyValueStoreInitialSyncChange,
        NSUbiquitousKeyValueStoreQuotaViolationChange,
    };
    use tauri::{AppHandle, Emitter};

    type Dict = NSDictionary<NSString, AnyObject>;

    /// The store and its contents, or `None` when it's unusable. Without the
    /// entitlement `dictionaryRepresentation` returns nil, and
    /// `objc2-foundation`'s non-optional binding panics on that (seen in
    /// `store_without_entitlement_is_unavailable`), so both go through
    /// nullable `msg_send!`s.
    fn store() -> Option<(Retained<NSUbiquitousKeyValueStore>, Retained<Dict>)> {
        // SAFETY: zero-argument getters returning possibly-nil objects of
        // these types.
        unsafe {
            let store: Option<Retained<NSUbiquitousKeyValueStore>> =
                msg_send![class!(NSUbiquitousKeyValueStore), defaultStore];
            let store = store?;
            let dict: Option<Retained<Dict>> = msg_send![&*store, dictionaryRepresentation];
            Some((store, dict?))
        }
    }

    /// Every string value in the store, by key.
    pub fn entries() -> Option<Vec<(String, String)>> {
        autoreleasepool(|_| {
            let (store, dict) = store()?;
            Some(
                dict.allKeys()
                    .iter()
                    .filter_map(|key| Some((key.to_string(), store.stringForKey(&key)?.to_string())))
                    .collect(),
            )
        })
    }

    pub fn set(key: &str, value: Option<&str>) {
        autoreleasepool(|_| {
            let Some((store, _)) = store() else { return };
            let key = NSString::from_str(key);
            match value {
                Some(value) => store.setString_forKey(Some(&NSString::from_str(value)), &key),
                None => store.removeObjectForKey(&key),
            }
        })
    }

    /// Mirrors `NSUbiquitousKeyValueStoreChangeReasonKey`; names match
    /// `src/data/sync/icloud.ts`'s `EVENTS`.
    #[allow(non_upper_case_globals)]
    fn reason(notification: &NSNotification) -> &'static str {
        // SAFETY: read of Foundation's immutable global constant.
        let key: &AnyObject = unsafe { NSUbiquitousKeyValueStoreChangeReasonKey }.as_ref();
        let code = notification
            .userInfo()
            .and_then(|info| info.objectForKey(key))
            .and_then(|code| code.downcast::<NSNumber>().ok())
            .map(|code| code.integerValue());
        match code {
            Some(NSUbiquitousKeyValueStoreInitialSyncChange) => "initialSync",
            Some(NSUbiquitousKeyValueStoreAccountChange) => "accountChange",
            Some(NSUbiquitousKeyValueStoreQuotaViolationChange) => "quotaViolation",
            _ => "server",
        }
    }

    pub fn observe(app: AppHandle) {
        autoreleasepool(|_| {
            let Some((store, _)) = store() else {
                println!("[icloud] key-value store unavailable (no entitlement?), profile sync off");
                return;
            };
            let block = RcBlock::new(move |notification: NonNull<NSNotification>| {
                // SAFETY: Foundation passes a live notification for the call.
                let reason = reason(unsafe { notification.as_ref() });
                let _ = app.emit("icloud-profiles-changed", reason);
            });
            // SAFETY: Foundation's own notification name. A `None` queue runs
            // the block on the posting thread, fine for `emit` (thread-safe).
            let observer = unsafe {
                NSNotificationCenter::defaultCenter().addObserverForName_object_queue_usingBlock(
                    Some(NSUbiquitousKeyValueStoreDidChangeExternallyNotification),
                    None,
                    None,
                    &block,
                )
            };
            std::mem::forget(observer); // observes for the app's lifetime
            store.synchronize(); // Apple: call once at launch to start the first download
        })
    }
}

#[cfg(not(any(target_os = "ios", target_os = "macos")))]
mod platform {
    pub fn entries() -> Option<Vec<(String, String)>> {
        None
    }
    pub fn set(_key: &str, _value: Option<&str>) {}
    pub fn observe(_app: tauri::AppHandle) {}
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn keys_are_stable_and_fit_64_bytes() {
        assert_eq!(key_for(""), "profile.6c62272e07bb014262b821756295c58d"); // FNV offset basis
        assert_eq!(key_for("A"), key_for("A"));
        assert_ne!(key_for("A"), key_for("B"));
        assert!(key_for(&"Plan de matrícula larguísimo ".repeat(20)).len() <= 64);
    }

    /// An unsigned test binary has no iCloud entitlement, like an unsigned
    /// dev build: the store must report unavailable instead of crashing.
    #[cfg(target_os = "macos")]
    #[test]
    fn store_without_entitlement_is_unavailable() {
        assert!(platform::entries().is_none());
        platform::set(&key_for("__test__"), Some("{}"));
    }
}
