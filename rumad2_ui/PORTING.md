# Porting the Solid app to Flutter

What was moved from the Solid/Tauri app to Flutter, and what's left. The `src/`
and `src-tauri/` paths below are the removed originals; find them in git history.

## Done

- [x] Navigation shell: tabs, rail, app bar (`components/app_shell.dart`)
- [x] Localization, es/en (`l10n/`)
- [x] Preferences and settings modal (`models/preferences.dart`, `components/settings_modal.dart`)
- [x] Session launcher with flows and term picker (`pages/simple_flow.dart`)
- [x] Class profiles: create, import/export, custom section, table and calendar views (`pages/class_profiles_page.dart`)
- [x] Connect page UI: taglines, rotating quotes, footer, "loki" toggle (`pages/connect_page.dart`)
- [x] Course and room links, in class profiles' table and cards (`components/course_link.dart`, `room_link.dart`)
- [x] Profile sync engine, CloudKit backend (`sync/`)

## Session

- [x] Connect button: connect before navigating, "Connecting..." state, error display (`page/Connect.tsx`, `data/tui.ts`)
- [x] Session screen view: listen to `RumadSession.screens`, dispatch on screen kind, show notices, and provide session controls (`page/TuiSession.tsx`, `pages/session_page.dart`)
- [x] Keep the newest screen when command results and watcher events arrive out of order (`data/tui.ts`)
- [x] Go back to Connect when the session ends (`Disconnected`)
- [x] Notice dialog over the current screen (`components/NoticeDialog.tsx`, `TuiDialogHandler.tsx`)
- [x] Error dialogs for rejected session actions and connection failures
- [x] Saved credentials, passed into `runFlow` (`data/credentials.ts`; TODO in `provider/session.dart`)
- [x] Haptics on meaningful actions, iOS only (`haptics.ts`)

## Screens (`src/screens/`)

- [x] Menu, using option buttons and menu icons (`MenuScreen.tsx`, `components/OptionButtons.tsx`, `data/menuIcons.tsx`)
- [x] Login: fixed field list, masked password, remember credentials (`Login.tsx`)
- [x] Matricula: course table and localized actions (`Matricula/`)
- [x] CourseResults: results table and "add to profile" (`CourseResults/`)
- [x] ConfirmedSchedule (`ConfirmedSchedule/`)
- [x] WeeklySchedule (`WeeklySchedule/`)
- [x] Search (`SearchScreen.tsx`)
- [x] Curriculum, paged (`Curriculum/`)
- [x] Disconnected (`Disconnected.tsx`)
- [x] Unknown fallback: raw text plus scraped options (`Unknown.tsx`)

## Class profiles

- [x] "Enroll all": enroll dialog with per-operation status and retries (`page/ClassPreview/EnrollDialog.tsx`, `data/transactions.ts`); needs a Rust bridge call to run transactions

## Map

- [x] Map page with room lookup, replacing the placeholder (`page/Map.tsx`, `data/roomMap.ts`, `components/geo/`)
- [x] `/map/:roomCode` deep link

## Dev and misc

- [x] Dev screens page with mock screens, shown when dev mode is on (`page/DevScreens.tsx`, `data/devScreens.ts`)
- [x] Hook up the `devMode` and `lokiMode` preferences to what they toggle
- [x] Queued app-wide toasts (`components/Toast.tsx`, `data/toast.ts`)
- [x] Terms of service (`components/TermsOfService.tsx`)
- [x] Router redirect from session state (note in `router/router.dart`)
- [x] Replace the template `README.md`

## After the port

- [x] Remove the Solid frontend and Tauri app, and update `CLAUDE.md`
- [ ] Keyboard shortcuts on session screens: pressing an option's key selects it
- [ ] Set up CloudKit (container, `Info.plist` key, entitlements) and compile the plugin's Swift
- [ ] Decide whether to migrate saved settings, class profiles and iCloud key-value data from the old app
- [ ] Run `flutter test`, `dart analyze` and `cargo test` in CI

## Packaging and distribution

- [x] CI packages and `v*` tag releases via [the packaging workflow](../.github/workflows/flutter-packaging.yml): Linux DEB/RPM/AppImage, Windows EXE/MSI/MSIX/ZIP, macOS DMG, Android APK and an iOS IPA uploaded to TestFlight. Signing is wired up but untested.
- [ ] Linux: install-test `.deb`, `.rpm` and AppImage; evaluate Flatpak and Snap
- [ ] Windows: install-test EXE and MSI; sign the MSIX
- [ ] macOS: install-test the signed, notarized `.dmg`
- [ ] Android: raise the version code above 1000, produce a Play Store AAB, decide on armv7
- [x] iOS: re-enable the build and add TestFlight upload
- [ ] Web: build and document hosting, if web remains a target
- [ ] Real app icons
