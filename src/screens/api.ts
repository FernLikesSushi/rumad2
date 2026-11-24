import { invoke } from "@tauri-apps/api/core";
import type { Action, ClassifiedScreen, Result, Send, TuiScreen } from "../data/tui";

// Runs one backend command and settles it as a value, never a throw:
// `{ok}` with the screen it led to, `{ended}` after `disconnect`, or `{err}`.
export function runAction(action: Action): Promise<Result> {
  const invoked =
    action.cmd === "disconnect"
      ? invoke("disconnect").then(() => null)
      : invoke<ClassifiedScreen>(action.cmd, action.args);
  return invoked.then(
    (ok): Result => (ok ? { ok } : { ended: true }),
    (err): Result => ({ err }),
  );
}

// Shared prop shape for every screen component that renders a specific
// `TuiScreen` variant (everything `TuiSession.tsx`'s `Switch`/`Match`
// dispatches to except `LoginScreen`/`DisconnectedScreen`, whose kinds
// carry no data) -- `screen` is narrowed to just that variant via `T`, so
// the component destructures its own fields off `props.screen` instead of
// the caller unpacking them into separate named props.
export type TuiScreenComponentProps<T extends TuiScreen["kind"]> = {
  screen: Extract<TuiScreen, { kind: T }>;
  busy: boolean;
  send: Send;
};
