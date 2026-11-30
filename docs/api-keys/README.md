# API keys & signing credentials

Every third-party key or signing credential the build can use. CI builds
without them, unsigned or debug-signed, and never gives them to pull
requests.

| Credential | Used for | Guide |
| --- | --- | --- |
| Google Maps Platform API key | The Android map | [google-maps.md](google-maps.md) |
| Android release keystore | Signing release APKs | [android-signing.md](android-signing.md) |
| Apple certificates and profiles | Signing and notarizing macOS and iOS builds | [apple-signing.md](apple-signing.md) |
| Windows code signing certificate | Not wired up yet | [windows-signing.md](windows-signing.md) |
| `CODEBERG_TOKEN` | Copying release files to Codeberg (repository write scope) | -- |

Store secrets under the GitHub repo's **Settings -> Secrets and variables ->
Actions**. For cutting a release, see
[../release-preflight.md](../release-preflight.md).
