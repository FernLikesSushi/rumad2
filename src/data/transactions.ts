import { createSignal, type Accessor } from "solid-js";
import type { Course } from "./classEditor";
import { credentials, forgetCredentials, type Credentials } from "./credentials";
import { loadUsername, password } from "./username";
import { expectScreen, noticeOf, RejectedError, TransientError, type ScheduleCourse } from "./tui";
import type { Puppet } from "./puppet";
import * as Menu from "./screens/menu";
import * as Login from "./screens/login";
import * as Matricula from "./screens/matricula";
import type { Term } from "./screens/menu";

// Runs a list of Matricula transactions (add, drop, section change) end to
// end: MainMenu -> "Seleccion de Secciones" -> term -> Login -> Matricula,
// then one transaction per operation. The per-screen steps live in
// `data/screens/`; this file owns the run: ordering, progress, and retries.
//
// Safe to retry from scratch: each attempt logs in again and checks the
// Matricula list first, so operations already in effect are skipped rather
// than repeated. Connection problems reconnect and retry with backoff;
// rejections from the remote (bad credentials, a full section) never do.

export { TERMS, type Term } from "./screens/menu";

// `section`: the one to add or change to, or, for a drop, the one enrolled in.
export type Operation = { kind: Matricula.TransactionKind; courseCode: string; section: string };

export type OperationStatus = "pending" | "running" | "done" | "skipped" | "failed";
export type OperationProgress = { op: Operation; status: OperationStatus; message?: string };

export type RunState =
  | { kind: "idle" }
  | { kind: "running"; attempt: number }
  | { kind: "retrying"; attempt: number; reason: string }
  | { kind: "done" }
  | { kind: "cancelled" }
  | { kind: "failed"; reason: string; credentialsRejected?: boolean };

export const MAX_ATTEMPTS = 3;
const RETRY_DELAY_MS = 5_000;

class Cancelled extends Error {}

// One runner per owner (e.g. `ClassPreview`), driving the session through
// that owner's puppet. Progress lives here, so it outlasts the dialog showing it.
export class TransactionRunner {
  readonly progress: Accessor<OperationProgress[]>;
  readonly state: Accessor<RunState>;
  private readonly setProgress: (v: OperationProgress[]) => void;
  private readonly setState: (v: RunState) => void;
  private cancelRequested = false;

  constructor(private readonly p: Puppet) {
    [this.progress, this.setProgress] = createSignal<OperationProgress[]>([]);
    [this.state, this.setState] = createSignal<RunState>({ kind: "idle" });
  }

  running() {
    const k = this.state().kind;
    return k === "running" || k === "retrying";
  }

  // Stops before the next operation; the one in progress finishes.
  cancel() {
    this.cancelRequested = true;
  }

  // Adds every course in a class profile.
  enrollAll(courses: Course[], term: Term) {
    return this.run(
      courses.map((c) => ({ kind: "add", courseCode: c.courseCode, section: c.section })),
      term,
    );
  }

  async run(ops: Operation[], term: Term): Promise<void> {
    const creds = credentials();
    if (!creds || this.running() || ops.length === 0) return;

    this.cancelRequested = false;
    // Tracked locally too: Solid stages signal writes, so `progress()` can lag.
    const items: OperationProgress[] = ops.map((op) => ({ op, status: "pending" }));
    const update = (i: number, patch: Partial<OperationProgress>) => {
      items[i] = { ...items[i], ...patch };
      this.setProgress([...items]);
    };
    // Whatever was mid-transaction gets re-checked against the list next time.
    const requeueRunning = () =>
      items.forEach((item, i) => item.status === "running" && update(i, { status: "pending" }));
    this.setProgress([...items]);

    // Each section-prompt reset follows an operation marked failed, so more
    // than one per operation means something is badly off.
    let resets = 0;
    try {
      await this.p.script(async () => {
        for (let attempt = 1; ; attempt++) {
          this.setState({ kind: "running", attempt });
          try {
            await this.runSession(creds, term, items, update);
            return;
          } catch (e) {
            if (e instanceof Matricula.StuckOnSectionPrompt) {
              if (++resets > items.length) throw e;
              // Not the connection's fault: start over without using up an attempt.
              attempt--;
              requeueRunning();
              await this.p.connect(loadUsername(), password());
              continue;
            }
            if (!(e instanceof TransientError) || attempt >= MAX_ATTEMPTS) throw e;
            requeueRunning();
            this.setState({ kind: "retrying", attempt, reason: e.message });
            await sleep(RETRY_DELAY_MS * attempt);
            this.checkCancelled();
            // A failed reconnect surfaces on the next attempt's first step.
            await this.p.connect(loadUsername(), password()).catch(() => {});
          }
        }
      });
      this.setState({ kind: "done" });
    } catch (e) {
      requeueRunning();
      if (e instanceof Cancelled) this.setState({ kind: "cancelled" });
      else if (e instanceof Login.CredentialsRejected) {
        forgetCredentials();
        this.setState({ kind: "failed", reason: e.message, credentialsRejected: true });
      } else this.setState({ kind: "failed", reason: e instanceof Error ? e.message : String(e) });
    }
  }

