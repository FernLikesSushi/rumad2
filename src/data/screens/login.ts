import { noticeOf, RejectedError, type ScreenOf } from "../tui";
import type { Credentials } from "../credentials";
import type { Puppet } from "../puppet";

// Scripted steps on the `Login` screen, mirroring `LoginScreen::login`.

// The remote rejected the login details. Never retried: resending wrong
// details risks locking the student out.
export class CredentialsRejected extends Error {}

// Fills in the form and returns the screen after it (Matricula, normally).
export async function login(p: Puppet, _screen: ScreenOf<"Login">, creds: Credentials) {
  let s;
  try {
    s = await p.login(creds);
  } catch (e) {
    if (e instanceof RejectedError) throw new CredentialsRejected(e.message);
    throw e;
  }
  // A wrong login redisplays the form instead of erroring.
  if (s.screen.kind === "Login") throw new CredentialsRejected(noticeOf(s) ?? "login details were rejected");
  return s;
}
