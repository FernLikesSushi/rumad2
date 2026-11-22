# Apple Developer certificate & team

Signs `pnpm tauri ios build` for a real device, TestFlight, or App Store
target. `build.yml`'s `build-mobile` job currently runs
`tauri ios build --no-sign` instead (`continue-on-error: true`, since it's
unverified against a real macOS/Xcode run) -- good enough to prove the app
still builds, not something installable outside the simulator.

## Obtaining it

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/)
   (paid, individual or organization account).
2. **Find your Team ID**: [developer.apple.com/account](https://developer.apple.com/account) ->
   Membership details -> Team ID (a 10-character alphanumeric string). This
   is what `TAURI_APPLE_DEVELOPMENT_TEAM` needs.
3. **Create a signing certificate**: Xcode -> Settings -> Accounts -> your
   team -> Manage Certificates -> + -> "Apple Distribution" (App
   Store/TestFlight) or "Apple Development" (device testing only). Xcode
   generates the private key and certificate together.
4. **Export it as a `.p12`**: Keychain Access -> My Certificates -> find
   the certificate Xcode just created -> right-click -> Export -> save as
   `.p12` with a password. This bundles the private key, which is why it
   needs a password and must never be committed.
5. **Provisioning profile**: usually not needed as a separate secret --
   Xcode's "Automatically manage signing" (which `tauri ios build` relies
   on by default) fetches/creates one from the account the certificate
   came from, as long as the CI keychain has that certificate installed.

## Which certificate for which target

| Target | Certificate | Export method |
| --- | --- | --- |
| Device testing | Apple Development | `debugging` |
| TestFlight / App Store | Apple Distribution | `app-store-connect` |
| macOS direct download | Developer ID Application (used by `tauri-action`) | n/a |

`gen/apple/ExportOptions.plist` currently says `debugging`; for store
builds pass `--export-method app-store-connect` to `pnpm tauri ios build`.

## App Store Connect API key (for uploads)

Uploading a build needs an API key, separate from the certificate: App
Store Connect -> Users and Access -> Integrations -> App Store Connect API
-> generate a key (role *App Manager*). Download the `.p8` (only possible
once) and note the Key ID and Issuer ID.

## Storing it

These are **GitHub** Actions secrets (CI runs on GitHub; Codeberg only
mirrors, see `.forgejo/workflows/README.md`): repo -> **Settings ->
Secrets and variables -> Actions -> New repository secret**.

Base64-encode the `.p12` --

```sh
base64 -w0 DistributionCert.p12
```

-- and store, using the names `build.yml` already reads:

- `APPLE_CERTIFICATE` -- that base64 output.
- `APPLE_CERTIFICATE_PASSWORD` -- the `.p12` export password.
- `APPLE_SIGNING_IDENTITY` -- the certificate's common name, e.g.
  `Apple Distribution: Name (TEAMID)`.
- `APPLE_TEAM_ID` -- the 10-character Team ID.
- `APPLE_ID` / `APPLE_PASSWORD` -- Apple ID email and an app-specific
  password (macOS notarization only).

For store uploads (no workflow job consumes these yet; names are the
proposal in `docs/release-preflight.md`):

- `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`
- `APP_STORE_CONNECT_KEY_P8` -- contents of the `.p8` file.

The Tauri CLI reads the team as `APPLE_DEVELOPMENT_TEAM`; map it from
`APPLE_TEAM_ID` in the workflow `env`.

## Making the distribution key and adding it to CI (checklist)

1. On a Mac: Xcode -> Settings -> Accounts -> Manage Certificates -> + ->
   **Apple Distribution**; export the `.p12` from Keychain Access.
2. Add the secrets above. With `gh`:

   ```sh
   base64 -i DistributionCert.p12 | gh secret set APPLE_CERTIFICATE
   gh secret set APPLE_CERTIFICATE_PASSWORD
   gh secret set APPLE_TEAM_ID --body <TEAMID>
   base64 -i AuthKey_<KEY_ID>.p8 | gh secret set APP_STORE_CONNECT_KEY_P8
   gh secret set APP_STORE_CONNECT_KEY_ID --body <KEY_ID>
   gh secret set APP_STORE_CONNECT_ISSUER_ID --body <ISSUER_ID>
   ```

3. In `build.yml`'s iOS leg, import the certificate into a temporary keychain,
   then run `./ios_release.sh` instead of `tauri ios build --no-sign`:

   ```yaml
   - name: Import Apple certificate
     if: matrix.platform == 'ios'
     env:
       CERT_B64: ${{ secrets.APPLE_CERTIFICATE }}
       CERT_PW: ${{ secrets.APPLE_CERTIFICATE_PASSWORD }}
     run: |
       kc="$RUNNER_TEMP/ci.keychain-db"; pw=$(uuidgen)
       security create-keychain -p "$pw" "$kc"
       security set-keychain-settings -lut 21600 "$kc"
       security unlock-keychain -p "$pw" "$kc"
       echo "$CERT_B64" | base64 -d > "$RUNNER_TEMP/cert.p12"
       security import "$RUNNER_TEMP/cert.p12" -P "$CERT_PW" -A -t cert -f pkcs12 -k "$kc"
       security set-key-partition-list -S apple-tool:,apple: -k "$pw" "$kc"
       security list-keychains -d user -s "$kc" login.keychain-db

   - name: Build and upload to TestFlight
     if: matrix.platform == 'ios'
     env:
       APPLE_DEVELOPMENT_TEAM: ${{ secrets.APPLE_TEAM_ID }}
       APP_STORE_CONNECT_KEY_ID: ${{ secrets.APP_STORE_CONNECT_KEY_ID }}
       APP_STORE_CONNECT_ISSUER_ID: ${{ secrets.APP_STORE_CONNECT_ISSUER_ID }}
       KEY_P8_B64: ${{ secrets.APP_STORE_CONNECT_KEY_P8 }}
     run: |
       mkdir -p ~/.private_keys
       echo "$KEY_P8_B64" | base64 -d > ~/.private_keys/AuthKey_${APP_STORE_CONNECT_KEY_ID}.p8
       ./ios_release.sh
   ```

   The `.p8` secret here is the base64 of the file (step 2), so the proposal
   above in "Storing it" ("contents of the `.p8`") means the base64 form.
   Bump the build number (`bundle.iOS.bundleVersion`) before each run;
   App Store Connect rejects a repeated one.
