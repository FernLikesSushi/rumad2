import { createMemo, createSignal, For, Show } from "solid-js";
import { t, localizeButton } from "../../i18n";
import { OptionButtons } from "../../components/OptionButtons";
import { MatriculaCourseTable } from "./MatriculaCourseTable";
import type { TuiScreenComponentProps } from "../api";
import { createKeyboardListener } from "../../components/KeyboardListener";

// Bajas/Altas/Cambio all show the same "course abbreviation, or FIN" free-
// text prompt -- only the [Bajas]/[Altas]/[Cambio] tag differs on-screen.
const FREE_TEXT_MODES = new Set(["Bajas", "Altas", "Cambio"]);

/** The student's schedule screen: course list plus whichever sub-mode
 * (Actions, Bajas, Altas, Cambio) is currently active. */
export function MatriculaScreen(props: TuiScreenComponentProps<"Matricula">) {
  const [freeText, setFreeText] = createSignal("");

  // Only "Actions" carries `options` -- stays a real array outside it so
  // the keyboard listener below always has something to check against.
  // Section's open sections are chosen the same way, by their number.
  const options = createMemo(() => {
    const mode = props.screen.mode;
    if (mode.kind === "Actions") return mode.options;
    if (mode.kind === "Section") {
      return mode.sections.filter((s) => s.open).map((s) => ({ key: s.section, label: s.section }));
    }
    return [];
  });

  createKeyboardListener((key) => {
    if (options().some((option) => option.key === key)) {
      choose(key);
    }
  });

  function choose(key: string) {
    props.send({ kind: "Select", key });
  }

  function submit() {
    props.send({ kind: "Line", text: freeText() });
    setFreeText("");
  }

  // Actions' labels are the remote's own raw text (e.g. "HorEst") --
  // localize via `localizeButton`, raw label as fallback.
  function localizedActions() {
    return options().map((option) => ({ ...option, label: localizeButton(option.label) }));
  }

  return (
    <>
      <h2>{t().matriculaTitle}</h2>
      <MatriculaCourseTable courses={props.screen.courses} />

      <Show when={props.screen.mode.kind === "Actions"}>
        <OptionButtons options={localizedActions()} busy={props.busy} onChoose={choose} menu="Matricula" hideKey />
      </Show>

      <Show when={props.screen.mode.kind === "Section" && props.screen.mode}>
        {(mode) => (
          <>
            <p class="text-center">{t().matriculaSectionPrompt(mode().course)}</p>
            {/* Every listed section shows; closed ones are marked and can't be picked. */}
            <div class="flex flex-wrap justify-center gap-2">
              <For each={mode().sections}>
                {(s) => (
                  <button
                    class={["btn", { "btn-outline btn-primary": s.open }]}
                    disabled={props.busy || !s.open}
                    onClick={() => choose(s.section)}
                  >
                    {s.section}
                    <Show when={!s.open}>
                      <span class="badge badge-error badge-sm">{t().sectionClosed}</span>
                    </Show>
                  </button>
                )}
              </For>
            </div>
          </>
        )}
      </Show>

      <Show when={FREE_TEXT_MODES.has(props.screen.mode.kind)}>
        <div class="flex justify-center">
          <input
            class="input"
            autocapitalize="characters"
            autocorrect="off"
            spellcheck={false}
            enterkeyhint="send"
            placeholder={t().sendPlaceholder}
            value={freeText()}
            onInput={(e) => setFreeText(e.currentTarget.value)}
            onKeyDown={(e) => e.key === "Enter" && submit()}
          />
          <button type="button" class="btn btn-outline btn-primary" disabled={props.busy} onClick={submit}>
            {t().send}
          </button>
        </div>
      </Show>
    </>
  );
}
