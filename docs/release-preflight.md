# Release preflight

Checklist for cutting a store release (App Store / TestFlight, Google Play)
and the desktop installers. Work top to bottom; the "Known gaps" section
lists what in *this* repo is not release-ready yet. Credential how-tos live
in [api-keys/](api-keys/README.md); this file is the order of operations.

## 0. Known gaps (as of 0.1.0)

Fix or consciously accept each before the first store submission.

| Gap | Where | Why it matters |
| --- | --- | --- |
| `ExportOptions.plist` still says `debugging` | `src-tauri/gen/apple/ExportOptions.plist` | Only used by plain `tauri ios build`. Store builds go through `./ios_release.sh`, which passes `--export-method app-store-connect` (Tauri rewrites the plist from the flag); `ios_deploy.sh` passes `debugging` explicitly. |
| `CFBundleVersion` is `"0.1.0"` | `gen/apple/project.yml`, `Info.plist` | The build number must strictly increase on every upload to the same version. Use a plain integer (set `bundle.iOS.bundleVersion` in `tauri.conf.json`, then regenerate or sync the plist). |
| No `ITSAppUsesNonExemptEncryption` key | `gen/apple/project.yml` | The app speaks SSH, so it uses encryption. Without the key, App Store Connect asks the export-compliance question on every upload. Add it (value per your own compliance determination, see §2). |
| Privacy manifest needs review | `gen/apple/rumad-2_iOS/PrivacyInfo.xcprivacy` | Added: no tracking, no collected data, declares file-timestamp and boot-time API reasons (Rust std). The project file was hand-edited since xcodegen can't run on Linux; open it in Xcode once and confirm the file appears under Copy Bundle Resources. Re-check against any warning email App Store Connect sends after the first upload. |
| Release signing not wired into CI | `.github/workflows/build.yml` `build-mobile` | Both mobile legs are `--debug` / `--no-sign` verification builds. Store artifacts need the release jobs from §2 and §3. |
| Secret names in docs differ from the workflow | `api-keys/apple-signing.md` says `APPLE_CERTIFICATE_BASE64`; the workflow reads `APPLE_CERTIFICATE` | Pick one and make both agree before adding secrets. |
| Android release is an unsigned-by-default APK | `gen/android/app/build.gradle.kts` | Play needs a signed **AAB** (`--aab`), not an APK. |
| Android minify is on, no keep rules checked | `build.gradle.kts` `release` | Run a release build on a real device and walk every screen; R8 can strip things debug builds keep. |
| Windows MSIX uses a throwaway self-signed cert | `build.yml` "Package MSIX" | Fine for testing, not for a Microsoft Store submission (see `api-keys/windows-signing.md`). |
| Updater not wired | `build.yml` comments | Skip for the first release, or finish `plugins.updater` and set the `TAURI_SIGNING_*` secrets. |

