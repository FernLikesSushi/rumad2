# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Flutter app that drives an interactive SSH session against the real UPRM student system (`rumad.uprm.edu`, an OpenVMS "SISTEMA ESTUDIANTIL COLEGIAL" VT100 TUI) and shows it as typed screens instead of raw terminal output.

## Commands

```bash
# from the repo root (the Cargo workspace root):
cargo test --workspace                # Rust tests
cargo test -p librumad2 <test_name>   # a single test, e.g. classifies_login_form
cargo test --test production -- --ignored   # opt-in tests against the live system

# from rumad2_ui/:
flutter pub get
flutter run
dart analyze lib test
flutter test
```

## Architecture

**The core split: Rust scrapes the TUI and hands the app a friendly abstraction; the app's job is rendering it, not re-deriving it.** Scraping and parsing happen exactly once, in `librumad2/src/screens/`, against real transcripts. The Flutter side owns presentation: input masking, layout and localization. If you're adding a screen, the parsing belongs in Rust, not in a widget.

The Cargo workspace has two crates:

- `librumad2/`: the UI-independent scraping library. `ssh/session.rs`'s `TuiSession` holds one long-lived SSH channel plus a `vt100::Parser` virtual screen. `puppet.rs`'s `Puppet` drives a session and keeps the latest classified screen. `flows.rs` and `transactions.rs` are multi-step operations on a `Puppet`.
- `rumad2_ui/rust/`: the `flutter_rust_bridge` layer. `api/session.rs`'s `RumadSession` streams every screen to Dart, runs commands one at a time, and has a watcher that picks up redraws nobody asked for. `api/mirror_types.rs` mirrors library types, so `librumad2` stays free of bridge code. Generated code is in `rust/src/frb_generated.rs` and `lib/src/rust/`.

**Classification** (`screens/mod.rs`): `classify(raw)` returns a `ClassifiedScreen` holding a `TuiScreen` and an optional `Dialog`. The two are detected independently from the same text, so a notice or "Programa en Proceso" overlays the screen without replacing it. Unmodeled screens fall back to `Unknown` with raw text and scraped options.

**`Disconnected` is never derived from screen text.** The "PROCESO CONCLUIDO" banner can appear while the SSH channel is still open. Only the channel actually closing (`TuiSession::is_closed()`) ends a session.

**Interaction** goes through the `RumadScreen` trait (`screens/interact.rs`). Each screen type has its own submodule with its types, scraper, tests and trait impl.

## Flutter app

See `rumad2_ui/AGENTS.md` for architecture, file layout, performance and testing rules.

Localization is in `lib/l10n/`. Only app-authored text is translated; text mirroring the remote (notices, menu labels, errors) is the remote's own Spanish. Fixed labels keyed by remote text live in `remote_labels.g.dart`, with the raw label as fallback.

## Screen transcripts (`screens/`)

New remote screens get added here as real transcripts before any corresponding `TuiScreen` variant is written. Tests `include_str!` these files directly, so a test fails loudly if the formatting changes. The directory gets reorganized and gains files, so re-list it rather than trusting a remembered layout.

**Redaction rule:** every screen dropped in here must have personally identifying and institution-specific data replaced with randomized stand-ins before being committed: student ID numbers, names, course codes and sections, professor names, meeting times and similar. Keep the shape of the data realistic, since parsers are built against these files.

**Recording new screens:** `pipx run scripts/record_screens.py record` runs plain `ssh` (80x24) and saves each settled screen, its parent and the keys sent into gitignored `screens/_staging/<session>/raw/`. Login-form input is never written. `redact <session>` writes randomized same-width copies and a `review.md`; add any misses to the session's `redactions.txt` and re-run. `promote <session> <dir> [--only N,..] [--name N=slug]` copies reviewed screens into `screens/<dir>/` and appends to its `flow.md`.

**Don't build a `TuiScreen` variant speculatively.** Every variant was written against a real (redacted) transcript. An unmodeled screen rendering as `Unknown` is expected until someone asks for it.

## Packaging

`.github/workflows/flutter-packaging.yml` builds the packages with Fastforge (the Windows MSI with WiX) and publishes releases for `v*` tags. Signing secrets are in `docs/api-keys/`; the release checklist is `docs/release-preflight.md`.