  // One attempt: log in to Matricula, then run each operation still pending.
  private async runSession(
    creds: Credentials,
    term: Term,
    items: OperationProgress[],
    update: (i: number, patch: Partial<OperationProgress>) => void,
  ) {
    const p = this.p;
    await this.openMatricula(creds, term);

    for (let i = 0; i < items.length; i++) {
      if (items[i].status !== "pending") continue;
      this.checkCancelled();
      const { op } = items[i];

      const before = await Matricula.toActions(p);
      if (isInEffect(before, op)) {
        update(i, { status: "skipped" });
        continue;
      }
      if (op.kind !== "add" && !before.some((c) => Matricula.sameCourse(c.course, op.courseCode))) {
        update(i, { status: "failed", message: `not enrolled in ${op.courseCode}` });
        continue;
      }

      update(i, { status: "running" });
      const mark = p.noticeMark();
      let failure: string | undefined;
      try {
        await this.transact(op);
      } catch (e) {
        if (!(e instanceof RejectedError)) throw e;
        failure = e.message;
      }
      const seen = p.noticesSince(mark);
      const lastNotice = seen[seen.length - 1];

      // A failed pick can land back on the section prompt.
      if (Matricula.isSectionPrompt(p.screen())) {
        update(i, { status: "failed", message: failure ?? lastNotice });
        throw new Matricula.StuckOnSectionPrompt();
      }
      const after = await Matricula.toActions(p);
      if (failure === undefined && (seen.some(Matricula.isSuccessNotice) || isInEffect(after, op))) {
        update(i, { status: "done" });
      } else {
        update(i, { status: "failed", message: failure ?? lastNotice });
      }
    }
    await Matricula.toActions(p);
  }

  // Connects if needed, then MainMenu -> "Seleccion de Secciones" -> term ->
  // Login -> Matricula.
  private async openMatricula(creds: Credentials, term: Term) {
    const p = this.p;
    // Reads the session's current screen; not connected means connect first.
    await p.refresh().catch(() => p.connect(loadUsername(), password()));

    await Menu.openRegistration(p, await Menu.toMainMenu(p));
    await Menu.chooseTerm(p, await p.current("Menu", "the term prompt"), term);
    await Login.login(p, await p.current("Login"), creds);
    await p.current("Matricula");
  }

  // One transaction: action, course code, then the section if asked for.
  private async transact(op: Operation) {
    const p = this.p;
    await Matricula.start(p, await p.current("Matricula"), op.kind);
    const s = await Matricula.enterCourse(p, await p.current("Matricula"), op.courseCode);
    if (!Matricula.isSectionPrompt(s)) {
      // A drop may finish here. Otherwise the code was rejected.
      if (op.kind === "drop") return;
      throw new RejectedError(noticeOf(s) ?? `${op.courseCode} wasn't accepted`);
    }
    await Matricula.chooseSection(p, expectScreen(s, "Matricula"), op.section);
  }

  private checkCancelled() {
    if (this.cancelRequested) throw new Cancelled();
  }
}

// Whether the Matricula list already reflects `op`.
function isInEffect(listed: ScheduleCourse[], op: Operation): boolean {
  const entry = listed.find((c) => Matricula.sameCourse(c.course, op.courseCode));
  if (op.kind === "drop") return entry === undefined;
  return entry?.section === op.section;
}

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
