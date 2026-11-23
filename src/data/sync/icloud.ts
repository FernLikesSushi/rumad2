// iCloud key-value store backend (iOS/macOS), via `src-tauri/src/icloud.rs`.

import { invoke } from "@tauri-apps/api/core";
import { listen } from "@tauri-apps/api/event";
import { SyncBackend, SyncEvent } from "./engine";

// Mirrors `icloud.rs`'s `ChangeReason`.
const EVENTS: Record<string, SyncEvent> = {
  server: "changed",
  initialSync: "reset",
  accountChange: "reset",
  quotaViolation: "quotaExceeded",
};

// `null` when unavailable: not iOS/macOS, or a build without the entitlement.
export async function icloudBackend(): Promise<SyncBackend | null> {
  const available = await invoke<boolean>("icloud_available").catch(() => false);
  if (!available) return null;
  return {
    id: "icloud",
    list: () => invoke("icloud_list_profiles"),
    put: (name, json) => invoke("icloud_put_profile", { name, json }),
    remove: (name) => invoke("icloud_remove_profile", { name }),
    subscribe: async (onEvent) => {
      await listen<string>("icloud-profiles-changed", ({ payload }) => onEvent(EVENTS[payload] ?? "changed"));
    },
  };
}
