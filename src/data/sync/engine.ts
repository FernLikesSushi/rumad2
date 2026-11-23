// Service-agnostic sync for `classEditor.ts`'s profiles. A service (iCloud,
// later Google Drive, ...) only implements `SyncBackend`: it stores
// name -> JSON strings and reports when they changed elsewhere. Everything
// else happens here:
// - On start and on every remote change, `pull` re-reads the whole remote
//   copy and merges it with `reconcile`. Profile data is small, so reading
//   all of it is simpler than tracking individual changes.
// - On a local edit, `push` uploads only the profiles that differ from the
//   last synced snapshot, plus removals.
// `classEditor.ts`'s `localStorage` copy stays the one the app reads (see the
// comment there), so offline, or with no sync service, nothing changes.

import { createEffect, createRoot } from "solid-js";
import {
  ClassProfile,
  classEditorState,
  replaceProfiles,
} from "../classEditor";
import { showToast } from "../toast";
import { t } from "../../i18n";

// "reset": the remote copy may be unrelated to what this device last synced
// (first download, account switch), so nothing missing from it counts as a
// deletion.
export type SyncEvent = "changed" | "reset" | "quotaExceeded";

export interface SyncBackend {
  id: string; // namespaces this device's sync bookkeeping in localStorage
  list(): Promise<Record<string, string>>;
  put(name: string, json: string): Promise<void>;
  remove(name: string): Promise<void>;
  subscribe(onEvent: (event: SyncEvent) => void): Promise<void>;
}

type Profiles = Record<string, ClassProfile>;
// name -> `serializeProfile` JSON, as last agreed with the remote. Strings
// rather than objects so "did this change?" is a plain string comparison.
type Snapshot = Record<string, string>;

// Three-way merge of local profiles with the remote copy, using `last` (the
// snapshot both sides agreed on) to tell who changed what. When both sides
// changed a profile, the remote one keeps the name and the local one is kept
// as "Name (2)". Pure, so it's testable on its own.
export function reconcile(
  local: Profiles,
  remote: Snapshot,
  last: Snapshot | null,
) {
  const profiles: Profiles = { ...local };
  const conflicts: [name: string, copy: string][] = [];

  for (const [name, json] of Object.entries(remote)) {
    const mine = local[name] && serializeProfile(local[name]);
    if (mine === json) continue;
    const theirs: ClassProfile = JSON.parse(json);
    if (mine === undefined || mine === last?.[name]) {
      profiles[name] = theirs; // new remotely, or only the remote changed
    } else if (json !== last?.[name]) {
      let n = 2;
      while (`${name} (${n})` in profiles || `${name} (${n})` in remote) n++;
      profiles[`${name} (${n})`] = local[name];
      profiles[name] = theirs;
      conflicts.push([name, `${name} (${n})`]);
    } // else only the local copy changed: `push` uploads it
  }
  for (const name of Object.keys(local)) {
    if (!(name in remote) && last?.[name] !== undefined) delete profiles[name]; // deleted elsewhere
  }
  return { profiles, conflicts };
}

export async function runSync(backend: SyncBackend) {
  // `synced` is the base of the three-way merge: what this device and the
  // remote last agreed on. It's saved in `localStorage` because it has to
  // survive restarts. Without it, every difference after a restart looks like
  // a conflict, and "deleted on another device" can't be told apart from
  // "created here while offline". It lives on the device, not the remote,
  // because each device has its own last-agreed state. Keyed by
  // `backend.id` so switching services never merges against another
  // service's base. Duplicating the profiles here costs a few KB.
  //
  // `null` (nothing saved yet, or after a "reset") means there's no base, so
  // `reconcile` treats nothing as deleted. That's the safe default:
  // worst case a profile deleted elsewhere comes back, never the reverse.
  const storageKey = `rumad-sync-${backend.id}`;
  let synced: Snapshot | null = null;
  try {
    synced = JSON.parse(localStorage.getItem(storageKey) ?? "null");
  } catch {}
  // A failed save (storage full or blocked) only means the next launch merges
  // against an older base: at worst an extra "Name (2)" copy, or a profile
  // deleted elsewhere coming back, but never a lost profile. So it's
  // ignored rather than surfaced.
  const save = () => {
    try {
      localStorage.setItem(storageKey, JSON.stringify(synced));
    } catch {}
  };

  // Pulls and pushes run one at a time, so a pull never sees a half-done push.
  let queue = Promise.resolve();
  const enqueue = (task: () => Promise<void>) =>
    (queue = queue
      .then(task)
      .catch((err) => console.error(`[sync:${backend.id}]`, err)));

  // Reads state when it runs, not when it's queued, so a push queued behind
  // a pull never uploads pre-merge profiles.
  async function push(profiles = classEditorState().profiles) {
    const done = (synced ??= {});
    const ops = Object.entries(profiles)
      .map(([name, p]) => [name, serializeProfile(p)] as const)
      .filter(([name, json]) => done[name] !== json)
      .map(([name, json]) =>
        backend.put(name, json).then(() => void (done[name] = json)),
      );
    for (const name of Object.keys(done)) {
      if (!(name in profiles))
        ops.push(backend.remove(name).then(() => void delete done[name]));
    }
    await Promise.allSettled(ops); // failures stay out of `synced` and retry next push
    save();
  }

  async function pull() {
    const remote = await backend.list();
    const { profiles, conflicts } = reconcile(
      classEditorState().profiles,
      remote,
      synced,
    );
    replaceProfiles(profiles);
    synced = remote;
    conflicts.forEach(([name, copy]) =>
      showToast(t().syncConflictCopy(name, copy)),
    );
    // Passed in because Solid applies `replaceProfiles` on its next flush.
    await push(profiles); // uploads local-only and locally newer profiles
  }

  await backend.subscribe((event) => {
    if (event === "quotaExceeded") return showToast(t().syncQuotaExceeded);
    enqueue(async () => {
      if (event === "reset") synced = null;
      await pull();
    });
  });
  enqueue(pull);
  createRoot(() => createEffect(classEditorState, () => void enqueue(() => push())));
}

// A profile's stable JSON form: object keys sorted, so equal profiles
// always serialize identically (sync compares these strings).
export function serializeProfile(profile: ClassProfile): string {
  return JSON.stringify(profile, (_key, v) =>
    v && typeof v === "object" && !Array.isArray(v)
      ? Object.fromEntries(
          Object.entries(v).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0)),
        )
      : v,
  );
}
