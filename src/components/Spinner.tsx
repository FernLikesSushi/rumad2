import { createEffect, createSignal } from "solid-js";
import { t } from "../i18n";

// Always mounted, so its space stays reserved and nothing around it jumps.
// `show` fades it in only after `delay` ms (fast replies never flash it) and
// fades it out immediately. Omit both for a plain, always-visible spinner.
export function Spinner(props: { show?: boolean; delay?: number }) {
  // Starts visible when there's nothing to wait for, so a plain spinner doesn't fade in.
  const [visible, setVisible] = createSignal((props.show ?? true) && !(props.delay! > 0));

  createEffect(
    () => props.show ?? true,
    (show) => {
      if (!show) {
        setVisible(false);
        return;
      }
      const delay = props.delay ?? 0;
      if (delay <= 0) {
        setVisible(true);
        return;
      }
      const id = setTimeout(() => setVisible(true), delay);
      return () => clearTimeout(id);
    },
  );

  return (
    <span
      class={[
        "loading loading-spinner loading-lg motion-safe:transition-opacity motion-safe:duration-200",
        { "opacity-0": !visible() },
      ]}
      role="status"
      aria-label={t().loading}
      aria-hidden={visible() ? undefined : "true"}
    />
  );
}
