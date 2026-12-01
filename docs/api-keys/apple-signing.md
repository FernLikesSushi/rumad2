# Apple signing (macOS and iOS)

| Platform | Certificate |
| --- | --- |
| macOS direct download (.dmg, notarized) | **Developer ID Application** |
| iOS TestFlight / App Store | **Apple Distribution** and an App Store Connect provisioning profile |

## One-time setup

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/).
2. Register the App ID `me.fern.rumad2` under Certificates, IDs & Profiles.
3. Create each certificate (Xcode -> Settings -> Accounts -> Manage
   Certificates) and export it with its private key as a `.p12`.

## macOS secrets

- `APPLE_CERTIFICATE`: `base64 -i DeveloperID.p12`
- `APPLE_CERTIFICATE_PASSWORD`: the `.p12` password
- `APPLE_SIGNING_IDENTITY`: from `security find-identity -v -p codesigning`
- `APPLE_TEAM_ID`: the 10-character team ID
- `APPLE_ID` and `APPLE_PASSWORD` (an app-specific password): for notarizing
- `MACOS_PROVISION_PROFILE` (optional): base64 of a Developer ID profile with
  iCloud key-value storage

## iOS secrets

- `IOS_CERTIFICATE`: `base64 -i Distribution.p12`
- `IOS_CERTIFICATE_PASSWORD`: the `.p12` password
- `IOS_MOBILE_PROVISION`: base64 of the `.mobileprovision`, with iCloud
  key-value storage (the app claims `Runner/Runner.entitlements`)
- `APPLE_TEAM_ID`: shared with macOS

### TestFlight secrets

Tag builds upload the signed IPA to TestFlight with the App Store Connect API
key already used by the old Tauri workflow:

- `APPLE_API_KEY_ID`: the key ID
- `APPLE_API_ISSUER`: the issuer ID
- `APPLE_API_KEY_P8`: the raw contents of `AuthKey_<key ID>.p8` (not base64)

The key needs the Developer role and access to this app. Uploading makes the
build available in App Store Connect. After Apple finishes processing, select
the build in TestFlight for internal or external testers. The workflow does not
submit for review or change tester groups.

## CloudKit

Profile sync uses CloudKit, which the entitlements above don't cover. See
`rumad2_ui/packages/cloudkit_sync/README.md`.
