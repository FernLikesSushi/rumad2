/* @refresh reload */
import { render } from "@solidjs/web";
import { platform } from "@tauri-apps/plugin-os";
import App from "./App";
import { startProfileSync } from "./data/sync";

try {
  document.documentElement.dataset.platform = platform();
} catch {
  // plain browser (`pnpm dev`), no Tauri OS plugin
}

// iOS WebKit only applies `:active` styles when a touchstart listener exists,
// so without this buttons give no press feedback.
document.addEventListener("touchstart", () => {}, { passive: true });

void startProfileSync();

render(() => <App />, document.getElementById("root") as HTMLElement);
