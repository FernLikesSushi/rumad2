# RUMAD 2 UI

Flutter frontend for RUMAD 2, connected to the Rust SSH/TUI bridge in
`librumad2`. The app provides a modern session view, class profiles, campus
maps, localization, and offline-first saved profile data.

## Run

```sh
flutter pub get
flutter run
```

From the repository root, validate the Rust workspace with:

```sh
cargo test --workspace
```
