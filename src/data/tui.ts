import { action, affects, createEffect, createMemo, createRoot, createSignal, isPending } from "solid-js";
import { listen } from "@tauri-apps/api/event";
import { runAction } from "../screens/api";
import { haptic, hapticNotify } from "../haptics";

// Wire-format types below: these mirror the Rust backend's serialized
// shapes one-to-one (`src-tauri/src/screens/`, `src-tauri/src/commands/`).

export type MenuOption = { key: string; label: string };
export type LoginField = { key: string; label: string; hint: string };
// One row of the student's schedule on the `Matricula` screen (the
// interactive course list itself -- no room/schedule/professor data,
// see `CourseSection`/`ConfirmedCourse` below for those).
export type ScheduleCourse = { slot: string; course: string; section: string; credits: string; status: string };
export type MatriculaMode =
  | { kind: "Actions"; options: MenuOption[] }
  | { kind: "Bajas" }
  | { kind: "Altas" }
  | { kind: "Cambio" }
  // The section step after a course code: pick an open one (a Select, no Enter).
  | { kind: "Section"; course: string; sections: PanelSection[] };
// Mirrors Rust's `PanelSection`. `open` is always true until the remote's
// closed marker is known.
export type PanelSection = { section: string; open: boolean };

export type Meeting = { day: number; startMinutes: number; endMinutes: number };

// One open section of a course, from `CourseResults` (`MENU DESPLIEGUE`'s
// "Horario de cursos disponibles en Matricula" search): a read-only
// lookup across every section of one course code, distinct from the
// student's own schedule (`ScheduleCourse`/`ConfirmedCourse`).
export type CourseSection = {
  section: string;
  room: string;
  schedule: string;
  credits: number;
  professor: string;
  capacity: number;
  used: number;
  available: number;
  meetings: Meeting[];
};

// One enrolled course from `ConfirmedSchedule` -- `Matricula`'s own
// `[CONFIRMADA]` report shown after actually confirming a schedule, with
// section/credits/room/meeting data `ScheduleCourse` doesn't carry.
export type ConfirmedCourse = {
  course: string;
  section: string;
  credits: number;
  room: string;
  professor: string;
  meetings: Meeting[];
};

export type ScheduleRow = { period: string; days: string[] };

// Mirrors Rust's `MenuKind`/`SearchKind`
export type MenuKind = "MainMenu" | "MenuDespliegue" | "SelectPeriod" | "HorarioSemester";
export type SearchKind = "HorarioCurso" | "HorarioSeccion";

// Mirrors Rust's `screens/curriculum.rs` (MENU DESPLIEGUE -> "Curriculo").
export type CourseStatus =
  | { kind: "Graded"; section: string; grade: string; honorPoints: number; term: string }
  | { kind: "Enrolled"; section: string }
  | { kind: "Pending" }
  | { kind: "Note"; text: string };
export type CurriculumCourse = { category: string; course: string; credits: number; status: CourseStatus };
export type PendingCourse = { category: string; course: string; credits: number };
export type SummaryIndex = { credits: number; honorPoints: number; gpa: number };
export type CurriculumSummary = {
  credits: { curriculum: number; approved: number; remaining: number; enrolled: number };
  indices: { major: SummaryIndex; graduation: SummaryIndex; general: SummaryIndex };
};
export type CurriculumPage =
  | { page: "Year"; year: string; first: CurriculumCourse[]; second: CurriculumCourse[] }
  | { page: "NotUsed"; courses: CurriculumCourse[] }
  | { page: "NotTaken"; courses: PendingCourse[] }
  | ({ page: "Summary" } & CurriculumSummary);

export type TuiScreen =
  | { kind: "Menu"; menu: MenuKind; options: MenuOption[] }
  | { kind: "Login"; fields: LoginField[] }
  | { kind: "Matricula"; courses: ScheduleCourse[]; mode: MatriculaMode }
  | { kind: "CourseResults"; term: string; courseCode: string; courseTitle: string; sections: CourseSection[] }
  | { kind: "ConfirmedSchedule"; courses: ConfirmedCourse[] }
  | { kind: "WeeklySchedule"; days: string[]; rows: ScheduleRow[] }
  | { kind: "Search"; search: SearchKind }
  | { kind: "Curriculum"; page: CurriculumPage; options: MenuOption[] }
  | { kind: "Disconnected" }
  | { kind: "Unknown"; raw: string; options: MenuOption[] };

