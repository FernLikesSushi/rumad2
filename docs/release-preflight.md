# Release preflight

Credential how-tos are in [api-keys/](api-keys/README.md).

## Before tagging

- [ ] Bump `version:` in `rumad2_ui/pubspec.yaml`. Packages take their version
      from it, not from the tag. The number after `+` is Android's version code:
      it must increase every release and exceed 1000, the old app's.
- [ ] `cargo test --workspace`, `dart analyze lib test` and `flutter test` pass.
- [ ] Signing secrets are set. Without them CI publishes unsigned or
      debug-signed packages.
- [ ] Both locales, the Terms of Service and the UPRM non-affiliation
      disclaimer are current.

## Cutting the release

1. Land the version bump on `main`.
2. Create the `vN.N.N` release on Codeberg. Its push-mirror brings the tag to
   GitHub, where `flutter-packaging.yml` builds, publishes the GitHub release
   and copies the files back (needs `CODEBERG_TOKEN`).
3. Install each package from the release page and walk the main screens.

## Stores (manual, not set up in CI)

- **Google Play** needs a signed AAB: `flutter build appbundle`.
- **App Store / TestFlight**: the iOS CI job is commented out. Build with
  `flutter build ipa` on a Mac.
- Reviewers need working demo credentials or a video, since the app only fully
  works with a real UPRM student account. State that it's unofficial.
- Privacy answers: credentials and academic data go directly to
  `rumad.uprm.edu` over SSH. Confirm that's still true, and account for map
  tiles and iCloud sync, before answering.
- Answer the export-compliance question: the app uses SSH encryption.
