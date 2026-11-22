# Apple signing (macOS + iOS/TestFlight)

Two separate certificates, not interchangeable:

| Platform | Certificate | Consumed by |
| --- | --- | --- |
| macOS direct download (.dmg, notarized) | **Developer ID Application** | `build` job, `tauri-action` |
| iOS TestFlight / App Store | **Apple Distribution** + App Store Connect provisioning profile | `build-mobile` job, `tauri ios build --export-method app-store-connect` |

All secrets go in the **GitHub** repo the workflow runs on: Settings ->
Secrets and variables -> Actions. Every one is optional -- unset, the
corresponding job falls back to an unsigned build.

The team ID is deliberately not committed anywhere. `scripts/inject-apple-team.sh`
writes it into `gen/apple/rumad-2.xcodeproj` at build time from
`APPLE_DEVELOPMENT_TEAM` (GitHub: the `APPLE_TEAM_ID` secret; Xcode Cloud: a
secret `DEVELOPMENT_TEAM` workflow environment variable; locally: export
`APPLE_DEVELOPMENT_TEAM` in your shell). It must be the same team the
certificates below belong to. If you set the team in Xcode's Signing &
Capabilities UI, don't commit the resulting `project.pbxproj` change.

## One-time Apple setup

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/).
   Team ID: developer.apple.com/account -> Membership details.
2. developer.apple.com -> Certificates, IDs & Profiles -> Identifiers -> +
   -> App ID `me.fern.rumad2`.
3. App Store Connect -> Apps -> + -> new iOS app with that bundle ID
   (TestFlight uploads fail without an app record).
4. App Store Connect -> Users and Access -> Integrations -> App Store
   Connect API -> + (role: App Manager). Download the `.p8` (only
   downloadable once); note the Key ID and Issuer ID.

## macOS (Developer ID, notarized)

1. Xcode -> Settings -> Accounts -> team -> Manage Certificates -> + ->
   **Developer ID Application** (Account Holder only).
2. Export it with its private key as a `.p12`:
   `security export -k login.keychain-db -t identities -f pkcs12 -P '<p12 password>' -o DeveloperID.p12`
   (exports every identity in the keychain -- or use Keychain Access ->
   right-click the one cert -> Export).
3. Secrets:
   - `APPLE_CERTIFICATE` -- `base64 -i DeveloperID.p12`
   - `APPLE_CERTIFICATE_PASSWORD` -- the `.p12` password
   - `APPLE_SIGNING_IDENTITY` -- exact string from
     `security find-identity -v -p codesigning`, e.g.
     `Developer ID Application: Name (TEAMID)`
   - `APPLE_ID` / `APPLE_PASSWORD` -- Apple ID email + an app-specific
     password (account.apple.com -> Sign-In and Security)
   - `APPLE_TEAM_ID` -- the 10-character Team ID

## iOS -> TestFlight (GitHub Actions)

1. Xcode -> Manage Certificates -> + -> **Apple Distribution**, export as
   `.p12`.
2. developer.apple.com -> Profiles -> + -> **App Store Connect** ->
   `me.fern.rumad2` -> that certificate -> download `.mobileprovision`.
3. Secrets:
   - `IOS_CERTIFICATE` -- `base64 -i Distribution.p12`
   - `IOS_CERTIFICATE_PASSWORD` -- the `.p12` password
   - `IOS_MOBILE_PROVISION` -- `base64 -i profile.mobileprovision`
   - `APPLE_TEAM_ID` -- shared with macOS above
   - `APPLE_API_KEY_ID`, `APPLE_API_ISSUER` -- from setup step 4
   - `APPLE_API_KEY_P8` -- the `.p8` file's contents
4. Publish a release: the job builds with `--build-number <run number>`
   (App Store Connect rejects reused build numbers) and uploads the `.ipa`
   with `xcrun altool`.

## iOS -> TestFlight (Xcode Cloud, alternative)

`gen/apple/ci_scripts/ci_post_clone.sh` installs Rust/Node and builds
`dist/` (it must stay executable -- Xcode Cloud silently skips it
otherwise). In Xcode: Integrate -> Create Workflow -> Archive
(`rumad-2_iOS`, iOS) -> distribution App Store Connect -> post-action
TestFlight. Under the workflow's Environment, add `DEVELOPMENT_TEAM` (mark
it Secret) with the team ID. Signing is otherwise cloud-managed.
