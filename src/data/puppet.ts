import { onCleanup } from "solid-js";
import { listen, type UnlistenFn } from "@tauri-apps/api/event";
import {
  blocking,
  expectScreen,
  RejectedError,
  scripting,
  setScripting,
  showResult,
  TransientError,
  type Action,
  type ClassifiedScreen,
  type ScreenOf,
  type SendAction,
  type TuiScreen,
} from "./tui";
import type { Credentials } from "./credentials";
import { runAction } from "../screens/api";

// Scripted driving of the live session from the frontend, the counterpart of
// `librumad2::puppet::Puppet`: each step sends one command, then waits
// (bounded) until the remote is done processing before the next. The
// per-screen steps built on it live in `data/screens/`. A component makes one
// with `createPuppet()`, which disposes it when the component unmounts.

// How long to wait out "Programa en Proceso" or a self-clearing notice.
const SETTLE_MS = 120_000;

export class Puppet {
  // Every notice seen since this puppet was created, in order. Self-clearing
  // notices (like "transaccion procesada") are gone by the time a step
  // returns, so callers read them from here: `noticeMark()` before a step,
  // `noticesSince(mark)` after it.
  private readonly notices: string[] = [];
  // The newest screen this puppet has seen, from its own commands' results
  // and the backend's `screen-changed` pushes. Undefined until the first
  // command, and after the session ends.
  private latest: ClassifiedScreen | undefined;
  // Resolves the pending `waitReady` when a new screen arrives.
  private wake: (() => void) | undefined;
  private readonly unlisten: Promise<UnlistenFn>;

  constructor(private readonly settleMs = SETTLE_MS) {
    // Screens the remote redraws on its own (after "Programa en Proceso")
    // only arrive as this event.
    this.unlisten = listen<ClassifiedScreen>("screen-changed", (event) => this.observe(event.payload));
  }

  // Stops listening. The puppet shouldn't be used afterward.
  dispose() {
    void this.unlisten.then((unlisten) => unlisten());
  }

  // The newest screen seen, if any.
  screen(): ClassifiedScreen | undefined {
    return this.latest;
  }

  // Runs `fn` with `scripting` set, so manual input stays blocked while the
  // steps inside it run. One script at a time.
  async script<T>(fn: () => Promise<T>): Promise<T> {
    if (scripting()) throw new Error("another script is driving the session");
    setScripting(true);
    try {
      return await fn();
    } finally {
      setScripting(false);
    }
  }

  // Waits until the current screen accepts input, and returns it.
  async waitReady(): Promise<ClassifiedScreen> {
    const deadline = Date.now() + this.settleMs;
    for (;;) {
      const s = this.latest;
      if (!s || s.screen.kind === "Disconnected") throw new TransientError("session ended");
      if (!blocking(s)) return s;
      const left = deadline - Date.now();
      if (left <= 0) throw new TransientError("timed out waiting for the remote");
      await this.nextScreen(left);
    }
  }

  // The current screen once ready, narrowed to kind `K`: the starting point
  // for a `data/screens/` step, like `Puppet::act` picking the screen type.
  async current<K extends TuiScreen["kind"]>(kind: K, what: string = kind): Promise<ScreenOf<K>> {
    return expectScreen(await this.waitReady(), kind, what);
  }

  step(action: SendAction) {
    return this.run({ cmd: "send", args: { action } });
  }

  select(key: string) {
    return this.step({ kind: "Select", key });
  }

  line(text: string) {
    return this.step({ kind: "Line", text });
  }

  exit() {
    return this.step({ kind: "Exit" });
  }

  refresh() {
    return this.run({ cmd: "get_screen", args: {} });
  }

  connect(username?: string, password?: string) {
    return this.run({ cmd: "connect", args: { username: username || undefined, password: password || undefined } });
  }

  login(c: Credentials) {
    return this.run({ cmd: "login", args: { ...c } });
  }

  noticeMark() {
    return this.notices.length;
  }

  noticesSince(mark: number) {
    return this.notices.slice(mark);
  }

  // Sends `cmd`, then waits for the result to settle. A command error is
  // checked against a fresh read: still connected means the remote rejected it.
  private async run(cmd: Action): Promise<ClassifiedScreen> {
    const result = await this.send(cmd);
    if ("ended" in result) throw new TransientError("session ended");
    if ("err" in result) {
      const message = String(result.err);
      const fresh = await this.send({ cmd: "get_screen", args: {} });
      if (!("ok" in fresh) || fresh.ok.screen.kind === "Disconnected") throw new TransientError(message);
      await this.waitReady();
      throw new RejectedError(message);
    }
    return this.waitReady();
  }

  // One command: its result is shown in the session view and observed here.
  private async send(cmd: Action) {
    const result = await runAction(cmd);
    showResult(result);
    if ("ok" in result) this.observe(result.ok);
    if ("ended" in result) this.latest = undefined;
    return result;
  }

  // Keeps the newest screen by `seq` (a command's result and a pushed screen
  // can arrive out of order) and records any notice on it: self-clearing
  // ones are gone by the time a step returns.
  private observe(s: ClassifiedScreen) {
    if (this.latest && s.seq <= this.latest.seq) return;
    this.latest = s;
    if (s.dialog?.kind === "Notice") this.notices.push(s.dialog.message);
    this.wake?.();
  }

  // Resolves on the next newer screen, or after `ms`.
  private nextScreen(ms: number): Promise<void> {
    return new Promise((resolve) => {
      const done = () => {
        clearTimeout(timer);
        this.wake = undefined;
        resolve();
      };
      const timer = setTimeout(done, ms);
      this.wake = done;
    });
  }
}

// A puppet owned by the calling component, disposed when it unmounts.
export function createPuppet(settleMs?: number): Puppet {
  const p = new Puppet(settleMs);
  onCleanup(() => p.dispose());
  return p;
}
