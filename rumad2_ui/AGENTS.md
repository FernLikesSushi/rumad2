# rumad2_ui agent rules

The Flutter app, ported from an earlier Solid/Tauri frontend. See `PORTING.md` for what's left.

## Architecture

Follow Flutter's [architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations), as this project applies them:

- **Two layers.** The data layer exposes app data and holds the business logic. The UI layer shows data and passes user events back. Data flows one way, from data to UI, and events flow the other way.
- **Services and repositories.** Services wrap outside sources: the Rust bridge (`src/rust/api/`), shared preferences, CloudKit. Repositories own one kind of app data and are its single source of truth. Put repositories behind abstract classes so tests can swap in fakes.
- **ViewModels are Riverpod notifiers** (`provider/`), and views are widgets (`pages/`, `components/`). Riverpod is the dependency injection, so don't reach for `provider` or for globals.
- **No logic in widgets.** Widgets may only hold simple show/hide checks, animation logic that depends on the widget, layout based on screen size, and simple routing. Everything else goes in a notifier method.
- **Commands for user actions.** Run actions through Riverpod `Mutation`s, as `RumadSessionNotifier.runFlowMutation` does, so the UI can show running/error/done states.
- **Immutable models** with `freezed` (`models/`). Add separate API and domain models only when a ViewModel gets complicated without them.
- **Domain layer only when needed:** add use-cases only when logic crowds a notifier or repeats across several.
- **go_router** for navigation (`router/`).

### Patterns

Use the matching [design pattern](https://docs.flutter.dev/app-architecture/design-patterns) when one fits:

- [Optimistic state](https://docs.flutter.dev/app-architecture/design-patterns/optimistic-state): show success before a slow action finishes.
- [Key-value data](https://docs.flutter.dev/app-architecture/design-patterns/key-value-data): settings and small saved data, as with shared preferences here.
- [SQL](https://docs.flutter.dev/app-architecture/design-patterns/sql): complex saved data.
- [Offline-first](https://docs.flutter.dev/app-architecture/design-patterns/offline-first): features that work from stored data while offline.
- [Command](https://docs.flutter.dev/app-architecture/design-patterns/command): wraps an action and tracks whether it's running, done, or failed. Here, a Riverpod `Mutation`.
- [Result](https://docs.flutter.dev/app-architecture/design-patterns/result): return errors as values instead of throwing them across layers.

## File layout

Keep the existing names rather than the docs' `ui/` and `data/` folders:

- `components/` holds reusable widgets.
- `pages/` holds one file per page, with no subfolders. Dialogs used by only one page are private classes in that page's file.
- `provider/` holds Riverpod notifiers and providers.
- `models/` holds data models.
- `components/layout.dart` holds spacing, breakpoints and widths. Use those constants instead of magic numbers.

## Performance

From [Flutter's performance best practices](https://docs.flutter.dev/perf/best-practices):

- Keep `build()` cheap. Split big widgets by what changes, and keep `setState` (or `ref.watch`) to the smallest subtree that needs it.
- Make reusable UI a `StatelessWidget`, not a function that returns a widget.
- Use `const` constructors where possible.
- Build long or large lists and grids with lazy builders (`ListView.builder` and similar), not a `Column` or `ListView` with every child in it.
- Avoid the `Opacity` widget, especially in animations. Draw with a translucent color, or use `AnimatedOpacity` or `FadeInImage`.
- Clip only when needed. Use `borderRadius` for rounded corners instead of a clip.
- Avoid `saveLayer` and intrinsic layout passes. Give cells a fixed size when you can.
- In `AnimatedBuilder`, pass the parts that don't animate as `child`.
- Don't override `operator ==` on widgets.
- Use `StringBuffer` to build strings in loops.
- A frame has 16ms: about 8ms to build and 8ms to render. Check against the slowest device you support.

## Testing

- Unit-test every service, repository and notifier. Widget-test views, especially routing and providers.
- Test with fakes, using provider overrides, instead of the real SSH session or platform plugins.
- Run `dart analyze lib test` and `flutter test` before calling a change done.
