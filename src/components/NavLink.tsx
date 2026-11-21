import { useLinkState } from "@solidjs/router";
import type { JSX } from "@solidjs/web";

// Router 2 dropped `<A>`; this restores its `activeClass`/`end` behavior on a plain anchor.
export function NavLink(props: {
  href: string;
  end?: boolean;
  activeClass?: string;
  class?: string;
  "data-tip"?: string;
  children: JSX.Element;
}) {
  const link = useLinkState(() => props.href, { end: props.end });
  return (
    <a href={props.href} class={[props.class, { [props.activeClass ?? "active"]: link.active() }]} data-tip={props["data-tip"]}>
      {props.children}
    </a>
  );
}
