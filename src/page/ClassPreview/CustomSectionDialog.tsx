import { createSignal, For, Show } from "solid-js";
import { t } from "../../i18n";
import type { Course } from "../../data/classEditor";
import type { Meeting } from "../../data/tui";
import { Plus, X } from "@lucide/solid";

// `ClassPreview`'s "add custom section" button opens this to enter a section
// by hand (one not listed in Matricula yet, a lab, a placeholder...). It
// builds the same `Course` a scraped section becomes, so the table, calendar,
// overlap check and sync treat it no differently.

// The remote's own day letters (`scrape.rs`'s `iso_weekday`), index = day - 1,
// so a hand-entered `schedule` reads like a scraped one ("LW 4:00-5:15pm").
const DAY_LETTERS = "LMWJVS";
const DAYS = [1, 2, 3, 4, 5, 6];

type TimeBlock = { days: number[]; start: string; end: string }; // "HH:MM"

const emptyBlock = (): TimeBlock => ({ days: [], start: "", end: "" });

function toMinutes(time: string): number {
  const [h, m] = time.split(":").map(Number);
  return h * 60 + m;
}

function clock(minutes: number): string {
  const h = Math.floor(minutes / 60) % 12 || 12;
  return `${h}:${String(minutes % 60).padStart(2, "0")}`;
}

// One block's schedule text, in the remote's format. The am/pm marker goes on
// the end time only, as on the remote.
function scheduleText(block: TimeBlock): string {
  const days = [...block.days].sort().map((d) => DAY_LETTERS[d - 1]).join("");
  const start = toMinutes(block.start);
  const end = toMinutes(block.end);
  return `${days} ${clock(start)}-${clock(end)}${end >= 12 * 60 ? "pm" : "am"}`;
}

// A block counts once it has a day and both times. Untouched blocks are
// skipped, so a section with no set time (TBA) is allowed.
const isFilled = (b: TimeBlock) => b.days.length > 0 && b.start !== "" && b.end !== "";
// A block is valid if its end time is after its start time. 
const isValidTime = (b: TimeBlock) => toMinutes(b.end) > toMinutes(b.start);

// A labelled text input. `optional` appends "(optional)" to the placeholder.
function TextField(props: {
  label: string;
  value: string;
  onValue: (value: string) => void;
  type?: "text" | "number";
  optional?: boolean;
  class?: string;
  autofocus?: boolean;
}) {
  return (
    <label class="floating-label">
      <span>{props.label}</span>
      <input
        class={["input w-full", props.class]}
        type={props.type ?? "text"}
        placeholder={props.optional ? `${props.label} ${t().customSectionDialog.optional}` : props.label}
        value={props.value}
        onInput={(e) => props.onValue(e.currentTarget.value)}
        autofocus={props.autofocus}
      />
    </label>
  );
}

// Mon-Sat toggle buttons.
function DayPicker(props: { selected: number[]; onToggle: (day: number) => void }) {
  return (
    <div class="join">
      <For each={DAYS}>
        {(day) => (
          <button
            type="button"
            class={["btn btn-sm join-item", { "btn-primary": props.selected.includes(day) }]}
            aria-pressed={props.selected.includes(day) ? "true" : "false"}
            onClick={() => props.onToggle(day)}
          >
            {t().weekdaysShort[day - 1]}
          </button>
        )}
      </For>
    </div>
  );
}

// One meeting time: its days and start-end. `onRemove` is omitted for the
// last remaining block, which hides the remove button.
function TimeBlockEditor(props: {
  block: TimeBlock;
  onChange: (change: Partial<TimeBlock>) => void;
  onRemove?: () => void;
}) {
  function toggleDay(day: number) {
    const days = props.block.days;
    props.onChange({ days: days.includes(day) ? days.filter((d) => d !== day) : [...days, day] });
  }

  return (
    <fieldset class="fieldset border border-base-300 rounded-box p-3">
      <legend class="fieldset-legend">{t().classProfileColumns.schedule}</legend>
      <DayPicker selected={props.block.days} onToggle={toggleDay} />
      <div class="flex items-center gap-2 mt-2">
        <input
          class="input input-sm"
          type="time"
          aria-label={t().customSectionDialog.start}
          value={props.block.start}
          onInput={(e) => props.onChange({ start: e.currentTarget.value })}
        />
        <span>–</span>
        <input
          class="input input-sm"
          type="time"
          aria-label={t().customSectionDialog.end}
          value={props.block.end}
          onInput={(e) => props.onChange({ end: e.currentTarget.value })}
        />
        <Show when={props.onRemove}>
          {(remove) => (
            <button
              type="button"
              class="btn btn-ghost btn-sm btn-square ml-auto"
              aria-label={t().customSectionDialog.removeTime}
              onClick={() => remove()()}
            >
              <X class="size-4" />
            </button>
          )}
        </Show>
      </div>
    </fieldset>
  );
}

