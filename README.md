<p align="center">
  <img src="assets/icon/app_icon.png" width="120" alt="Post-it Notes app icon">
</p>

# Post-it Notes v2

English | [简体中文](README.zh-CN.md)

> Pin life and ideas where they matter most.

A fully offline Android notes app: paper-style sticky notes, categories and
tags, search and favorites, trash, images, handwriting doodles, and stickers
and stamps you can put on a note.

## Screenshots

<p align="center">
  <img src="docs/screenshots/screenshot-1.jpg" width="44%" alt="Post-it Notes screen 1">
  &nbsp;&nbsp;
  <img src="docs/screenshots/screenshot-2.jpg" width="44%" alt="Post-it Notes screen 2">
</p>

---

## Features

| Module | Details |
|---|---|
| **Notes** | Four categories, tags, search, favorites, pinning, trash, images, handwriting |
| **Appearance** | 4 scene themes, 6 paper colors, Chinese / English UI |
| **Decoration** | Stickers and stamps: star, flower, clover, done, important, idea... up to 6 per note |
| **Garden** | Tag constellation, mood calendar heatmap, monthly recap |
| **Privacy** | Fully offline. No internet permission in the manifest. Data stays on the device. |

---

## Quick start

```powershell
flutter pub get
flutter test
flutter run
```

Build:

```powershell
flutter build apk --release
```

See [docs/构建.md](docs/构建.md) for the full guide.

---

## Project structure

```
lib/
├─ core/          constants, theme, utilities, shared widgets
├─ data/
│  ├─ db/         SQLite schema and migrations
│  ├─ models/     entities, query filters, decoration model
│  └─ repositories/  abstract interfaces + SQLite implementations
├─ features/      home / notes / editor / garden / profile / settings / trash
├─ providers/     Riverpod state, split by domain
├─ app.dart
└─ main.dart
```

Dependency direction: `features → providers → data → core`.

---

## Quality

| Metric | Value |
|---|---|
| Static analysis | `flutter analyze` reports no issues |
| Automated tests | 56 passing |
| Minimum Android | Set by Flutter's `minSdkVersion` (Android 7.0 / API 24) |
| Network permission | None |

---

## Known limitations

- **Release builds are still signed with the debug key.** No production
  keystore is configured, so the app is not ready for store submission.
- No cloud sync or cross-device migration. Data lives only on the device.
- Tags are display-only for now; there is no edit or filter entry point yet.

---

## Documentation

| Document | Contents |
|---|---|
| [架构.md](docs/架构.md) | Layering, providers, data flow |
| [构建.md](docs/构建.md) | From zero to APK |

---

## License

- Project code: [MIT](LICENSE)
- "Post-it" is a trademark of 3M. This project is not affiliated with 3M.
