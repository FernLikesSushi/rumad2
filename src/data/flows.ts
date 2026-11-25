import { createSignal } from "solid-js";
import { Puppet } from "./puppet";
import { credentials, forgetCredentials } from "./credentials";
import { showToast } from "./toast";
import { TransientError, type ClassifiedScreen } from "./tui";
import * as Menu from "./screens/menu";
import * as Login from "./screens/login";
import type { Term } from "./screens/menu";

// The launcher's shortcuts: each one drives the session from wherever it is
// back to MainMenu, then through the menus to one destination screen, which
// the session view then renders as usual. Term prompts are answered with the
// launcher's chosen term, and Login with the saved credentials if there are
// any; without them the flow stops on Login for the student to fill in.

export type FlowKind = "curriculum" | "registration" | "courseSearch" | "matriculate";
export const FLOWS: FlowKind[] = ["curriculum", "registration", "courseSearch", "matriculate"];

// "launcher": the shortcut buttons. "screen": the current TuiScreen, as
// rendered before the launcher existed ("advanced mode").
export type SessionView = "launcher" | "screen";
export const [sessionView, setSessionView] = createSignal<SessionView>("launcher");

export const [term, setTerm] = createSignal<Term>("FirstSemester");

// The flow currently running, if any.
const [runningFlow, setRunningFlow] = createSignal<FlowKind | null>(null);
export { runningFlow };

// Term or Login prompts a flow may answer before it reaches its destination.
const MAX_PROMPTS = 4;

// App-lifetime, like `data/tui.ts`'s own event listener: a flow shouldn't
// lose its screen updates because the component that started it unmounted.
const puppet = new Puppet();

type Opener = (p: Puppet, main: Menu.Menu) => Promise<ClassifiedScreen>;

// MainMenu -> the first screen past the menus, for each flow.
const OPENERS: Record<FlowKind, Opener> = {
  curriculum: async (p, main) => {
    await Menu.openMoreInfo(p, main);
    return Menu.openCurriculum(p, await p.current("Menu", "MENU DESPLIEGUE"));
  },
  registration: async (p, main) => {
    await Menu.openMoreInfo(p, main);
    return Menu.openRegistrationInfo(p, await p.current("Menu", "MENU DESPLIEGUE"));
  },
  courseSearch: async (p, main) => {
    await Menu.openMoreInfo(p, main);
    return Menu.openCourseSearch(p, await p.current("Menu", "MENU DESPLIEGUE"));
  },
  matriculate: (p, main) => Menu.openRegistration(p, main),
};

// Runs `flow`. Shows the session view once it lands; a failure stays on the
// launcher with a toast, except rejected credentials, which leave the
// student on the Login form to try again.
export async function runFlow(flow: FlowKind) {
  if (runningFlow()) return;
  setRunningFlow(flow);
  try {
    await puppet.script(async () => {
      await puppet.refresh();
      const main = await Menu.toMainMenu(puppet);
      await answerPrompts(await OPENERS[flow](puppet, main), term());
    });
    setSessionView("screen");
  } catch (e) {
    if (e instanceof Login.CredentialsRejected) {
      forgetCredentials();
      setSessionView("screen");
    }
    showToast(e instanceof Error ? e.message : String(e));
  } finally {
    setRunningFlow(null);
  }
}

// Answers term prompts and Login until some other screen shows.
async function answerPrompts(start: ClassifiedScreen, chosen: Term): Promise<ClassifiedScreen> {
  let s = start;
  for (let i = 0; i < MAX_PROMPTS; i++) {
    const screen = s.screen;
    if (screen.kind === "Menu" && (screen.menu === "SelectPeriod" || screen.menu === "HorarioSemester")) {
      s = await Menu.chooseTerm(puppet, screen, chosen);
      continue;
    }
    if (screen.kind === "Login") {
      const creds = credentials();
      if (!creds) return s;
      s = await Login.login(puppet, screen, creds);
      continue;
    }
    return s;
  }
  throw new TransientError(`still on ${s.screen.kind} after ${MAX_PROMPTS} prompts`);
}
