import { createSignal, For, Match, Switch } from "solid-js";
import { useNavigate } from "@solidjs/router";
import { t } from "../i18n";
import { devMode } from "../data/devMode";
import { mockScreens } from "../data/devScreens";
import type { TuiScreen, Send } from "../data/tui";
import { Header } from "../components/Header";
import { MenuScreen } from "../screens/MenuScreen";
import { LoginScreen } from "../screens/Login";
import { MatriculaScreen } from "../screens/Matricula/Matricula";
import { CourseResultsScreen } from "../screens/CourseResults/CourseResults";
import { ConfirmedScheduleScreen } from "../screens/ConfirmedSchedule/ConfirmedSchedule";
import { WeeklyScheduleScreen } from "../screens/WeeklySchedule/WeeklySchedule";
import { SearchScreen } from "../screens/SearchScreen";
import { CurriculumScreen } from "../screens/Curriculum/Curriculum";
import { DisconnectedScreen } from "../screens/Disconnected";
import { UnknownScreen } from "../screens/Unknown";
import { ArrowLeft, LogOut, StepForward } from "@lucide/solid";

const KINDS: TuiScreen["kind"][] = [
  "Menu",
  "Login",
  "Matricula",
  "CourseResults",
  "ConfirmedSchedule",
  "WeeklySchedule",
  "Search",
  "Curriculum",
  "Disconnected",
  "Unknown",
];

// Dev-only screen preview, gated on devMode() -- lets each screen component
// be checked visually against fabricated data without a live SSH session.
export function DevScreens() {
  const navigate = useNavigate();
  const [kind, setKind] = createSignal<TuiScreen["kind"]>("Menu");
  const send: Send = (action) => console.log("[dev] send", action);

  return (
    <>
      <Header />

      <Switch fallback={
        <div class="flex flex-col gap-4 items-center flex-1">
          <p class="text-[0.85em] opacity-75">Developer mode is off.</p>
          <button class="btn btn-outline btn-primary" onClick={() => navigate("/")}>
            {t().close}
          </button>
        </div>
      }>
        <Match when={devMode()}>
          <div class="flex flex-col gap-2.5 px-4 text-left flex-1">
            <div class="flex flex-wrap justify-center gap-2">
              <For each={KINDS}>
                {(k) => (
                  <button
                    class={`btn btn-sm ${k === kind() ? "btn-primary" : "btn-outline"}`}
                    onClick={() => setKind(k)}
                  >
                    {k}
                  </button>
                )}
              </For>
            </div>

            <div class="divider" />

            <Switch>
              <Match when={kind() === "Menu"}>
                <MenuScreen screen={mockScreens.Menu} busy={false} send={send} />
              </Match>
              <Match when={kind() === "Login"}>
                <LoginScreen login={() => console.log("[dev] login")} busy={false} />
              </Match>
              <Match when={kind() === "Matricula"}>
                <MatriculaScreen screen={mockScreens.Matricula} busy={false} send={send} />
              </Match>
              <Match when={kind() === "CourseResults"}>
                <CourseResultsScreen screen={mockScreens.CourseResults} busy={false} send={send} />
              </Match>
              <Match when={kind() === "ConfirmedSchedule"}>
                <ConfirmedScheduleScreen screen={mockScreens.ConfirmedSchedule} busy={false} send={send} />
              </Match>
              <Match when={kind() === "WeeklySchedule"}>
                <WeeklyScheduleScreen screen={mockScreens.WeeklySchedule} busy={false} send={send} />
              </Match>
              <Match when={kind() === "Search"}>
                <SearchScreen screen={mockScreens.Search} busy={false} send={send} />
              </Match>
              <Match when={kind() === "Curriculum"}>
                <CurriculumScreen screen={mockScreens.Curriculum} busy={false} send={send} />
              </Match>
              <Match when={kind() === "Disconnected"}>
                <DisconnectedScreen busy={false} onReconnect={() => console.log("[dev] reconnect")} />
              </Match>
              <Match when={kind() === "Unknown"}>
                <UnknownScreen screen={mockScreens.Unknown} busy={false} send={send} />
              </Match>
            </Switch>

            <div class="flex flex-col items-center gap-2.5 pt-2">
              <div class="flex flex-col justify-center gap-4">
                <button class="btn btn-outline btn-primary" onClick={() => console.log("[dev] continue")}>
                  <StepForward />
                  {t().continueLabel}
                </button>

                <button class="btn items-center" onClick={() => console.log("[dev] exit")}>
                  <ArrowLeft />
                  {t().screenExit}
                </button>

                <button class="btn items-center" onClick={() => navigate("/")}>
                  <LogOut />
                  {t().logout}
                </button>

                
              </div>
            </div>
          </div>
        </Match>
      </Switch>
    </>
  );
}
