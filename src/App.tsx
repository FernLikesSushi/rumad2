import { Drawer } from "./components/Drawer";
import { BottomNav } from "./components/BottomNav";
import { TuiDialogHandler } from "./components/TuiDialogHandler";
import { Toast } from "./components/Toast";
import { createRouter, hashHistory } from "@solidjs/router";
import { Connect } from "./page/Connect";
import { TuiSession } from "./page/TuiSession";
import { DevScreens } from "./page/DevScreens";
import { Map } from "./page/Map";
import { ClassPreview } from "./page/ClassPreview/ClassPreview";
import "./App.css";

const Router = createRouter({
  routes: [
    { path: "/", component: Connect },
    { path: "/session", component: TuiSession },
    { path: "/map/:roomCode?", component: Map },
    { path: "/class-preview", component: ClassPreview },
    { path: "/dev", component: DevScreens },
  ],
  history: hashHistory(),
});

// The thin top-level shell: a two-route router picking between the two
// pages. `Connect` navigates to "/session" after a successful `connect`;
// `TuiRouter` fetches its own starting screen on mount rather than being
// handed one, and navigates back to "/" once the session ends (explicit
// logout, or the remote's own "PROCESO CONCLUIDO").
function App() {
  return (
    <Router>
      {(props) => (
        // `justify-start`, not `-center`: this wraps every page's children as
        // one group, so centering it would re-center (and visibly shift) the
        // header whenever the rest of the content is short or still loading
        // (e.g. TuiRouter before its first `get_screen` resolves, when Header
        // is briefly the only child). Each page centers its own content area
        // independently instead (see Connect's button wrapper's own `flex-1`).
        // `main` is the one real height anchor (`min-h-screen`) -- `Drawer`
        // lives inside it and fills it via `flex-1` instead of asserting
        // its own viewport-relative height, so the two can't stack and add
        // on top of each other the way two independent `dvh`/`vh` claims did.
        <main class="flex flex-col justify-start text-center px-4 py-4 min-h-screen max-sm:pb-[calc(4rem+env(safe-area-inset-bottom))] max-sm:pt-[env(safe-area-inset-top)]">
          <Drawer>
            <TuiDialogHandler />
            <Toast />
            {props.children}
          </Drawer>
          <BottomNav />
        </main>
      )}
    </Router>
  );
}

export default App;
