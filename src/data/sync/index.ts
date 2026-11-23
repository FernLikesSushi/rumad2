// Profile sync entry point. To add a service (e.g. Google Drive on
// Android), write a `SyncBackend` (see `engine.ts`) and add its factory
// here; the first one available on this device is used.

import { runSync, SyncBackend } from "./engine";
import { icloudBackend } from "./icloud";

const backends: (() => Promise<SyncBackend | null>)[] = [icloudBackend];

export async function startProfileSync() {
  for (const create of backends) {
    const backend = await create();
    if (backend) return runSync(backend);
  }
}
