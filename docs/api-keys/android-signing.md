# Android release keystore

Without `rumad2_ui/android/key.properties`, release builds are signed with the
debug key. Android only installs an update signed with the same key as the
installed app, so a published key must never change.

## Obtaining it

```sh
./android_keystore.sh
```

This writes `rumad2_ui/android/app/release-keystore.jks` and
`rumad2_ui/android/key.properties` (both gitignored). Read the script's header
first: `--force` replaces the key. If you already have a release key, copy it
there instead of generating one. Back both files up somewhere private.

For Google Play, enroll in
[Play App Signing](https://developer.android.com/studio/publish/app-signing);
this keystore then becomes your upload key.

## Storing it in CI

```sh
base64 -w0 rumad2_ui/android/app/release-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD   # storePassword from key.properties
gh secret set ANDROID_KEY_ALIAS --body rumad2-release
gh secret set ANDROID_KEY_PASSWORD        # keyPassword from key.properties
```

Verify a build with `apksigner verify --print-certs <apk>`: it should not say
"Android Debug".
