import { createMemo, Show } from "solid-js";
import syllabi from "../../librumad2/data/syllabi.json";

// syllabi.json is keyed "HIST 3455"; callers pass codes with or without the space.
const normalize = (code: string) => code.replace(/\s+/g, "").toUpperCase();

const COURSE_TO_SYLLABUS: Record<string, string> = Object.fromEntries(
    Object.entries(syllabi as Record<string, string[]>)
        .filter(([, urls]) => urls.length > 0)
        .map(([code, urls]) => [normalize(code), urls[0]]),
);

export function CourseLink(props: { course: string; text?: string; class?: string }) {
    const link = createMemo(() => COURSE_TO_SYLLABUS[normalize(props.course)]);
    const classes = createMemo(() => props.class ?? "link link-primary");

    return (
        <Show when={link()} fallback={<span class={props.class}>{props.text ?? props.course}</span>}>
            {(href) => (
                <a href={href()} target="_blank" rel="noopener noreferrer" class={classes()}>
                    {props.text ?? props.course}
                </a>
            )}
        </Show>
    );
}
