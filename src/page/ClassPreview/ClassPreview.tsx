import { createSignal, For, Show } from "solid-js";
import { Header } from "../../components/Header";
import { NewProfileDialog } from "./NewProfileDialog";
import { CustomSectionDialog } from "./CustomSectionDialog";
import { EnrollDialog } from "./EnrollDialog";
import { createPuppet } from "../../data/puppet";
import { TransactionRunner } from "../../data/transactions";
import { ClassProfileTable } from "./ClassProfileTable";
import { WeekCalendar } from "../../components/WeekCalendar";
import {
  addCourseToProfile,
  classEditorState,
  removeCourseFromProfile,
  saveClassProfile,
  selectClassProfile,
  selectedProfile,
  type Course,
} from "../../data/classEditor";
import { t } from "../../i18n";
import { exportProfileToFile, importProfileFromFile } from "../../data/profileFile";
import { Calendar, Download, GraduationCap, ListPlus, Plus, Table, Upload } from "@lucide/solid";

type View = "table" | "calendar";

export function ClassPreview() {
  const [isCreating, setIsCreating] = createSignal(false);
  const [view, setView] = createSignal<View>("table");
  const [isAddingSection, setIsAddingSection] = createSignal(false);
  const [isEnrolling, setIsEnrolling] = createSignal(false);
  // Owned by this page: its progress outlasts the dialog closing.
  const runner = new TransactionRunner(createPuppet());

  function createProfile(name: string) {
    saveClassProfile(name, { courses: [] });
    selectClassProfile(name);
    setIsCreating(false);
  }

  function addCustomSection(course: Course) {
    addCourseToProfile(classEditorState().selectedProfileName, course);
    setIsAddingSection(false);
  }

  function removeCourse(course: Course) {
    removeCourseFromProfile(classEditorState().selectedProfileName, course.courseCode, course.section);
  }

  return (
    <>
      <Header />
      <div class="flex flex-col items-center justify-center gap-4 min-w-0">
        {/* Profile selector */}
        <div class="flex flex-row items-center gap-4 w-64">
          <select
            class="select"
            value={classEditorState().selectedProfileName ?? ""}
            onChange={(e) => selectClassProfile(e.currentTarget.value || null)}
          >
            <option value="" disabled={true}>
              {t().classPreviewPicker}
            </option>
            <For each={Object.keys(classEditorState().profiles)}>
              {(name) => <option value={name}>{name}</option>}
            </For>
          </select>
          <button
            class="btn btn-square tooltip"
            aria-label={t().newProfileDialog.title}
            data-tip={t().newProfileDialog.title}
            onClick={() => setIsCreating(true)}
          >
            <Plus />
          </button>
        </div>
        <div class="flex flex-row items-center gap-2">
          <button class="btn btn-sm" onClick={() => void importProfileFromFile()}>
            <Upload class="size-4" />
            {t().importProfile}
          </button>
          <button class="btn btn-sm" disabled={!selectedProfile()} onClick={() => void exportProfileToFile()}>
            <Download class="size-4" />
            {t().exportProfile}
          </button>
        </div>

        <Show when={selectedProfile()}>
          {(profile) => (
            <>
              {/* Segmented control + credit total -- outside the
                  `Switch` below so it stays visible in both the table
                  and calendar views, not just wherever `credits` has
                  its own column (the table). Summed here rather than in
                  `data/classEditor.ts`: it's a pure display derivation
                  of `profile().courses`, not state anything else reads. */}
              <div class="flex flex-wrap items-center justify-center gap-4">
                <div class="join">
                  <button
                    class={["btn join-item", { "btn-active": view() === "table" }]}
                    onClick={() => setView("table")}
                  >
                    <Table class="size-4" />
                    {t().classPreviewView.table}
                  </button>
                  <button
                    class={["btn join-item", { "btn-active": view() === "calendar" }]}
                    onClick={() => setView("calendar")}
                  >
                    <Calendar class="size-4" />
                    {t().classPreviewView.calendar}
                  </button>
                </div>
                <div class="badge badge-lg badge-soft">
                  {t().totalCredits}: {profile().courses.reduce((sum, c) => sum + c.credits, 0)}
                </div>
                <button class="btn" onClick={() => setIsAddingSection(true)}>
                  <ListPlus class="size-4" />
                  {t().customSectionDialog.title}
                </button>
                <button class="btn btn-primary" disabled={profile().courses.length === 0} onClick={() => setIsEnrolling(true)}>
                  <GraduationCap class="size-4" />
                  {t().enrollAll}
                </button>
              </div>

              {/* Table or calendar */}
              <div class="w-full min-w-0 flex flex-col gap-4 px-2 sm:px-6 md:px-12">
                <section>
                  <ClassProfileTable courses={profile().courses} onRemove={removeCourse} />
                </section>
                {/* Divider */}
                <div class="divider" />
                <section>
                  <WeekCalendar
                    events={profile().courses.map((c) => ({
                      label: `${c.courseCode} ${c.section}`,
                      meetings: c.meetings,
                      onRemove: () => removeCourse(c),
                    }))}
                  />
                </section>
              </div>
            </>
          )}
        </Show>

        <Show when={!selectedProfile()}>
          <p>{t().classPreviewEmpty}</p>
        </Show>
      </div>
      <NewProfileDialog
        open={isCreating()}
        existingNames={Object.keys(classEditorState().profiles)}
        onCreate={createProfile}
        onClose={() => setIsCreating(false)}
      />
      <EnrollDialog
        open={isEnrolling() && selectedProfile() !== null}
        courses={selectedProfile()?.courses ?? []}
        runner={runner}
        onClose={() => setIsEnrolling(false)}
      />
      <CustomSectionDialog
        open={isAddingSection() && selectedProfile() !== null}
        existing={selectedProfile()?.courses ?? []}
        onAdd={addCustomSection}
        onClose={() => setIsAddingSection(false)}
      />
    </>
  );
}
