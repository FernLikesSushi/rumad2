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

Tag builds upload the signed IPA to TestFlight with an App Store Connect API
key. Create a key with the Developer role in Users and Access -> Keys, then set:

- `APP_STORE_CONNECT_KEY_ID`: the key ID shown next to the key
- `APP_STORE_CONNECT_ISSUER_ID`: the issuer ID from the same page
- `APP_STORE_CONNECT_API_KEY_BASE64`: `base64 -i AuthKey_<key ID>.p8`

Uploading makes the build available in App Store Connect. After Apple finishes
processing, select the build in TestFlight for internal or external testers.
The workflow does not submit for review or change tester groups.

## CloudKit

Profile sync uses CloudKit, which the entitlements above don't cover. See
`rumad2_ui/packages/cloudkit_sync/README.md`.