// One `TuiScreen` variant by kind, e.g. `ScreenOf<"Matricula">`.
export type ScreenOf<K extends TuiScreen["kind"]> = Extract<TuiScreen, { kind: K }>;

// Mirrors Rust's `Dialog` -- a message shown *alongside* whatever
// `TuiScreen` is currently rendering, never a screen replacement itself.
// See `ClassifiedScreen`.
// `inputRequired`: the remote waits for Enter rather than clearing the notice itself.
export type Dialog = { kind: "Notice"; message: string; raw: string; inputRequired: boolean } | { kind: "Processing" };

// Mirrors Rust's `ClassifiedScreen`: every command/event resolves to one
// of these, always a fresh `TuiScreen` plus an optional `Dialog` overlaid
// on top of it -- App.tsx renders `screen` directly (no more "keep
// showing the previous screen while a Notice is up" reducer trick the old
// design needed) and derives the notice/processing UI from `dialog`
// alongside it. `canExit` mirrors `RumadScreen::can_exit` -- whether the
// one shared exit control should render, instead of each screen component
// deciding that for itself.
// `seq` orders results across a command's response and `screen-changed`
// events, which can arrive out of order (see `ScreenUpdate`, commands/exec.rs).
export type ClassifiedScreen = { seq: number; screen: TuiScreen; dialog: Dialog | null; canExit: boolean; canContinue: boolean };

// Mirrors Rust's `SendAction` (`commands/interact.rs`) -- the backend
// re-classifies the current screen and dispatches through its own
// `RumadScreen` impl, so which of these is valid depends on what's
// currently showing.
export type SendAction =
  // Numbered/lettered menu options -- those screens read a single
  // keystroke with no Enter; see `RumadScreen`'s doc comment for the
  // live-verified failure mode of appending one anyway.
  | { kind: "Select"; key: string }
  // Free-text prompts that expect a terminated line (course-code search,
  // Bajas/Altas/Cambio's "abbreviation or FIN").
  | { kind: "Line"; text: string }
  // A dedicated back/leave keystroke that isn't one of the screen's
  // listed options (e.g. Login's PF4).
  | { kind: "Exit" }
  // "Enter to continue" on a read-only screen (CourseResults, WeeklySchedule).
  | { kind: "Continue" };

// Mirrors the Tauri commands in `src-tauri/src/commands/` one-for-one --
// the `cmd`/`args` shape `invoke()` expects. See `screens/api.ts`'s
// `runAction`, the only caller.
export type Action =
  | { cmd: "connect"; args: { username?: string; password?: string } }
  | { cmd: "send"; args: { action: SendAction } }
  | { cmd: "login"; args: { idNumber: string; accessCode: string; ssnLast4: string; birthDate: string } }
  | { cmd: "get_screen"; args: {} }
  | { cmd: "disconnect"; args: {} };

// Mirrors `commands::interact::send` (the backend's single generic entry
// point for `SendAction`) one-for-one: `TuiSession.tsx` owns the actual
// dispatch (there's only one `run` action to drive,
// below), but each screen component gets just this raw primitive and
// builds its own specific functions from it -- e.g. a `choose(key)`
// calling `send({kind:"Select",key})` -- exactly like each Rust screen
// struct's own `RumadScreen` impl decides what its `select`/`line`/`exit`
// methods actually do, rather than `commands/interact.rs` deciding that
// for them.
export type Send = (action: SendAction) => void;

// Module-level (not owned by any component) so session state survives
// navigating away from "/session" and back. The Rust backend's `AppState`
// is the source of truth; this caches its last response, written by the
// `run` action and by the backend-pushed `screen-changed` event.

// A settled command result. Errors are values, not throws, so a failed
// command keeps the previous screen and just surfaces a dialog.
export type Result = { ok: ClassifiedScreen } | { err: unknown } | { ended: true };

const [response, setResponse] = createSignal<Result | undefined>();

// True while a puppet script drives the session; blocks manual input.
export const [scripting, setScripting] = createSignal(false);

// True while `disconnect` is waiting on the backend.
const [disconnecting, setDisconnecting] = createSignal(false);

// Never disposed on purpose: app-lifetime state.
// Newest classified screen by `seq`: errors and stale late arrivals keep the previous one.
const current = createRoot(() =>
  createMemo<ClassifiedScreen | undefined>((prev) => {
    const r = response();
    return r && "ok" in r && (!prev || r.ok.seq > prev.seq) ? r.ok : prev;
  }),
);

