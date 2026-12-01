# Release preflight

Credential how-tos are in [api-keys/](api-keys/README.md).

## Before tagging

- [ ] Keep `version:` in `rumad2_ui/pubspec.yaml` current for local and manual
      builds. Tagged CI builds use the tag instead (`vN.N.N` -> `N.N.N`, plus
      an optional `+BUILD`). The number after `+` is Android's version code:
      when there is no `+BUILD` in the tag, bump it here and keep it above 1000,
      the old app's. iOS uses the CI run number as its build number.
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

## Store follow-up

- **Google Play** needs a signed AAB: `flutter build appbundle`.
- **TestFlight**: tagged builds upload the signed IPA when the iOS signing and
  TestFlight secrets are set. Uploading does not add external testers or submit
  for review; do that in App Store Connect after the build finishes processing.
- Reviewers need working demo credentials or a video, since the app only fully
  works with a real UPRM student account. State that it's unofficial.
- Privacy answers: credentials and academic data go directly to
  `rumad.uprm.edu` over SSH. Confirm that's still true, and account for map
  tiles and iCloud sync, before answering.
- Answer the export-compliance question: the app uses SSH encryption.
