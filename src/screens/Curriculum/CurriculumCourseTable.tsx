import { For, Match, Show, Switch } from "solid-js";
import { t } from "../../i18n";
import type { CurriculumCourse } from "../../data/tui";
import { CourseLink } from "../../components/CourseLink";

// "^", "@^", "+" ... -> the legend's meaning for each marker, as a tooltip.
export function CategoryMarker(props: { category: string }) {
  const meaning = () =>
    [...props.category].map((c) => t().curriculumCategories[c] ?? c).join(", ");
  return (
    <Show when={props.category}>
      {/* Opens to the right: the table's overflow-x-auto wrapper clips anything above the row. */}
      <span class="tooltip tooltip-right" data-tip={meaning()}>
        <span class="badge badge-ghost badge-sm font-mono">{props.category}</span>
      </span>
    </Show>
  );
}

// Placeholders like "LIBR ****" aren't real courses, so they get no syllabus link.
export function CourseName(props: { course: string }) {
  return (
    <Show when={!props.course.includes("*")} fallback={<span>{props.course}</span>}>
      <CourseLink course={props.course.replace(" ", "")} text={props.course} />
    </Show>
  );
}

export function CurriculumCourseTable(props: { courses: CurriculumCourse[] }) {
  const cols = () => t().curriculumColumns;
  return (
    <div class="overflow-x-auto max-w-full">
      <table class="table table-zebra table-sm">
        <thead>
          <tr>
            <th />
            <th>{cols().course}</th>
            <th>{cols().credits}</th>
            <th>{cols().section}</th>
            <th>{cols().grade}</th>
            <th>{cols().honorPoints}</th>
            <th>{cols().term}</th>
          </tr>
        </thead>
        <tbody>
          <For each={props.courses}>
            {(c) => (
              <tr>
                <td><CategoryMarker category={c.category} /></td>
                <td class="whitespace-nowrap"><CourseName course={c.course} /></td>
                <td>{c.credits}</td>
                <Switch>
                  <Match when={c.status.kind === "Graded" && c.status}>
                    {(s) => (
                      <>
                        <td>{s().section}</td>
                        <td class="font-semibold">{s().grade}</td>
                        <td>{s().honorPoints}</td>
                        <td class="whitespace-nowrap">{s().term}</td>
                      </>
                    )}
                  </Match>
                  <Match when={c.status.kind === "Enrolled" && c.status}>
                    {(s) => (
                      <>
                        <td>{s().section}</td>
                        <td colspan={3}>
                          <span class="badge badge-info badge-sm">{t().curriculumStatus.enrolled}</span>
                        </td>
                      </>
                    )}
                  </Match>
                  <Match when={c.status.kind === "Pending"}>
                    <td colspan={4} class="opacity-50">{t().curriculumStatus.pending}</td>
                  </Match>
                  <Match when={c.status.kind === "Note" && c.status}>
                    {(s) => <td colspan={4}>{s().text}</td>}
                  </Match>
                </Switch>
              </tr>
            )}
          </For>
        </tbody>
      </table>
    </div>
  );
}
