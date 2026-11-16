# Mine Crawler v1.3.0 — Store Listing and Release

Version 1.3.0, build 10. The listing text for every language lives in `store/locales/*.json`
(16 files, English is `en-US.json`); this file only records what changed and how to publish.

## What changed in the listing

- Name: "Mine Crawler" → "Mine Crawler: Minesweeper" (localized: Démineur, Buscaminas, Сапёр, 扫雷, ...)
- Subtitle: "Infinite Minesweeper Roguelike" → "Endless Roguelike Logic Puzzle"
- Keywords no longer repeat words from the name and subtitle
- Promotional text filled in (it was empty)
- 15 translations added. The game itself is English; each translated description ends by saying so.

## What changed in the app

- Every share (run picture, daily and weekly result, Settings) ends with https://hrvojebencik.github.io/mine-crawler/
- Rating prompt: 30 days between asks (was 60), new trigger after a personal best in adventure mode
  from the 5th run on; "Rate Mine Crawler" row in Settings opens the store page
- Settings: "Share with a friend" and a "More games" section fed by
  https://hrvojebencik.github.io/games.json (hidden while the list has no other game)
- Fix: removing a flag from a mine takes back the correct-flag credit, so "flag N mines" goals
  cannot be finished on one mine
- iOS builds use CocoaPods only (`enable-swift-package-manager: false`); purchases_flutter 11

## Publishing

```sh
python3 tools/store/publish.py check                      # length limits
flutter build ipa --release --export-options-plist=...     # then upload, see below
python3 tools/store/publish.py appstore 1.3.0             # texts + newest build + submit
flutter build appbundle --release                          # needs android/key.properties
python3 tools/store/publish.py play build/app/outputs/bundle/release/app-release.aab 1.3.0
```

Credentials are outside the repository: `~/.appfactory/` (App Store Connect key, Play service
account) and `android/key.properties` (upload keystore; git-ignored).
