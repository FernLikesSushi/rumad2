import { expectScreen, TransientError, type ClassifiedScreen, type ScreenOf } from "../tui";
import type { Puppet } from "../puppet";

// Scripted steps on `Menu` screens, mirroring `MenuScreen`'s methods in
// `librumad2/src/screens/menu.rs`. Each takes the puppet and the screen it
// acts on (from `p.current("Menu")`), checks it's the right kind, and returns
// the settled screen it leads to.

export type Menu = ScreenOf<"Menu">;

// An academic term, as offered by `SelectPeriod` and `HorarioSemester`. The
// two prompts number them differently, so callers name the term and
// `chooseTerm` picks the right key.
export type Term = "FirstSemester" | "SecondSemester" | "FirstSummer" | "SecondSummer";
export const TERMS: Term[] = ["FirstSemester", "SecondSemester", "FirstSummer", "SecondSummer"];

const TERM_KEYS: Partial<Record<Menu["menu"], Record<Term, string>>> = {
  // "1=1er Sem, 2=2do Sem, 3=1er Verano o Verano Extendido, 4=2do Verano ..."
  SelectPeriod: { FirstSemester: "1", SecondSemester: "2", FirstSummer: "3", SecondSummer: "4" },
  // "1=1erVer 2=1erSem 3=2doSem 4=2doVer"
  HorarioSemester: { FirstSummer: "1", FirstSemester: "2", SecondSemester: "3", SecondSummer: "4" },
};

// Exits allowed while backing out to MainMenu.
const MAX_EXITS = 8;

function require(menu: Menu, kind: Menu["menu"]) {
  if (menu.menu !== kind) throw new TransientError(`expected ${kind}, but this is ${menu.menu}`);
}

// Selects the one option whose label contains `label` (ignoring case).
export function choose(p: Puppet, menu: Menu, label: string): Promise<ClassifiedScreen> {
  const needle = label.toLowerCase();
  const matches = menu.options.filter((o) => o.label.toLowerCase().includes(needle));
  if (matches.length !== 1) {
    throw new TransientError(`${matches.length === 0 ? "no" : "several"} ${menu.menu} options labeled "${label}"`);
  }
  return p.select(matches[0].key);
}

// MainMenu -> SelectPeriod -> Login: "Seleccion de Secciones (Matricula)".
export function openRegistration(p: Puppet, menu: Menu) {
  require(menu, "MainMenu");
  return choose(p, menu, "Seleccion de Secciones");
}

// MainMenu -> MenuDespliegue ("Ver otra informacion"): option 5, as
// `MenuScreen::open_more_info` (confirmed live).
export function openMoreInfo(p: Puppet, menu: Menu) {
  require(menu, "MainMenu");
  if (!menu.options.some((o) => o.key === "5")) throw new TransientError("MainMenu has no option 5");
  return p.select("5");
}

// MenuDespliegue -> the paged Curriculum evaluation (Login first, if asked).
export function openCurriculum(p: Puppet, menu: Menu) {
  require(menu, "MenuDespliegue");
  return choose(p, menu, "Curriculo");
}

// MenuDespliegue -> HorarioSemester, the first step of the course search.
export function openCourseSearch(p: Puppet, menu: Menu) {
  require(menu, "MenuDespliegue");
  return choose(p, menu, "Horario de cursos disponibles");
}

// MenuDespliegue -> "Matricula", the read-only view of the student's
// registration. Matched exactly: "matricula" is in several other labels.
export function openRegistrationInfo(p: Puppet, menu: Menu) {
  require(menu, "MenuDespliegue");
  const option = menu.options.find((o) => o.label.trim().toLowerCase() === "matricula");
  if (!option) throw new TransientError(`no ${menu.menu} option labeled "Matricula"`);
  return p.select(option.key);
}

// SelectPeriod (then Login) or HorarioSemester (then the course search).
export function chooseTerm(p: Puppet, menu: Menu, term: Term) {
  const key = TERM_KEYS[menu.menu]?.[term];
  if (!key) throw new TransientError(`${menu.menu} doesn't offer terms`);
  if (!menu.options.some((o) => o.key === key)) throw new TransientError(`${menu.menu} has no option ${key}`);
  return p.select(key);
}

// From wherever the session is, exits until MainMenu shows.
export async function toMainMenu(p: Puppet): Promise<Menu> {
  let s = await p.waitReady();
  for (let exits = 0; !(s.screen.kind === "Menu" && s.screen.menu === "MainMenu"); exits++) {
    if (exits >= MAX_EXITS || !s.canExit) throw new TransientError(`can't get back to the main menu from ${s.screen.kind}`);
    s = await p.exit();
  }
  return expectScreen(s, "Menu");
}
