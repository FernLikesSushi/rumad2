import { Match, Switch, Show, onSettled } from "solid-js";
import { useNavigate } from "@solidjs/router";
import { t } from "../i18n";
import { ensureStarted, screen, busy, dialogBlocking, canExit, canContinue, send, exitScreen, continueScreen, login, disconnect as disconnectSession } from "../data/tui";
import type { TuiScreen } from "../data/tui";
import { Spinner } from "../components/Spinner";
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
import { ArrowLeft, House, StepForward } from "@lucide/solid";
import { Header } from '../components/Header';
import { SessionLauncher } from './SessionLauncher';
import { sessionView, setSessionView } from '../data/flows';

// Fast replies never flash the spinner.
const SPINNER_DELAY_MS = 150;

// Renders whatever's in `data/tui.ts` and dispatches to the right screen
// component -- the session state itself lives there now (module-level, not
// owned by this component) so it survives navigating away from "/session"
// and back instead of being torn down and refetched.
export function TuiSession() {
  const navigate = useNavigate();

  onSettled(() => {
    ensureStarted();
  });

  function goToConnect() {
    navigate("/", { replace: true });
  }

  async function disconnect() {
    await disconnectSession();
    goToConnect();
  }

  function reconnect() {
    goToConnect();
  }

  return (
    <>
      <Header disconnect={disconnect} />

      <Show when={screen()}>
        {(screen) => (
          <Show
            when={sessionView() === "screen" || screen().kind === "Disconnected"}
            fallback={
              <div class="flex flex-col gap-2.5 px-4 flex-1 justify-center">
                <SessionLauncher />
                <div class="flex justify-center py-2">
                  <Spinner show={busy()} delay={SPINNER_DELAY_MS} />
                </div>
              </div>
            }
          >
            <div class="flex flex-col gap-2.5 px-4 text-left flex-1">
              {/* Dialogs block the whole screen, not just the controls wired to `busy`. */}
              <div
                class={["flex flex-col gap-2.5 motion-safe:transition-opacity", { "opacity-50": dialogBlocking() }]}
                inert={dialogBlocking()}
                aria-busy={busy() ? "true" : "false"}
              >
                <Switch>
                  <Match when={screen().kind === "Menu"}>
                    <MenuScreen screen={screen() as Extract<TuiScreen, { kind: "Menu" }>} busy={busy()} send={send} />
                  </Match>

                  <Match when={screen().kind === "Login"}>
                    <LoginScreen login={login} busy={busy()} />
                  </Match>

                  <Match when={screen().kind === "Matricula"}>
                    <MatriculaScreen
                      screen={screen() as Extract<TuiScreen, { kind: "Matricula" }>}
                      busy={busy()}
                      send={send}
                    />
                  </Match>

                  <Match when={screen().kind === "CourseResults"}>
                    <CourseResultsScreen
                      screen={screen() as Extract<TuiScreen, { kind: "CourseResults" }>}
                      busy={busy()}
                      send={send}
                    />
                  </Match>

                  <Match when={screen().kind === "ConfirmedSchedule"}>
                    <ConfirmedScheduleScreen
                      screen={screen() as Extract<TuiScreen, { kind: "ConfirmedSchedule" }>}
                      busy={busy()}
                      send={send}
                    />
                  </Match>

                  <Match when={screen().kind === "WeeklySchedule"}>
                    <WeeklyScheduleScreen
                      screen={screen() as Extract<TuiScreen, { kind: "WeeklySchedule" }>}
                      busy={busy()}
                      send={send}
                    />
                  </Match>

                  <Match when={screen().kind === "Search"}>
                    <SearchScreen screen={screen() as Extract<TuiScreen, { kind: "Search" }>} busy={busy()} send={send} />
                  </Match>

                  <Match when={screen().kind === "Curriculum"}>
                    <CurriculumScreen screen={screen() as Extract<TuiScreen, { kind: "Curriculum" }>} busy={busy()} send={send} />
                  </Match>

                  <Match when={screen().kind === "Disconnected"}>
                    <DisconnectedScreen busy={busy()} onReconnect={reconnect} />
                  </Match>

                  <Match when={screen().kind === "Unknown"}>
                    <UnknownScreen
                      screen={screen() as Extract<TuiScreen, { kind: "Unknown" }>}
                      busy={busy()}
                      send={send}
                    />
                  </Match>
                </Switch>
              </div>

              {/* Always mounted so its space is reserved (nothing below jumps). */}
              <div class="flex justify-center py-2">
                <Spinner show={busy()} delay={SPINNER_DELAY_MS} />
              </div>

              <Show when={canContinue() || canExit() || screen().kind !== "Disconnected"}>
                <div class="flex flex-col items-center gap-2.5 pt-2">
                  <div class="flex flex-col justify-center gap-4">
                    <Show when={canContinue()} keyed>
                      <button class="btn btn-outline btn-primary" disabled={busy()} onClick={continueScreen}>
                        <StepForward />
                        {t().continueLabel}
                      </button>
                    </Show>

                    <Show when={canExit()} keyed>
                      <button class="btn items-center" disabled={busy()} onClick={exitScreen}>
                        <ArrowLeft />
                        {t().screenExit}
                      </button>
                    </Show>

                    <Show when={screen().kind !== "Disconnected"}>
                      <button class="btn btn-ghost items-center" disabled={busy()} onClick={() => setSessionView("launcher")}>
                        <House />
                        {t().launcher.home}
                      </button>
                    </Show>
                  </div>
                </div>
              </Show>
            </div>
          </Show>
        )}
      </Show>
    </>
  );
}
