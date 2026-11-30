# Google Maps Platform API key

Powers the Android map (`platform_maps_flutter`, **Maps SDK for Android**).
iOS uses Apple Maps and desktop uses OpenStreetMap, so neither needs a key.

## Obtaining it

1. In the [Google Cloud Console](https://console.cloud.google.com/), create or
   reuse a project.
2. **APIs & Services -> Library**: enable `Maps SDK for Android`.
3. **APIs & Services -> Credentials -> Create credentials -> API key.**
4. Restrict the key: API restriction to that SDK, and an *Android app*
   restriction with package name `me.fern.rumad2` and the SHA-1 of the signing
   key. Add a budget alert. The key ships inside the app, so assume it's public.

## Storing it

Locally: `VITE_GOOGLE_MAPS_API_KEY` in the repo-root `.env` (see
`.env.example`). The `VITE_` prefix is historical.

CI: a GitHub Actions secret with the same name.
