import { For } from "solid-js";
import { t } from "../../i18n";
import type { CourseSection } from "../../data/tui";
import { RoomLink } from "../../components/RoomLink";
import { addCourseToProfile, classEditorState } from "../../data/classEditor";
import { AddToProfileButton } from "./AddToProfileButton";
import { CourseSectionCard } from "../../components/CourseSectionCard";

// `courseCode` is a prop, not part of `CourseSection` -- needed to build
// the `Course` the "add" button saves into the selected `ClassProfile`.
// Cards below `sm` (9 columns don't fit a phone), the table from `sm` up.
export function CourseResultsTable(props: {
  courseCode: string;
  sections: CourseSection[];
}) {
  // TODO: modal showing previewing table with the course added to the profile, and a confirm button to add it.
  // This is needed because some courses have multiple sections, and the user may want to see how it fits in their schedule before adding it.\
  function addToProfile(section: CourseSection) {
    addCourseToProfile(classEditorState().selectedProfileName, {
      courseCode: props.courseCode,
      section: section.section,
      room: section.room,
      schedule: section.schedule,
      credits: section.credits,
      professor: section.professor,
      meetings: section.meetings,
    });
  }

  const cols = () => t().courseResultsColumns;

  return (
    <>
      <ul class="sm:hidden flex flex-col gap-2">
        <For each={props.sections}>
          {(s) => (
            <CourseSectionCard section={s} action={<AddToProfileButton onAdd={() => addToProfile(s)} />} />
          )}
        </For>
      </ul>

      <div class="max-sm:hidden overflow-x-auto max-w-full">
        <table class="table table-zebra">
          <thead>
            <tr>
              <th>{cols().section}</th>
              <th>{cols().room}</th>
              <th>{cols().schedule}</th>
              <th>{cols().credits}</th>
              <th>{cols().professor}</th>
              <th>{cols().capacity}</th>
              <th>{cols().used}</th>
              <th>{cols().available}</th>
              <th />
            </tr>
          </thead>
          <tbody>
            <For each={props.sections}>
              {(s) => (
                <tr>
                  <td>{s.section}</td>
                  <td>
                    <RoomLink room={s.room} />
                  </td>
                  <td>{s.schedule}</td>
                  <td>{s.credits}</td>
                  <td>{s.professor}</td>
                  <td>{s.capacity}</td>
                  <td>{s.used}</td>
                  <td>{s.available}</td>
                  <td>
                    <AddToProfileButton onAdd={() => addToProfile(s)} />
                  </td>
                </tr>
              )}
            </For>
          </tbody>
        </table>
      </div>
    </>
  );
}
