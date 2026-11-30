# cloudkit_sync

> **AI-generated:** this package was written by Claude (Anthropic), not by a
> human, and its Swift has not been compiled or run yet. Review it with that
> in mind before relying on it.

iCloud sync for class profiles: one CloudKit record per profile in the user's
private database, synced by `CKSyncEngine`. The Dart side
(`lib/sync/engine.dart`) does the merging; this plugin is just the store.

Sync only runs on iOS 17+ / macOS 14+. On older versions, other platforms, or
builds without the setup below, it reports itself unavailable and the app
keeps profiles on the device only.

## Layout

- `pigeons/messages.dart`: the Dart <-> Swift API. After editing it, run
  `dart run pigeon --input pigeons/messages.dart` here; it regenerates
  `lib/src/messages.g.dart` and `darwin/.../Messages.g.swift`.
- `darwin/cloudkit_sync/`: a Swift package (no podspec), shared by iOS and
  macOS. The app must build plugins with Swift Package Manager, which its
  Xcode projects already do.

## Turning it on

CloudKit crashes an app that uses it without the entitlement, so the plugin
does nothing until the `RumadCloudKitContainer` Info.plist key is set. Set it
in the same change as the entitlements.

1. In the Apple developer portal, create a CloudKit container, e.g.
   `iCloud.<your bundle id>`.
2. In Xcode, for the Runner target (iOS and macOS):
   - Signing & Capabilities → **iCloud** → check **CloudKit** and select the
     container.
   - iOS only: **Background Modes** → check **Remote notifications**, so
     changes from other devices arrive by push.
3. Add to both `ios/Runner/Info.plist` and `macos/Runner/Info.plist`:

   ```xml
   <key>RumadCloudKitContainer</key>
   <string>iCloud.your.container.id</string>
   ```

4. Run once in development, add a profile, then deploy the schema
   (`ClassProfile` records with `name` and `json` string fields) to
   production in the CloudKit console before shipping.

## How conflicts work

Each record carries CloudKit's change tag. If another device saved a profile
first, CloudKit rejects this device's save; the plugin keeps the server's
version and reports a conflict, and the Dart engine saves this device's copy
as "Name (2)" and tells the user.
