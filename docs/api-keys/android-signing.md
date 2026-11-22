# Android release keystore

Signs `pnpm tauri android build --apk`/`--aab` release output. Without it,
`gen/android/app/build.gradle.kts`'s `release` build type has no
`signingConfig`, producing an unsigned APK real devices refuse to install
("App not installed") and that the Play Console won't accept either.
Debug builds (what `build.yml`'s `build-mobile` job currently runs, via
`--debug`) don't need this -- the Android Gradle Plugin auto-signs those
with its own throwaway debug keystore.

## Obtaining it

There's no external account/portal for this one -- you generate the
keystore yourself. The repo already has a script for it:

```sh
./android_keystore.sh
```

This creates `src-tauri/gen/android/app/release-keystore.jks` and
`src-tauri/gen/android/keystore.properties` (both gitignored -- see
`gen/android/.gitignore`/`app/.gitignore`), with a random 32-character
store/key password. Read the script's own header comment before running it
against a device you care about: re-running with `--force` invalidates any
existing install signed with the old key (Android refuses to install an
update whose signature doesn't match what's already on the device).

As written, the script's key is a throwaway test key (its `-dname` says
"RUMAD 2 Dev"). For the Play Store, enroll in Play App Signing (the default
for new apps): Google holds the real app-signing key and this keystore
becomes your **upload key**. Decide *before the first upload* whether to
keep it as the upload key or regenerate it with a proper `-dname`; changing
it afterwards needs a key-reset request to Google. Either way, back up the
`.jks` and its password somewhere durable and private. See Google's
[app signing docs](https://developer.android.com/studio/publish/app-signing).

Play needs an **AAB**, not an APK: `pnpm tauri android build --aab`
(output under `src-tauri/gen/android/app/build/outputs/bundle/`).

## Storing it

`build-mobile`'s existing job doesn't consume any of this yet, it only runs
`--debug` builds. To sign a release build in CI (**GitHub** Actions
secrets: repo -> **Settings -> Secrets and variables -> Actions**; CI runs
on GitHub, Codeberg only mirrors), base64-encode the
keystore --

```sh
base64 -w0 src-tauri/gen/android/app/release-keystore.jks
```

-- and store four secrets, one per name below:

- `ANDROID_KEYSTORE_BASE64` -- that base64 output.
- `ANDROID_KEYSTORE_PASSWORD` -- the `storePassword` from
  `keystore.properties`.
- `ANDROID_KEY_ALIAS` -- `rumad2-release`.
- `ANDROID_KEY_PASSWORD` -- the `keyPassword` from `keystore.properties`
  (identical to `storePassword` here, since PKCS12 keystores only support
  one password for both).

## Making the release key and adding it to CI (checklist)

1. `./android_keystore.sh` (add `--force` only before the first upload;
   see above). Back up the `.jks` and `keystore.properties` somewhere
   private and durable.
2. Add the four secrets above to GitHub (**Settings -> Secrets and
   variables -> Actions**). From a terminal with `gh`:

   ```sh
   base64 -w0 src-tauri/gen/android/app/release-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
   gh secret set ANDROID_KEYSTORE_PASSWORD   # value from keystore.properties
   gh secret set ANDROID_KEY_ALIAS --body rumad2-release
   gh secret set ANDROID_KEY_PASSWORD        # same value as the store password
   ```

3. In `build.yml`'s `build-mobile` job, replace the debug build step with a
   release one (the Gradle config reads `keystore.properties`, so the
   step only has to recreate that file and the keystore):

   ```yaml
   - name: Restore Android signing key
     if: matrix.platform == 'android'
     env:
       KEYSTORE_B64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
       STORE_PW: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
       KEY_ALIAS: ${{ secrets.ANDROID_KEY_ALIAS }}
       KEY_PW: ${{ secrets.ANDROID_KEY_PASSWORD }}
     run: |
       d=src-tauri/gen/android
       echo "$KEYSTORE_B64" | base64 -d > $d/app/release-keystore.jks
       printf 'storeFile=app/release-keystore.jks\nstorePassword=%s\nkeyAlias=%s\nkeyPassword=%s\n' \
         "$STORE_PW" "$KEY_ALIAS" "$KEY_PW" > $d/keystore.properties

   - name: Build Android AAB + APK (release, signed)
     if: matrix.platform == 'android'
     run: pnpm tauri android build --aab --apk
   ```

   Also update the upload steps' paths (`.../outputs/bundle/**/*.aab`,
   `.../outputs/apk/**/*.apk`). Skip the restore step when the secret is
   empty (e.g. forks) or the build falls back to unsigned.
4. Verify locally first: `apksigner verify --print-certs <apk>` should show
   the release certificate, not "Android Debug".
