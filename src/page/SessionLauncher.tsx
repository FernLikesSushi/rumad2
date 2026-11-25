import { For, Show } from "solid-js";
import type { JSX } from "@solidjs/web";
import { BookPlus, ClipboardList, GraduationCap, Search, SquareTerminal } from "@lucide/solid";
import { t } from "../i18n";
import { busy } from "../data/tui";
import { TERMS, type Term } from "../data/screens/menu";
import { FLOWS, runFlow, runningFlow, setSessionView, setTerm, term, type FlowKind } from "../data/flows";

const ICON_CLASS = "size-6 shrink-0";

const FLOW_ICONS: Record<FlowKind, () => JSX.Element> = {
  curriculum: () => <GraduationCap class={ICON_CLASS} />,
  registration: () => <ClipboardList class={ICON_CLASS} />,
  courseSearch: () => <Search class={ICON_CLASS} />,
  matriculate: () => <BookPlus class={ICON_CLASS} />,
};

/** What `/session` shows first after connecting: one button per flow in
 * `data/flows.ts`, and "advanced mode" for the screen-by-screen view. */
export function SessionLauncher() {
  const labels = () => t().launcher;

  return (
    <div class="flex flex-col gap-4 w-full max-w-2xl mx-auto">
      <h2>{labels().title}</h2>

      {/* Answers the term prompts on the way (course search, matriculate). */}
      <label class="flex flex-col gap-1">
        <span class="text-xs opacity-70 px-1">{labels().term}</span>
        <select
          class="select w-full"
          value={term()}
          disabled={busy()}
          onChange={(e) => setTerm(e.currentTarget.value as Term)}
        >
          <For each={TERMS}>{(key) => <option value={key}>{t().enrollDialog.terms[key]}</option>}</For>
        </select>
      </label>

      <div class="flex flex-col md:grid md:grid-cols-2 gap-4">
        <For each={FLOWS}>
          {(flow) => (
            <button
              class="btn h-auto min-h-16 py-3 justify-start gap-3 text-left"
              disabled={busy()}
              onClick={() => runFlow(flow)}
            >
              <Show when={runningFlow() === flow} fallback={FLOW_ICONS[flow]()}>
                <span class="loading loading-spinner size-6 shrink-0" />
              </Show>
              <span class="flex flex-col min-w-0">
                <span class="text-[1.15rem] md:text-base">{labels().flows[flow].label}</span>
                <span class="text-xs font-normal opacity-70">{labels().flows[flow].description}</span>
              </span>
            </button>
          )}
        </For>
      </div>

      <button
        class="btn btn-ghost h-auto min-h-12 py-2 justify-start gap-3 text-left"
        disabled={busy()}
        onClick={() => setSessionView("screen")}
      >
        <SquareTerminal class={ICON_CLASS} />
        <span class="flex flex-col min-w-0">
          <span>{labels().advanced}</span>
          <span class="text-xs font-normal opacity-70">{labels().advancedDescription}</span>
        </span>
      </button>
    </div>
  );
}
