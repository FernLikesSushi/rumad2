import { For, Match, Show, Switch } from "solid-js";
import { t } from "../../i18n";
import type { CurriculumCourse } from "../../data/tui";
import { CourseLink } from "../../components/CourseLink";

// Cards below `sm` (7 columns don't fit a phone), the table from `sm` up.
export function CurriculumCourseTable(props: { courses: CurriculumCourse[] }) {
  const cols = () => t().curriculumColumns;
  return (
    <>
      {/* Phone: one card per course. */}
      <ul class="sm:hidden flex flex-col gap-2">
        <For each={props.courses}>{(c) => <CurriculumCourseCard course={c} />}</For>
      </ul>

      {/* Tablet and up: the full table. */}
      <div class="max-sm:hidden overflow-x-auto max-w-full">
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
            <For each={props.courses}>{(c) => <CurriculumCourseRow course={c} />}</For>
          </tbody>
        </table>
      </div>
    </>
  );
}

// One course as a table row. The last 4 columns (section, grade, honor points, term)
// depend on status: rows without a grade span the columns they have nothing for.
function CurriculumCourseRow(props: { course: CurriculumCourse }) {
  return (
    <tr>
      <td><CategoryMarker category={props.course.category} /></td>
      <td class="whitespace-nowrap"><CourseLink course={props.course.course} /></td>
      <td>{props.course.credits}</td>
      <Switch>
        <Match when={props.course.status.kind === "Graded" && props.course.status}>
          {(s) => (
            <>
              <td>{s().section}</td>
              <td><GradeChip grade={s().grade} small /></td>
              <td>{s().honorPoints}</td>
              <td class="whitespace-nowrap">{s().term}</td>
            </>
          )}
        </Match>
        <Match when={props.course.status.kind === "Enrolled" && props.course.status}>
          {(s) => (
            <>
              <td>{s().section}</td>
              <td colspan={3}><EnrolledChip /></td>
            </>
          )}
        </Match>
        <Match when={props.course.status.kind === "Pending"}>
          <td colspan={4} class="opacity-50">{t().curriculumStatus.pending}</td>
        </Match>
        <Match when={props.course.status.kind === "Note" && props.course.status}>
          {(s) => <td colspan={4}>{s().text}</td>}
        </Match>
      </Switch>
    </tr>
  );
}

// One course as a card: the phone-width stand-in for a table row.
// Course and grade (or status) on top; section, term, honor points and credits below.
function CurriculumCourseCard(props: { course: CurriculumCourse }) {
  const cols = () => t().curriculumColumns;
  // Read through `props.course.status` (not an accessor) so `kind` checks narrow its type.
  return (
    <li class="card card-border card-sm bg-base-100">
      <div class="card-body gap-1">
        {/* Top row: course on the left, grade or status on the right. */}
        <div class="flex items-center justify-between gap-2">
          {/* `min-w-0` lets a long course name wrap instead of pushing the grade off. */}
          <div class="min-w-0 flex items-center gap-2 font-semibold">
            <CategoryMarker category={props.course.category} />
            <CourseLink course={props.course.course} />
          </div>
          <div class="shrink-0">
            <Switch>
              <Match when={props.course.status.kind === "Graded" && props.course.status}>
                {(s) => <GradeChip grade={s().grade} />}
              </Match>
              <Match when={props.course.status.kind === "Enrolled"}>
                <EnrolledChip />
              </Match>
              <Match when={props.course.status.kind === "Pending"}>
                <span class="text-sm opacity-50">{t().curriculumStatus.pending}</span>
              </Match>
            </Switch>
          </div>
        </div>

        {/* Bottom row: section/term/honor points (or the note) on the left, credits on the right. */}
        <div class="flex flex-wrap items-center justify-between gap-x-2 text-sm opacity-70">
          <span>
            <Switch>
              <Match when={props.course.status.kind === "Graded" && props.course.status}>
                {(s) => (
                  <>
                    {cols().section} {s().section} · {s().term} · {s().honorPoints} {cols().honorPoints}
                  </>
                )}
              </Match>
              <Match when={props.course.status.kind === "Enrolled" && props.course.status}>
                {(s) => <>{cols().section} {s().section}</>}
              </Match>
              <Match when={props.course.status.kind === "Note" && props.course.status}>
                {(s) => s().text}
              </Match>
            </Switch>
          </span>
          <span class="shrink-0">
            {props.course.credits} {cols().credits}
          </span>
        </div>
      </div>
    </li>
  );
}

// Shared by the card and the table; the table passes `small` to fit its compact rows.
function GradeChip(props: { grade: string; small?: boolean }) {
  return <span class={["badge badge-neutral font-semibold", { "badge-sm": props.small }]}>{props.grade}</span>;
}

// Stands in for the grade while the course is in progress.
function EnrolledChip() {
  return <span class="badge badge-info badge-sm">{t().curriculumStatus.enrolled}</span>;
}

// "^", "@^", "+" ... -> the legend's meaning for each marker, as a tooltip.
export function CategoryMarker(props: { category: string }) {
  // Markers come off the remote screen as plain text: show any unknown one as-is.
  const meaning = () => {
    const names = t().curriculumCategories;
    return [...props.category].map((c) => (c in names ? names[c as keyof typeof names] : c)).join(", ");
  };
  return (
    <Show when={props.category}>
      {/* Opens to the right: the table's overflow-x-auto wrapper clips anything above the row. */}
      <span class="tooltip tooltip-right" data-tip={meaning()}>
        <span class="badge badge-ghost badge-sm font-mono">{props.category}</span>
      </span>
    </Show>
  );
}