export function CustomSectionDialog(props: {
  open: boolean;
  existing: Course[];
  onAdd: (course: Course) => void;
  onClose: () => void;
}) {
  const [courseCode, setCourseCode] = createSignal("");
  const [section, setSection] = createSignal("");
  const [credits, setCredits] = createSignal(3);
  const [room, setRoom] = createSignal("");
  const [professor, setProfessor] = createSignal("");
  const [blocks, setBlocks] = createSignal<TimeBlock[]>([emptyBlock()]);

  const courseCodeFormatted = () => courseCode().trim().toUpperCase();
  const isDuplicate = () => props.existing.some((c) => c.courseCode === courseCodeFormatted() && c.section === section().trim());
  const hasTimeError = () => blocks().some((b) => isFilled(b) && !isValidTime(b));
  // A section can be added if it has a 
  // - course code 
  // - section
  // - is not a duplicate
  // - and has no time errors.
  const canAdd = () => courseCodeFormatted() !== "" && section().trim() !== "" && !isDuplicate() && !hasTimeError();

  function updateBlock(i: number, change: Partial<TimeBlock>) {
    setBlocks((list) => list.map((b, j) => (j === i ? { ...b, ...change } : b)));
  }

  function reset() {
    setCourseCode("");
    setSection("");
    setCredits(3);
    setRoom("");
    setProfessor("");
    setBlocks([emptyBlock()]);
  }

  function cancel() {
    reset();
    props.onClose();
  }

  function submit(e: Event) {
    e.preventDefault();
    if (!canAdd()) return;
    const filled = blocks().filter(isFilled);
    const meetings: Meeting[] = filled.flatMap((b) =>
      b.days.map((day) => ({ day, startMinutes: toMinutes(b.start), endMinutes: toMinutes(b.end) })),
    );
    props.onAdd({
      courseCode: courseCodeFormatted(),
      section: section().trim(),
      credits: credits(),
      room: room().trim(),
      professor: professor().trim() || undefined,
      schedule: filled.map(scheduleText).join(" / "),
      meetings,
    });
    reset();
  }

  return (
    <Show when={props.open}>
      <div class="modal modal-open" onClick={cancel}>
        <div class="modal-box" role="dialog" aria-modal="true" onClick={(e) => e.stopPropagation()}>
          <h3 class="font-bold text-lg">{t().customSectionDialog.title}</h3>
          <form class="flex flex-col gap-3 mt-4" onSubmit={submit}>
            <div class="grid grid-cols-2 gap-3">
              <TextField
                label={t().classProfileColumns.course}
                value={courseCode()}
                onValue={setCourseCode}
                class="uppercase"
                autofocus
              />
              <TextField label={t().classProfileColumns.section} value={section()} onValue={setSection} />
              <TextField
                label={t().customSectionDialog.credits}
                type="number"
                value={String(credits())}
                onValue={(v) => setCredits(Math.max(0, Number(v) || 0))}
              />
              <TextField label={t().classProfileColumns.room} value={room()} onValue={setRoom} optional />
            </div>
            <TextField label={t().classProfileColumns.professor} value={professor()} onValue={setProfessor} optional />

            {/* One block per distinct time: a lecture MWF plus a lab on
                Tuesday is two blocks. Unkeyed, so editing a block updates
                its row in place instead of remounting it (keeps focus). */}
            <For each={blocks()} keyed={false}>
              {(block, i) => (
                <TimeBlockEditor
                  block={block()}
                  onChange={(change) => updateBlock(i, change)}
                  onRemove={blocks().length > 1 ? () => setBlocks((list) => list.filter((_, j) => j !== i)) : undefined}
                />
              )}
            </For>
            <button type="button" class="btn btn-ghost btn-sm self-start" onClick={() => setBlocks((l) => [...l, emptyBlock()])}>
              <Plus class="size-4" />
              {t().customSectionDialog.addTime}
            </button>

            <Show when={courseCodeFormatted() && section().trim() && isDuplicate()}>
              <p class="text-error text-sm">{t().customSectionDialog.duplicateError}</p>
            </Show>
            <Show when={hasTimeError()}>
              <p class="text-error text-sm">{t().customSectionDialog.timeError}</p>
            </Show>
            <div class="modal-action">
              <button type="button" class="btn" onClick={cancel}>
                {t().customSectionDialog.cancel}
              </button>
              <button type="submit" class="btn btn-primary" disabled={!canAdd()}>
                {t().customSectionDialog.add}
              </button>
            </div>
          </form>
        </div>
      </div>
    </Show>
  );
}