Also confirm: the three platform identifiers are intentional and match what
you register in each console: every platform uses `me.fern.rumad2`
(`tauri.conf.json`; the MSIX manifest's `Identity Name` matches). iOS and
macOS sharing it is also what makes iCloud profile sync use one store.
Store IDs cannot be changed after the first upload.

## 1. All platforms

- [ ] Pick the version. Bump `version` in `src-tauri/tauri.conf.json`,
      `src-tauri/Cargo.toml`, `package.json` (keep them equal). Android's
      `versionCode` is derived from it (`0.1.0` -> `1000`; major\*1000000 +
      minor\*1000 + patch), so a re-upload of the same version needs a bump.
- [ ] `cargo test --workspace`, `npx tsc --noEmit -p tsconfig.json`,
      `npx vite build` all pass from a clean checkout.
- [ ] `VITE_GOOGLE_MAPS_API_KEY` is set for release builds, restricted by API
      (Maps Embed + Maps SDK for Android) with a billing budget alert
      ([google-maps.md](api-keys/google-maps.md)). It is baked into the
      shipped app, so assume it is public.
- [ ] No debug-only behavior ships: Android `usesCleartextTraffic` is `false`
      in release (it is), `RUST_LOG`/`RUST_BACKTRACE` only appear in the Xcode
      scheme, not the app.
- [ ] Both locales (`es`, `en`) reviewed; the in-app Terms of Service and
      UPRM non-affiliation disclaimer (README "Disclaimer") are present.
- [ ] Store-listing assets prepared: icon (1024x1024, no alpha for iOS),
      screenshots per required device class, short/long description (es + en),
      support URL, **privacy policy URL**.
- [ ] Reviewer notes: the app only works with a real UPRM student account.
      Both Apple and Google reviewers will need working demo credentials or a
      clear explanation/video, or the review will bounce. Decide this before
      submitting. Also state the app is unofficial and why it may use the UPRM
      name (trademark/impersonation is the likeliest rejection reason).
- [ ] Privacy/data answers (same facts for both stores): login credentials and
      academic data are sent directly to `rumad.uprm.edu` over SSH; nothing is
      sent to the developer; no analytics, no ads. Confirm this is still true
      (`grep` the frontend and `src-tauri` for network calls) before answering.

## 2. iOS: TestFlight and App Store

One-time (needs a Mac with Xcode, a paid Apple Developer account):

1. Enroll in the Apple Developer Program; note the Team ID.
2. Register the App ID (`me.fern.rumad2`) at developer.apple.com ->
   Identifiers, with the iCloud capability enabled (profile sync).
3. Create the app in [App Store Connect](https://appstoreconnect.apple.com)
   -> Apps -> + (same bundle ID, SKU of your choice).
4. Create an **Apple Distribution** certificate and export it as `.p12`
   ([apple-signing.md](api-keys/apple-signing.md)).
5. Create an App Store Connect **API key** (Users and Access -> Integrations
   -> App Store Connect API; role *App Manager*). Save the `.p8`, Key ID and
   Issuer ID. This is what CI uses to upload; an Apple ID app-specific
   password also works for `altool` but the API key is preferred.
6. Fill App Store Connect: privacy policy URL, App Privacy answers, age
   rating, category, export compliance (encryption: the app uses SSH, which
   normally means "uses encryption" and, if only standard/exempt encryption,
   the exemption answer; confirm your own determination, and mirror it in
   `ITSAppUsesNonExemptEncryption`).

Per release:

```sh
# from the repo root, on macOS, Apple Distribution cert in the keychain
export APPLE_DEVELOPMENT_TEAM=<TEAMID>
export APP_STORE_CONNECT_KEY_ID=<KEY_ID> APP_STORE_CONNECT_ISSUER_ID=<ISSUER_ID>
./ios_release.sh   # builds with --export-method app-store-connect, then uploads
```

The `.p8` must be at `~/.private_keys/AuthKey_<KEY_ID>.p8`. Without the two
`APP_STORE_CONNECT_*` variables the script builds only.

- [ ] Build appears under TestFlight -> iOS Builds (processing takes minutes).
- [ ] Internal testers: no review needed. External testers/public link: first
      build of each version goes through Beta App Review; add the test
      credentials/notes from §1.
- [ ] For the App Store: attach the build to the version, submit for review.
- [ ] `ios_deploy.sh` is a dev-device installer only; `ios_release.sh` is the
      release path.

CI later: add a macOS job that imports the `.p12` into a temporary keychain,
runs the build above, and uploads with the API key (secrets:
`APPLE_CERTIFICATE`, `APPLE_CERTIFICATE_PASSWORD`, `APPLE_TEAM_ID`,
`APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`,
`APP_STORE_CONNECT_KEY_P8`). `gen/apple/ci_scripts/ci_post_clone.sh` is the
Xcode Cloud alternative and is unverified against a real run.

## 3. Android: Google Play

One-time:

1. Create a Google Play Console developer account (one-time fee; new personal
   accounts must run a closed test with the required number of testers for the
   required period before production access. Check Play's current
   requirements, they change).
2. Create the app (package `me.fern.rumad2`). Fill the Policy section: privacy
   policy URL, Data safety form, content rating, target audience, ads
   declaration.
3. Generate the **upload key**: `./android_keystore.sh`
   ([android-signing.md](api-keys/android-signing.md)). Back the `.jks` and its
   password up somewhere durable and private; losing it means a key-reset
   request to Google.
4. Enroll in **Play App Signing** (default for new apps): Google holds the real
   app-signing key, and you only sign uploads with the key from step 3. The
   current script's key is labelled "test" in its header; for the real upload
   key, either accept it as the upload key or regenerate it with a proper
   `-dname` before the first upload (cheap now, a reset request later).

Per release:

```sh
pnpm tauri android build --aab          # signed via keystore.properties
# -> src-tauri/gen/android/app/build/outputs/bundle/universalRelease/*.aab
```

- [ ] Bump the version first (Play rejects a repeated `versionCode`).
- [ ] Upload the `.aab` to Testing -> Internal testing first (fast, no review),
      install from the Play link on a real device, log in, walk every screen.
- [ ] Promote to Closed/Open/Production; add release notes per locale.
- [ ] Confirm `targetSdk` (currently 36) satisfies Play's current
      target-API requirement.
- [ ] Keep the `.aab` plus Gradle's `mapping.txt` (R8) per release for crash
      deobfuscation.

CI later: decode `ANDROID_KEYSTORE_BASE64` to
`src-tauri/gen/android/app/release-keystore.jks`, write `keystore.properties`
from the other three secrets, then run the `--aab` command above; upload via
`r0adkll/upload-google-play` or `fastlane supply` with a Play service-account
JSON.

## 4. Desktop

- [ ] **macOS** (direct download): Developer ID Application cert + notarization
      secrets already wired in `build.yml` (`APPLE_CERTIFICATE`,
      `APPLE_SIGNING_IDENTITY`, `APPLE_ID`, `APPLE_PASSWORD`, `APPLE_TEAM_ID`).
      Unsigned DMGs trigger Gatekeeper warnings. Mac App Store is a separate
      cert/profile flow, not set up.
- [ ] **Windows**: `.msi`/`.exe` work unsigned (SmartScreen warning). Replace
      the CI self-signed MSIX cert before any Microsoft Store submission.
- [ ] **Linux**: no signing; verify the `.deb`/`.AppImage`/`.rpm` launch on a
      clean machine.

## 5. Cutting the release (current pipeline)

1. Land the version bump on `main`.
2. Create the `vN.N.N` release on Codeberg; its push-mirror brings the tag to
   GitHub, where `build.yml` builds, creates/publishes the GitHub release and
   copies the assets back (see the header of `build.yml`). Needs secret
   `CODEBERG_TOKEN` for the copy-back.
3. Smoke-test each installer from the release page.
4. Store uploads (§2, §3) are manual until the CI jobs above exist.

## 6. After submission

- [ ] Watch for review rejections (App Store Connect / Play Console email).
- [ ] Tag the commit that shipped each store build (store builds and the GitHub
      release should be the same commit).
- [ ] Store credentials (`.p12`, `.p8`, `.jks`, passwords) live in a password
      manager or secrets store, never in the repo (`.env`, `keystore.properties`
      and `*.jks` are gitignored; `updater.key` too).
