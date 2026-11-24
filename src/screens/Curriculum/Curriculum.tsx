import { createMemo, For, Match, Switch } from "solid-js";
import { t, localizeButton } from "../../i18n";
import { OptionButtons } from "../../components/OptionButtons";
import { createKeyboardListener } from "../../components/KeyboardListener";
import type { TuiScreenComponentProps } from "../api";
import { CategoryMarker, CurriculumCourseTable } from "./CurriculumCourseTable";
import { CourseLink } from "../../components/CourseLink";

const CREDIT_KEYS = ["curriculum", "approved", "remaining", "enrolled"] as const;
const INDEX_KEYS = ["major", "graduation", "general"] as const;

/** The paged curriculum evaluation: one page per program year, then
 * courses not used / not taken, then the credits and GPA summary. */
export function CurriculumScreen(props: TuiScreenComponentProps<"Curriculum">) {
  // "F" (Finalizar) is the shared exit control's job, like other screens' "0".
  // The footer lists Proxima first; show Previous, Next, Last so they read left to right.
  const ORDER = ["A", "P", "U"];
  const rank = (key: string) => (ORDER.includes(key) ? ORDER.indexOf(key) : ORDER.length);
  const options = createMemo(() =>
    props.screen.options
      .filter((o) => o.key !== "F")
      .sort((a, b) => rank(a.key) - rank(b.key))
      .map((o) => ({ ...o, label: localizeButton(o.label) })),
  );

  function choose(key: string) {
    props.send({ kind: "Select", key });
  }

  createKeyboardListener((key) => {
    const upper = key.toUpperCase();
    if (options().some((o) => o.key === upper)) choose(upper);
  });

  const page = () => props.screen.page;

  return (
    <>
      <h2>{t().curriculumTitle}</h2>

      <Switch>
        <Match when={page().page === "Year" && (page() as Extract<ReturnType<typeof page>, { page: "Year" }>)}>
          {(p) => (
            <>
              <h3 class="font-semibold text-center">{p().year}</h3>
              <div class="grid gap-4 lg:grid-cols-2">
                <section>
                  <h4 class="opacity-75 mb-1">{t().curriculumSemesters.first}</h4>
                  <CurriculumCourseTable courses={p().first} />
                </section>
                <section>
                  <h4 class="opacity-75 mb-1">{t().curriculumSemesters.second}</h4>
                  <CurriculumCourseTable courses={p().second} />
                </section>
              </div>
            </>
          )}
        </Match>

        <Match when={page().page === "NotUsed" && (page() as Extract<ReturnType<typeof page>, { page: "NotUsed" }>)}>
          {(p) => (
            <>
              <h3 class="font-semibold">{t().curriculumPages.notUsed}</h3>
              <CurriculumCourseTable courses={p().courses} />
            </>
          )}
        </Match>

        <Match when={page().page === "NotTaken" && (page() as Extract<ReturnType<typeof page>, { page: "NotTaken" }>)}>
          {(p) => (
            <>
              <h3 class="font-semibold">{t().curriculumPages.notTaken}</h3>
              <div class="overflow-x-auto max-w-full">
                <table class="table table-zebra table-sm">
                  <thead>
                    <tr>
                      <th />
                      <th>{t().curriculumColumns.course}</th>
                      <th>{t().curriculumColumns.credits}</th>
                    </tr>
                  </thead>
                  <tbody>
                    <For each={p().courses}>
                      {(c) => (
                        <tr>
                          <td><CategoryMarker category={c.category} /></td>
                          <td class="whitespace-nowrap"><CourseLink course={c.course} /></td>
                          <td>{c.credits}</td>
                        </tr>
                      )}
                    </For>
                  </tbody>
                </table>
              </div>
            </>
          )}
        </Match>

        <Match when={page().page === "Summary" && (page() as Extract<ReturnType<typeof page>, { page: "Summary" }>)}>
          {(p) => (
            <>
              <h3 class="font-semibold">{t().curriculumPages.summary}</h3>
              <div class="stats stats-vertical sm:stats-horizontal shadow">
                <For each={CREDIT_KEYS}>
                  {(key) => (
                    <div class="stat">
                      <div class="stat-title">{t().curriculumCredits[key]}</div>
                      <div class="stat-value text-2xl">{p().credits[key]}</div>
                    </div>
                  )}
                </For>
              </div>
              <h3 class="font-semibold">{t().curriculumPages.indices}</h3>
              <div class="overflow-x-auto max-w-full">
                <table class="table table-zebra table-sm">
                  <thead>
                    <tr>
                      <th />
                      <th>{t().curriculumColumns.credits}</th>
                      <th>{t().curriculumColumns.honorPoints}</th>
                      <th>{t().curriculumColumns.gpa}</th>
                    </tr>
                  </thead>
                  <tbody>
                    <For each={INDEX_KEYS}>
                      {(key) => (
                        <tr>
                          <td class="font-semibold">{t().curriculumIndices[key]}</td>
                          <td>{p().indices[key].credits}</td>
                          <td>{p().indices[key].honorPoints}</td>
                          <td>{p().indices[key].gpa.toFixed(2)}</td>
                        </tr>
                      )}
                    </For>
                  </tbody>
                </table>
              </div>
            </>
          )}
        </Match>
      </Switch>

      <OptionButtons options={options()} busy={props.busy} onChoose={choose} menu="Curriculum" hideKey />
    </>
  );
}