// Every backend command goes through here. `affects` marks `response` pending
// (driving `busy`) until the command settles and its result commits.
const run = action(function* (cmd: Action) {
  affects(response);
  const result: Result = yield runAction(cmd);
  if ("err" in result) hapticNotify("error");
  else if (cmd.cmd === "login" && "ok" in result && result.ok.screen.kind !== "Login") hapticNotify("success");
  setResponse(result);
});

// One command at a time, for every caller (keyboard shortcuts aren't
// disabled the way buttons are). Returns whether the command was accepted.
function dispatch(cmd: Action): boolean {
  if (busy()) return false;
  void run(cmd);
  return true;
}

export function ensureStarted() {
  if (!connected()) dispatch({ cmd: "get_screen", args: {} });
}

export function connect(username?: string, password?: string) {
  if (dispatch({ cmd: "connect", args: { username: username || undefined, password: password || undefined } })) {
    haptic();
  }
}

export const screen = () => current()?.screen;
export const canExit = () => current()?.canExit ?? false;
export const canContinue = () => current()?.canContinue ?? false;
// A `Dialog` on the current screen blocks input: the remote discards keystrokes
// until it redraws (`screen-changed` clears it). Notices waiting on Enter don't,
// so the user can answer them (the backend sets `canContinue` for that).
export const dialogBlocking = () => {
  const s = current();
  return s !== undefined && blocking(s);
};
export const busy = () => isPending(() => response()) || dialogBlocking() || scripting() || disconnecting();
// Derived from `screen`, which `screen-changed` keeps in sync with the
// backend's real channel state (see `handle_scene_change` in commands/exec.rs).
export const connected = () => {
  const s = screen();
  return s !== undefined && s.kind !== "Disconnected";
};

// Runs `fn` once per settled result, in the caller's owner (a component).
// A stale screen (older `seq`, so `current` didn't take it) is skipped.
export function onResult(fn: (r: Result) => void) {
  createEffect(
    () => {
      const r = response();
      return r && "ok" in r && r.ok !== current() ? undefined : r;
    },
    (r) => {
      if (r) fn(r);
    },
  );
}

// Pushed for screens that redraw on their own (`Dialog::Processing`) and by
// `disconnect`. Attached once for the app's lifetime.
listen<ClassifiedScreen>("screen-changed", (event) => {
  setResponse({ ok: event.payload });
});

export const send: Send = (sendAction) => {
  if (dispatch({ cmd: "send", args: { action: sendAction } })) {
    haptic();
  }
};

export function exitScreen() {
  send({ kind: "Exit" });
}

export function continueScreen() {
  send({ kind: "Continue" });
}

export function login(idNumber: string, accessCode: string, ssnLast4: string, birthDate: string) {
  if (dispatch({ cmd: "login", args: { idNumber, accessCode, ssnLast4, birthDate } })) {
    haptic();
  }
}

// Shows a script's command result in the session view, as if the user had
// sent it (`data/puppet.ts` runs its commands itself, outside `run`).
export function showResult(result: Result) {
  setResponse(result);
}

// Just the backend call -- navigating back to "/" afterward is the
// caller's job (`TuiSession.tsx` has the router context this doesn't).
// Not gated on `busy`, so a stuck command or script can still be left, but
// it sets `busy` itself while it runs.
export async function disconnect() {
  if (disconnecting()) return;
  haptic();
  setDisconnecting(true);
  try {
    const result = await runAction({ cmd: "disconnect", args: {} });
    if ("err" in result) throw result.err;
  } finally {
    setDisconnecting(false);
  }
}

// --- for scripts (`data/puppet.ts`, `data/screens/`) ---------------------

// The remote answered and said no (a rejection notice, wrong credentials).
// Retrying the same input won't help.
export class RejectedError extends Error {}

// The connection or the remote misbehaved (closed, timed out). Worth
// reconnecting and trying again.
export class TransientError extends Error {}

// Notices that hold input until they clear on their own, and processing.
export function blocking(s: ClassifiedScreen): boolean {
  const d = s.dialog;
  return d !== null && !(d.kind === "Notice" && d.inputRequired);
}

// Narrows `s` to screen kind `K`, or fails naming what was expected.
export function expectScreen<K extends TuiScreen["kind"]>(s: ClassifiedScreen, kind: K, what: string = kind): ScreenOf<K> {
  if (s.screen.kind !== kind) throw new TransientError(`expected ${what}, got ${s.screen.kind}`);
  return s.screen as ScreenOf<K>;
}

// The text of a notice on `s`, if any.
export const noticeOf = (s: ClassifiedScreen) => (s.dialog?.kind === "Notice" ? s.dialog.message : undefined);
