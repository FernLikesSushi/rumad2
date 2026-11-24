import { createSignal, For, Match, Show, Switch } from "solid-js";
import { t } from "../../i18n";
import type { Course } from "../../data/classEditor";
import { credentials, forgetCredentials, saveCredentials } from "../../data/credentials";
import {
  MAX_ATTEMPTS,
  TERMS,
  type OperationStatus,
  type Term,
  type TransactionRunner,
} from "../../data/transactions";
import { scripting } from "../../data/tui";
import { LoginScreen } from "../../screens/Login";

const STATUS_BADGE: Record<OperationStatus, string> = {
  pending: "badge-ghost",
  running: "badge-info",
  done: "badge-success",
  skipped: "badge-neutral",
  failed: "badge-error",
};

// `ClassPreview`'s "enroll all" button opens this: pick the term, make sure
// login details are saved (memory only), then run every course in the
// profile through Matricula's add flow and follow along per course. Closing
// it doesn't stop a run; progress is kept for when it's reopened.
export function EnrollDialog(props: {
  open: boolean;
  courses: Course[];
  runner: TransactionRunner;
  onClose: () => void;
}) {
  const [term, setTerm] = createSignal<Term>("FirstSemester");
  const [editing, setEditing] = createSignal(false);
  const labels = () => t().enrollDialog;

  function save(idNumber: string, accessCode: string, ssnLast4: string, birthDate: string) {
    saveCredentials({ idNumber, accessCode, ssnLast4, birthDate });
    setEditing(false);
  }

  const state = () => props.runner.state();
  const running = () => props.runner.running();
  const rejected = () => {
    const s = state();
    return s.kind === "failed" && s.credentialsRejected === true;
  };

  return (
    <Show when={props.open}>
      <div class="modal modal-open" onClick={props.onClose}>
        <div
          class="modal-box max-w-2xl flex flex-col gap-4"
          role="dialog"
          aria-modal="true"
          onClick={(e) => e.stopPropagation()}
        >
          <h3 class="font-bold text-lg">{labels().title}</h3>

          {/* Term: which semester's Matricula to log in to. */}
          <label class="flex flex-col gap-1">
            <span class="text-xs opacity-70 px-1">{labels().term}</span>
            <select
              class="select w-full"
              value={term()}
              disabled={running()}
              onChange={(e) => setTerm(e.currentTarget.value as Term)}
            >
              <For each={TERMS}>{(key) => <option value={key}>{labels().terms[key]}</option>}</For>
            </select>
          </label>

          {/* Login details: required before a run can start. */}
          <section class="flex flex-col gap-2">
            <h4 class="font-semibold">{labels().credentials}</h4>
            <Show
              when={credentials() && !editing()}
              fallback={
                <>
                  <p class={["text-sm", rejected() ? "text-error" : "opacity-70"]}>
                    {rejected() ? labels().credentialsRejected : labels().credentialsMissing}
                  </p>
                  <LoginScreen login={save} busy={running()} submitLabel={labels().saveCredentials} hideTitle />
                </>
              }
            >
              <div class="flex flex-wrap items-center justify-between gap-2">
                <p class="text-sm opacity-70">{labels().credentialsSaved}</p>
                <div class="flex gap-2">
                  <button class="btn btn-sm" disabled={running()} onClick={() => setEditing(true)}>
                    {labels().changeCredentials}
                  </button>
                  <button class="btn btn-sm" disabled={running()} onClick={forgetCredentials}>
                    {labels().forgetCredentials}
                  </button>
                </div>
              </div>
            </Show>
          </section>

          {/* Run state: attempt, retry reason, or how it ended. */}
          <Switch>
            <Match when={state().kind === "running" && (state() as { attempt: number })}>
              {(s) => (
                <p class="text-sm">
                  <span class="loading loading-spinner loading-xs mr-2" />
                  {labels().attempt(s().attempt, MAX_ATTEMPTS)}
                </p>
              )}
            </Match>
            <Match when={state().kind === "retrying" && (state() as { reason: string })}>
              {(s) => <p class="text-sm text-warning">{labels().retrying(s().reason)}</p>}
            </Match>
            <Match when={state().kind === "done"}>
              <p class="text-sm text-success">{labels().done}</p>
            </Match>
            <Match when={state().kind === "cancelled"}>
              <p class="text-sm opacity-70">{labels().cancelled}</p>
            </Match>
            <Match when={state().kind === "failed" && (state() as { reason: string })}>
              {(s) => <p class="text-sm text-error">{labels().failed(s().reason)}</p>}
            </Match>
          </Switch>

          {/* One row per course: status, plus the remote's own message on failure. */}
          <Show when={props.runner.progress().length > 0}>
            <ul class="flex flex-col gap-1">
              <For each={props.runner.progress()}>
                {(item) => (
                  <li class="flex flex-wrap items-center justify-between gap-2 text-sm">
                    <span class="font-semibold">
                      {item.op.courseCode} · {item.op.section}
                    </span>
                    <span class="flex items-center gap-2 min-w-0">
                      <Show when={item.message}>
                        <span class="opacity-70 truncate">{item.message}</span>
                      </Show>
                      <span class={["badge badge-sm shrink-0", STATUS_BADGE[item.status]]}>
                        {labels().status[item.status]}
                      </span>
                    </span>
                  </li>
                )}
              </For>
            </ul>
          </Show>

          <div class="modal-action">
            <button class="btn" onClick={props.onClose}>
              {labels().close}
            </button>
            <Show
              when={running()}
              fallback={
                <button
                  class="btn btn-primary"
                  disabled={!credentials() || editing() || scripting() || props.courses.length === 0}
                  onClick={() => void props.runner.enrollAll(props.courses, term())}
                >
                  {labels().start}
                </button>
              }
            >
              <button class="btn btn-warning" onClick={() => props.runner.cancel()}>
                {labels().stop}
              </button>
            </Show>
          </div>
        </div>
      </div>
    </Show>
  );
}
