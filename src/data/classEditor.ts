import { createEffect, createMemo, createRoot, createSignal } from "solid-js";
import { CourseSection, Meeting } from "./tui";
import { t } from "../i18n";
import { showToast } from "./toast";
import { hapticNotify } from "../haptics";

export interface Course {
  courseCode: string;
  section: string;
  room: string; // may be empty: no room assigned yet
  schedule: string;
  credits: number;
  professor: string | undefined; // no professor assigned yet
  meetings: Meeting[];
}

export interface ClassProfile {
  courses: Course[];
}

export interface ClassEditorState {
  profiles: Record<string, ClassProfile>;
  selectedProfileName: string | null;
}

export interface ValidateScheduleResult {
  isValid: boolean;
  overlappingCourses: [CourseSection, CourseSection][];
}

const STORAGE_KEY = "rumad-class-profiles";

function load(): ClassEditorState {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null");
    if (saved) return saved;
  } catch {
    // corrupt entry: start fresh
  }
  return { profiles: {}, selectedProfileName: null };
}

// Always write through updaters: Solid 2 stages writes, so reading the
// signal right after setting it would return the old state.
const [state, setState] = createSignal<ClassEditorState>(load());
export const classEditorState = state;

export const selectedProfile = createRoot(() =>
  createMemo(() => {
    const { profiles, selectedProfileName } = state();
    return selectedProfileName === null ? null : (profiles[selectedProfileName] ?? null);
  }),
);

// App-lifetime: persist every committed change.
createRoot(() => createEffect(state, (value) => localStorage.setItem(STORAGE_KEY, JSON.stringify(value))));

export function saveClassProfile(name: string, profile: ClassProfile) {
  setState((s) => ({ ...s, profiles: { ...s.profiles, [name]: profile } }));
}

export function deleteClassProfile(name: string) {
  setState(({ profiles: { [name]: _removed, ...profiles }, selectedProfileName }) => ({
    profiles,
    selectedProfileName: selectedProfileName === name ? null : selectedProfileName,
  }));
}

// The one way `data/sync/` writes profiles merged from a sync service.
// Clears the selection if the selected profile was deleted on another device.
export function replaceProfiles(profiles: Record<string, ClassProfile>) {
  setState(({ selectedProfileName: selected }) => ({
    profiles,
    selectedProfileName: selected !== null && !(selected in profiles) ? null : selected,
  }));
}

export function selectClassProfile(name: string | null) {
  setState((s) => ({ ...s, selectedProfileName: name }));
}

const isSameCourse = (a: Course, code: string, section: string) => a.courseCode === code && a.section === section;

// Applies `edit` to profile `name`'s courses. Returning the same array means
// "no change", which skips the write; the result says whether anything changed.
function editCourses(name: string | null, edit: (courses: Course[]) => Course[]): boolean {
  let changed = false;
  setState((s) => {
    const profile = name ? s.profiles[name] : undefined;
    if (!name || !profile) return s;
    const courses = edit(profile.courses);
    if (courses === profile.courses) return s;
    changed = true;
    return { ...s, profiles: { ...s.profiles, [name]: { ...profile, courses } } };
  });
  return changed;
}

export function addCourseToProfile(name: string | null, course: Course) {
  const added = editCourses(name, (courses) =>
    courses.some((c) => isSameCourse(c, course.courseCode, course.section)) ? courses : [...courses, course],
  );
  if (added) {
    showToast(t().courseAddedToast);
    hapticNotify("success");
  }
}

export function removeCourseFromProfile(name: string | null, courseCode: string, section: string) {
  const removed = editCourses(name, (courses) => {
    const kept = courses.filter((c) => !isSameCourse(c, courseCode, section));
    return kept.length === courses.length ? courses : kept;
  });
  if (removed) showToast(t().courseRemovedToast);
}

// Finds every pair of sections whose meetings overlap. Not wired up yet.
export function validateSchedule(courses: CourseSection[]): ValidateScheduleResult {
  const overlappingCourses: [CourseSection, CourseSection][] = [];

  for (let i = 0; i < courses.length; i++) {
    for (let j = i + 1; j < courses.length; j++) {
      if (doCoursesOverlap(courses[i], courses[j])) overlappingCourses.push([courses[i], courses[j]]);
    }
  }
  return { isValid: overlappingCourses.length === 0, overlappingCourses };
}

function doCoursesOverlap(a: CourseSection, b: CourseSection): boolean {
  if (a.section === b.section) return false;
  return a.meetings.some((ma) =>
    b.meetings.some((mb) => ma.day === mb.day && ma.startMinutes < mb.endMinutes && mb.startMinutes < ma.endMinutes),
  );
}
