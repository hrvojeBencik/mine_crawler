# Mine Crawler

Minesweeper that never ends. An infinite, procedurally generated minefield split into six biomes that get
more dangerous the further you dig, with power-ups, daily and weekly challenges, unlockable skins and a
classic mode. Built with Flutter, live on iPhone and Android.

[App Store](https://apps.apple.com/app/id6760539827) ·
[Google Play](https://play.google.com/store/apps/details?id=dev.hrvojebencik.mine_crawler) ·
[Website](https://hrvojebencik.github.io/mine-crawler/)

<p>
  <img src="docs/screenshots/01.webp" width="160" alt="Infinite minesweeper">
  <img src="docs/screenshots/02.webp" width="160" alt="Six biomes with rising danger">
  <img src="docs/screenshots/03.webp" width="160" alt="Collect power-ups">
  <img src="docs/screenshots/04.webp" width="160" alt="Daily and weekly challenges">
  <img src="docs/screenshots/05.webp" width="160" alt="Unlock cell skins">
</p>

## What is in the game

- An infinite board generated chunk by chunk around the player, with six biomes from Grasslands to the Deep Abyss
- Hazards that arrive with depth: mine clusters, hot cells and shadow mines that don't count toward the numbers
- Six power-ups (Scanner, Shield, Medkit, Magnet, Double Score, Score Gem) with a limited inventory
- Daily and weekly challenges, streak rewards, achievements and lifetime statistics
- Six unlockable cell skins, a classic mode in four board sizes, and save and resume for every run
- Leaderboards, AdMob ads, a RevenueCat subscription, local notifications, Firebase Analytics and Crashlytics

## How the infinite board works

The engine lives in [`lib/features/game/domain/engine/game_engine.dart`](lib/features/game/domain/engine/game_engine.dart)
and is plain Dart with no Flutter dependency.

- **Deterministic chunks.** The world is split into 8×8 chunks. Each chunk's RNG is seeded from the run seed and the
  chunk coordinates, so any chunk can be dropped from memory and regenerated identically later. Runs are shareable by seed.
- **Smooth biome borders.** Mine density blends across a band near each zone boundary, and a cellular-automata
  majority pass smooths the zone map so biomes don't meet in hard straight lines.
- **Versioned generation.** A `generatorVersion` is stored with each save, so changing the algorithm never
  rewrites the board of a run that is already in progress.
- **Fair first click.** Mines removed by first-click safety are tracked and persisted, so they stay removed when their
  chunk is regenerated after pruning or a reload.
- **Cascades across chunks.** Flood-fill reveal and chording work across chunk edges. At zone boundaries a cascade
  "scouts" one extra ring so the player gets a peek into the next biome.

## Architecture

Clean Architecture, one folder per feature, each split into `data`, `domain` and `presentation`.

| Layer | What it uses |
|---|---|
| State | `flutter_bloc`, immutable state and events with `freezed` |
| Dependency injection | `get_it` + `injectable` (generated) |
| Navigation | `auto_route` (generated, type-safe) |
| Storage | Hive for game state, settings and progress; works fully offline |
| Backend | Firebase Auth, Firestore (leaderboards), Remote Config, Analytics, Crashlytics |
| Monetisation | `google_mobile_ads`, RevenueCat (`purchases_flutter`) |

```
lib/
├── app/          # app widget, DI setup, router
├── core/         # theme, services (ads, analytics, sound, notifications, remote config), shared widgets
└── features/     # achievements, daily_challenge, game, leaderboard, skins, statistics, streak_rewards, subscription, ...
```

`test/contrast_test.dart` checks that every cell skin keeps at least a 3:1 WCAG contrast between revealed and
unrevealed cells.

## Running it

Requires Flutter (Dart 3.11+) with Xcode and/or the Android SDK.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed, injectable, auto_route
flutter run
```

The Firebase project is already configured in `lib/firebase_options.dart`. RevenueCat keys in
`lib/core/constants/app_constants.dart` are placeholders, so purchases are inactive in a local build.

## License

Copyright 2026 Hrvoje Bencik. All rights reserved. The source is public to show how the game is built;
it is not licensed for reuse.
