import { useHref, useLinkState } from "@solidjs/router";
import type { JSX } from "@solidjs/web";

// Router 2 dropped `<A>`; this restores its `activeClass`/`end` behavior on a plain anchor.
//
// `href` goes through `useHref` (-> "#/map" under `hashHistory`), never raw:
// the router's click interception skips any non-http(s) origin, and macOS/iOS
// release builds are served from `tauri://localhost`, so a raw "/map" there is
// a real page load that drops the hash and lands back on "/". "#/map" is a
// plain same-document hash change instead, which `hashHistory` picks up via
// `hashchange` on every platform.
export function NavLink(props: {
  href: string;
  end?: boolean;
  activeClass?: string;
  class?: string;
  "data-tip"?: string;
  children: JSX.Element;
}) {
  const link = useLinkState(() => props.href, { end: props.end });
  const href = useHref(() => props.href);
  // `aria-current` set explicitly: the router's own anchor claim resolves a
  // "#/..." href to pathname "/", so on home it marks every link current
  // (daisyUI's dock styles `[aria-current]` as active). It never overwrites
  // an authored `aria-current`.
  return (
    <a
      href={href()}
      class={[props.class, { [props.activeClass ?? "active"]: link.active() }]}
      aria-current={link.current() ? "page" : "false"}
      data-tip={props["data-tip"]}
    >
      {props.children}
    </a>
  );
}
