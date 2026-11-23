import { Show } from "solid-js";
import type { JSX } from "@solidjs/web";
import { t } from "../i18n";
import { RoomLink } from "./RoomLink";
import { CourseLink } from "./CourseLink";

// What a card shows: the fields `CourseSection` (search results) and
// `Course` (a saved class profile entry) have in common, plus optional
// extras each one only sometimes has.
export type SectionCardData = {
  section: string;
  room: string;
  schedule: string;
  credits: number;
  professor?: string;
  // Shown before the section when the card lists mixed courses (class profiles).
  courseCode?: string;
  // Seats badge, only for live search results.
  available?: number;
  capacity?: number;
};

// One section as a card: the phone-width stand-in for a table row
// (`CourseResultsTable`, `ClassProfileTable`), which render these below `sm`
// and the table from `sm` up. `action` is the row's button (add / remove).
export function CourseSectionCard(props: { section: SectionCardData; action: JSX.Element }) {
  // Accessors, not destructured values, so they stay reactive.
  const s = () => props.section;
  // Reuses the results table's column labels as the card's inline unit labels.
  const labels = () => t().courseResultsColumns;

  return (
    <li class="card card-border card-sm bg-base-100">
      <div class="card-body gap-1">
        {/* Top row: what/where/when on the left, seats + action pinned right. */}
        <div class="flex items-start justify-between gap-2">
          {/* `min-w-0` lets long text wrap instead of pushing the button off. */}
          <div class="min-w-0">
            <div class="font-semibold">
              <Show when={s().courseCode}>
                {(code) => (
                  <>
                    <CourseLink course={code()} />{" "}
                  </>
                )}
              </Show>
              {s().section} · <RoomLink room={s().room} />
            </div>
            <div class="text-sm opacity-70">{s().schedule}</div>
          </div>
          <div class="flex flex-row items-center gap-1">
            {/* Seats left out of capacity: green while open, red when full. */}
            <Show when={s().available !== undefined && s().capacity !== undefined}>
              <span class={["badge badge-sm", s().available! > 0 ? "badge-success" : "badge-error"]}>
                {s().available}/{s().capacity} {labels().available}
              </span>
            </Show>
            {props.action}
          </div>
        </div>

        {/* Bottom row: professor (truncated if long), then credits. */}
        <div class="flex items-center justify-between gap-2 text-sm">
          <span class="min-w-0 truncate">{s().professor}</span>
          {/* `shrink-0`: credits never truncate, the professor gives way. */}
          <span class="shrink-0 opacity-70">
            {s().credits} {labels().credits}
          </span>
        </div>
      </div>
    </li>
  );
}
