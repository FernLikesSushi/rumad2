import {
  expectScreen,
  RejectedError,
  TransientError,
  type ClassifiedScreen,
  type ScheduleCourse,
  type ScreenOf,
} from "../tui";
import type { Puppet } from "../puppet";

// Scripted steps on the `Matricula` screen, mirroring `MatriculaScreen`'s
// methods in `librumad2/src/screens/matricula.rs`. A transaction (add, drop,
// section change) is `start`, then `enterCourse`, then `chooseSection` if the
// section prompt follows; success shows a "transaccion procesada" notice.

type Matricula = ScreenOf<"Matricula">;

export type TransactionKind = "add" | "drop" | "change";

// The Actions prompt's key ("A=Alta B=Baja C=Cambio") and the prompt it opens.
const ACTION = {
  add: { key: "A", mode: "Altas" },
  drop: { key: "B", mode: "Bajas" },
  change: { key: "C", mode: "Cambio" },
} as const;

// Exits allowed while backing out to the Actions prompt.
const MAX_EXITS = 8;

// The section prompt has no known way out (its CAN key isn't recorded), so
// a caller that lands on it after a failed pick has to reconnect.
export class StuckOnSectionPrompt extends Error {
  constructor() {
    super("stuck on the section prompt");
  }
}

// Actions -> the [Altas]/[Bajas]/[Cambio] course prompt.
export async function start(p: Puppet, m: Matricula, kind: TransactionKind) {
  const { key, mode } = ACTION[kind];
  if (m.mode.kind !== "Actions") throw new TransientError(`not on Matricula's actions (on ${m.mode.kind})`);
  if (!m.mode.options.some((o) => o.key === key)) throw new TransientError(`Matricula has no ${key} action`);
  const s = await p.select(key);
  const next = expectScreen(s, "Matricula");
  if (next.mode.kind !== mode) throw new TransientError(`expected the [${mode}] prompt, got ${next.mode.kind}`);
  return s;
}

// On the course prompt: submits the course code, e.g. "QUIM3001L".
export function enterCourse(p: Puppet, m: Matricula, code: string) {
  if (m.mode.kind === "Actions" || m.mode.kind === "Section") {
    throw new TransientError(`not on a course prompt (on ${m.mode.kind})`);
  }
  return p.line(courseInput(code));
}

// On the section prompt: picks `section`. Nothing is typed if it's closed
// or not listed.
export function chooseSection(p: Puppet, m: Matricula, section: string) {
  if (m.mode.kind !== "Section") throw new TransientError(`not on the section prompt (on ${m.mode.kind})`);
  const { sections } = m.mode;
  const listed = sections.find((s) => s.section === section);
  if (!listed) {
    const all = sections.map((s) => s.section).join(", ") || "none";
    throw new RejectedError(`section ${section} isn't listed (listed: ${all})`);
  }
  if (!listed.open) throw new RejectedError(`section ${section} is closed`);
  return p.select(section);
}

// Leaves any course prompt (exit = "FIN") and answers any notice waiting on
// Enter, until the Actions prompt shows. Returns the courses listed on it.
export async function toActions(p: Puppet): Promise<ScheduleCourse[]> {
  let s = await p.waitReady();
  for (let exits = 0; ; exits++) {
    if (exits >= MAX_EXITS) throw new TransientError("couldn't get back to Matricula's actions");
    if (s.dialog?.kind === "Notice" && s.dialog.inputRequired) {
      s = await p.step({ kind: "Continue" });
      continue;
    }
    const m = expectScreen(s, "Matricula");
    if (m.mode.kind === "Actions") return m.courses;
    if (m.mode.kind === "Section") throw new StuckOnSectionPrompt();
    s = await p.exit();
  }
}

// The course prompt's code: no spaces, e.g. "QUIM3001L".
export const courseInput = (code: string) => code.replace(/\s+/g, "").toUpperCase();

export const sameCourse = (a: string, b: string) => courseInput(a) === courseInput(b);

// "TRANSACCION PROCESADA", ignoring case and any mangled accents.
export const isSuccessNotice = (message: string) => /transacci.n procesad/i.test(message);

export const isSectionPrompt = (s: ClassifiedScreen | undefined) =>
  s?.screen.kind === "Matricula" && s.screen.mode.kind === "Section";
