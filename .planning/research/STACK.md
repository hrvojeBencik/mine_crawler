# Stack Research

**Domain:** Flutter mobile minesweeper-exploration game (v1.2.0 — Engagement & Game Feel)
**Researched:** 2026-03-26
**Confidence:** HIGH (all additions verified against pub.dev current versions + official docs)

---

## Context

This is NOT a greenfield stack decision. The existing stack is fixed and validated:

> Flutter (latest stable) + Dart 3.11 + Clean Architecture + BLoC/GetIt/Injectable + Freezed + Hive + Firebase + RevenueCat + Google AdMob + audioplayers 6.6.0 + flutter_animate 4.5.2 + share_plus 10.1.4

This document covers **additive decisions only** for the seven v1.2.0 feature areas:

1. Cascade combo counter with escalating visual/audio feedback
2. Sequential cell reveal animation
3. Complete audio system (SFX + biome ambient tracks)
4. Streak rewards system (BLoC wiring + game integration)
5. Share-your-run card generation
6. Rewarded ads for second chance (undo mine tap)
7. Interactive tutorial replacing onboarding slides

**Bottom line up front:** Zero new pub.dev dependencies are required. Every feature is achievable with the existing stack plus targeted use of already-integrated packages. The sections below explain the approach for each feature area and what NOT to add.

---

## Recommended Stack

### Core Technologies (existing — do not change)

| Technology | Version | Purpose | Notes |
|------------|---------|---------|-------|
| Flutter | latest stable | UI framework | All features built on this |
| Dart | 3.11.0+ | Language | Sealed classes, patterns in use |
| flutter_bloc | ^9.1.1 | State management | GameBloc owns all game-feel state |
| freezed | ^3.0.0 | Immutable entities | GameState, combo/streak entities |
| hive_flutter | ^1.1.0 | Local persistence | Tutorial seen flag, streak rewards |
| flutter_animate | ^4.5.2 | Animations | Combo counter, sequential reveal |
| audioplayers | ^6.6.0 | Audio playback | Already integrated, SFX + ambient |
| google_mobile_ads | ^7.0.0 | Rewarded ads | Already integrated, undo mechanic |
| share_plus | ^10.1.4 | Native share sheet | Already integrated, share card |

---

## Feature-by-Feature Stack Decisions

### 1. Cascade Combo Counter (Visual)

**Approach: `flutter_animate` + `CustomPainter` + `AnimationController`**

The existing `flutter_animate` 4.5.2 package already supports chaining effects:
`.scale()`, `.fadeIn()`, `.shimmer()`, `.shake()`. This is sufficient to drive the combo counter widget without any new dependency.

**Pattern:**
- Add `cascadeComboCount` and `cascadeComboActive` fields to `GameState` (Freezed)
- `GameBloc` increments the combo counter on each cell in a cascade sweep, resets on non-cascade tap
- A new `CascadeComboDisplay` widget in `game_hud.dart` uses `AnimatedSwitcher` for number changes and `flutter_animate` for escalating punch-in effects (scale amplitudes indexed to combo level: 5×, 10×, 20×)
- Particle burst effect (cells sparkling on reveal): use `CustomPainter` with a small particle list driven by an `AnimationController` in `CellWidget` — no external particle library needed

**Why no external particle library (e.g., `newton`, `particles_flutter`):**
- The combo cells are tile-sized (~44px) — particle counts of 6–12 per cell are enough for "pop" feel
- A 15-line `CustomPainter` with a `List<_Particle>` + `AnimationController` delivers exactly this
- External particle packages add binary weight and lifecycle complexity for zero behavioral gain at this scale
- `newton` package (v0.6.6) is physics-based and overkill for simple screen-space bursts

**Confidence:** HIGH — `flutter_animate` effects verified in official docs; `CustomPainter` approach is Flutter-native.

---

### 2. Sequential Cell Reveal Animation

**Approach: Staggered `flutter_animate` delays computed from BFS wave order**

During a cascade reveal, `GameEngine.revealCells()` returns cells in BFS order. Use their list index as stagger delay input.

**Pattern:**
- `GameBloc` emits a `cascadeRevealCells: List<CellPosition>` list alongside the board update (new GameState field)
- `GameBoard` renders each cell in `cascadeRevealCells` with:
  ```dart
  CellWidget(...)
    .animate(delay: (index * 30).ms)
    .scale(begin: 0.7, end: 1.0, curve: Curves.easeOutBack, duration: 180.ms)
    .fadeIn(duration: 120.ms)
  ```
- For cascades > 50 cells: cap the per-cell delay at 800ms total (i.e., `delay: min(index * 30, 800).ms`) to prevent long-tail animations feeling sluggish

**Why not a new animation library:**
- `flutter_animate`'s stagger API using `.delay()` is purpose-built for this pattern
- The effect is purely declarative — no state machine needed beyond the list ordered by BFS wave

**Confidence:** HIGH — `flutter_animate` staggered effects are its primary use case; verified in gskinner official docs.

---

### 3. Complete Audio System (SFX + Biome Ambient)

**Approach: `AudioPool` (from `audioplayers` 6.6.0) for SFX + single `AudioPlayer` for ambient**

`audioplayers` 6.6.0 ships `AudioPool` built-in. `AudioPool.createFromAsset(path, maxPlayers: N)` pre-loads an asset into N concurrent `AudioPlayer` slots — eliminating the first-play latency and enabling overlapping sounds for rapid cascade reveals.

**Existing `SoundService` gap:** The current implementation maps `GameSound` enum values only to haptic patterns — no actual audio files are played. The architecture (the enum, the `play()` method, the `AudioPlayer` for ambient) is correct and complete. The gap is:
1. No `.mp3`/`.ogg` audio files in `assets/audio/`
2. No `AudioPool` instances for SFX (each sound fires a single haptic; concurrent cascade ticks will collide if not pooled)

**Recommended SoundService changes (no new package):**
- Add one `AudioPool` per high-frequency SFX (cellReveal, cascadeReveal, streakTick): `maxPlayers: 4`
- Add one `AudioPlayer` per low-frequency SFX (mineExplosion, achievement, etc.): `maxPlayers: 1`
- Ambient: existing `_ambientPlayer` is correct; add volume fade via `_ambientPlayer.setVolume()` tween on zone transition
- Keep `SoundService.play()` synchronous — call pool's `start()` without await to avoid BLoC handler blocking

**Audio asset pipeline (tool recommendations, not Flutter packages):**

| Tool | Purpose | Cost |
|------|---------|------|
| jsfxr (https://sfxr.me/) | Browser-based retro SFX generator — generates cellReveal, flagPlace, mineExplosion, etc. in seconds | Free |
| Bfxr (https://iznaut.itch.io/bfxr) | Desktop SFX generator (more parameters) — good for streakMilestone, zoneEnter | Free |
| freesound.org | CC-licensed ambient loops (grasslands, cave, fire, abyss) — search for "ambience loop" | Free (requires account) |
| itch.io CC0 audio packs | Kenney.nl / similar packs with pre-made game SFX and ambient music | Free (CC0) |
| Audacity | Normalize, trim, export to MP3/OGG | Free |

**Naming convention for assets/audio/:**
```
assets/audio/
  sfx_cell_reveal.mp3
  sfx_cascade_reveal.mp3
  sfx_flag_place.mp3
  sfx_flag_remove.mp3
  sfx_mine_explosion.mp3
  sfx_shield_absorb.mp3
  sfx_streak_tick.mp3
  sfx_streak_milestone.mp3
  sfx_streak_break.mp3
  sfx_loot_pickup.mp3
  sfx_power_up_activate.mp3
  sfx_zone_enter.mp3
  sfx_achievement.mp3
  sfx_daily_complete.mp3
  sfx_button_tap.mp3
  sfx_run_over.mp3
  ambient_grasslands.mp3
  ambient_dustlands.mp3
  ambient_crystal.mp3
  ambient_magma.mp3
  ambient_abyss.mp3
  ambient_deep_abyss.mp3
```

File size target: SFX ≤ 50KB each (short transients, 22kHz OK). Ambient ≤ 800KB each (loopable, 44kHz stereo).

**pubspec.yaml:** `assets/audio/` is already declared — no change needed.

**Confidence:** HIGH — `AudioPool` API verified on pub.dev/documentation/audioplayers/latest/audioplayers/AudioPool-class.html. Version 6.6.0 confirmed (published 24 days before research date).

---

### 4. Streak Rewards System (Wiring)

**Approach: Pure BLoC + Hive — no new dependency**

`lib/features/streak_rewards/` already contains the full scaffolding:
- `streak_rewards_local_datasource.dart`
- `streak_reward.dart` (entity)
- `streak_reward_popup.dart` (widget)

The work is wiring these to `GameBloc` and `AchievementsBloc`. Pattern:
- On run-end in `GameBloc._onRunOver()`: check `player.currentStreak` against reward thresholds, dispatch reward events
- `StreakRewardPopup` shown via `BlocListener` in `GamePage` on `runOver` state with non-null reward
- Streak data persisted in existing `StatisticsLocalDataSource` (already tracks `longestStreak`)

**No new package needed.** Confidence: HIGH.

---

### 5. Share-Your-Run Card Generation

**Approach: Existing `ShareImageService` + existing `ShareCard` widget — no new dependency**

`ShareCard` (1080x1080 widget) and `ShareImageService` (off-screen render pipeline via `RenderRepaintBoundary`) are both already implemented and production-ready. The current `RunOverSheet` does not yet call them — that is the wiring gap.

**Integration:**
- `RunOverSheet` gets a "Share" button that calls `ShareImageService.shareWidget(ShareCard(summary: state.lastRunSummary!))`
- `share_plus` ^10.1.4 handles the system share sheet (already in project)
- No new screenshot or image-capture package is needed — `ShareImageService` correctly uses the `RenderView`/`PipelineOwner`/`BuildOwner` off-screen render pattern which is the Flutter-recommended approach for off-tree widget-to-image capture

**Why no `screenshot` package:**
- The existing `ShareImageService._renderWidgetToImage()` is functionally equivalent to the `screenshot` package's core implementation
- The `screenshot` package (v1.3.0) would add ~15KB and a `GlobalKey` + `ScreenshotController` wrapper around the same `RenderRepaintBoundary.toImage()` call
- Dead weight — do not add

**Confidence:** HIGH — `ShareImageService` code reviewed; matches Flutter-official `RepaintBoundary.toImage()` API pattern.

---

### 6. Rewarded Ads for Second Chance (Undo Mine Tap)

**Approach: Existing `AdService.loadRewardedAd()` — zero new code in ad layer**

`AdService` already implements `loadRewardedAd({required VoidCallback onRewarded, VoidCallback? onFailed})`. `GameState` already carries `canContinue` and `continueCount` fields. The `ContinuePlaying` event is already registered in `GameBloc`.

The gap is UX wiring: the `RunOverSheet` does not yet offer "Watch ad to undo" when `continueCount == 0` and the run ended by mine hit (not HP depletion).

**Pattern:**
- In `RunOverSheet`: show "SECOND CHANCE" button when `state.continueCount == 0 && state.lastDetonatedCell != null`
- On tap: call `adService.loadRewardedAd(onRewarded: () => bloc.add(ContinuePlaying()), onFailed: () => showSnackbar(...))`
- `ContinuePlaying` handler: restore 1 HP, undo the mine detonation, resume game
- Gate: premium users skip the ad and get the undo directly (already handled by `canContinue` flag in subscription check)

**Constraints confirmed from existing AdService code:**
- `RewardedAd` instances are single-use — `loadRewardedAd` creates and shows in one call, then disposes
- `loadRewardedAd` is already called defensively: checks `_initialized`, has `onFailed` fallback
- Limit to 1 continue per run (`continueCount` already tracked in `GameState`)

**Confidence:** HIGH — `AdService` code reviewed; `GameState.canContinue` field and `ContinuePlaying` event confirmed present.

---

### 7. Interactive Tutorial

**Approach: Extend existing `GameOnboardingOverlay` — no new spotlight/tutorial package**

The existing `GameOnboardingOverlay` is a slide-based panel that shows once per game mode. The "interactive tutorial" requirement is to replace static slides with context-sensitive highlights that point at actual game UI elements (e.g., an arrow pointing at the flag button while displaying "Long-press to flag a cell").

**Two viable implementation paths:**

**Path A (Recommended): Custom spotlight overlay in `GamePage`**
- A custom `TutorialOverlay` widget renders as a `Stack` child of `GamePage`
- Uses `GlobalKey` on each target widget (cell, flag button, HUD elements) to read `RenderBox.localToGlobal()` offset and size
- Draws a semi-transparent scrim with a `ClipPath` cutout over the target, plus a tooltip `GlassCard` with arrow
- Sequence managed as a `List<TutorialStep>` (step index in `OnboardingLocalDataSource`)
- Works with existing `_tutorialId` / `hasCompletedTutorial()` persistence (Hive-backed)
- `flutter_animate` handles tooltip entry animations (.fadeIn, .slideY)
- Zero dependencies added

**Path B (if Path A is too complex): `spotlight` package v1.0.4**
- Published March 2025, maintains Flutter 3.x compatibility
- Provides `GlobalKey`-based widget highlighting with customizable spotlight shapes
- Would reduce custom overlay code by ~60 lines
- Risk: v1.0.4 is an early-stage package (last verified March 2025 on pub.dev); low community adoption score

**Recommendation: Path A.** The custom overlay is ~120 lines of Dart, matches the existing `GlassCard`/`AnimatedButton` design language exactly, and introduces no dependency risk. The `spotlight` package is not justified for a feature that is essentially "draw a hole in a scrim and show a tooltip."

**Tutorial step scaffolding:**

```dart
class TutorialStep {
  final GlobalKey targetKey;
  final String title;
  final String body;
  final TooltipDirection direction; // above / below / left / right
}
```

Steps for regular mode (replaces existing 3-slide deck):
1. Point at first unrevealed cell → "Tap to reveal"
2. On first reveal → point at number cell → "Numbers = nearby mines"
3. After 3 reveals → point at flag button → "Long-press to flag a mine"
4. On first mine hit → point at HP bar → "Mines cost hearts, not your run"

**Confidence:** HIGH for Path A (Flutter-native `GlobalKey`/`RenderBox` approach); MEDIUM for Path B (`spotlight` package — limited adoption data).

---

## Supporting Libraries — New Additions

**None required.** The table below documents the considered additions and why each was rejected:

| Considered | Version | Why Rejected |
|-----------|---------|--------------|
| `spotlight` | 1.0.4 | Path A tutorial is 120 lines; package adds dependency risk for marginal savings |
| `screenshot` | 1.3.0 | `ShareImageService` already implements equivalent off-tree render pipeline |
| `newton` (particles) | 0.6.6 | Physics-based; overkill for tile-scale pop effects |
| `particles_flutter` | latest | Canvas particle lib; `CustomPainter` + `AnimationController` is sufficient at 6–12 particles/cell |
| `confetti` | 0.8.0 | Not needed; combo and cascade use scale/fade not confetti |
| `tutorial_overlay` | 1.1.0 | 160 pub points, 0 likes — low adoption; custom implementation is safer |
| `flutter_cache_manager` | latest | Audio assets are bundled (not streamed); no network cache needed |
| `flame_audio` | latest | Flame dependency chain is 3+ MB binary overhead; `audioplayers` `AudioPool` is already available |

---

## Development Tools

| Tool | Purpose | Notes |
|------|---------|-------|
| jsfxr (sfxr.me) | Browser SFX generation | Generates cellReveal, mine explosion, streak sounds in ~30s each |
| Bfxr (itch.io, free) | Desktop SFX with more parameters | Better for longer transient sounds (zone enter, achievement) |
| Audacity | Audio editing, normalize, loop trim | Export to MP3 128kbps for SFX, 192kbps for ambient loops |
| freesound.org | CC-licensed ambient loops | Search "dungeon ambience loop", "cave wind loop", "fire crackle loop" |
| Kenney.nl game assets | CC0 SFX packs | kenney.nl/assets/interface-sounds — button taps, UI sounds |

---

## Installation

No new packages to add to `pubspec.yaml`.

The `AudioPool` API used in the SoundService update is part of `audioplayers` ^6.6.0 which is already declared.

```yaml
# pubspec.yaml — NO CHANGES NEEDED
# audioplayers: ^6.6.0  ← already present, AudioPool is included
# flutter_animate: ^4.5.2  ← already present, stagger/scale/fadeIn available
# google_mobile_ads: ^7.0.0  ← already present, loadRewardedAd() available
# share_plus: ^10.1.4  ← already present, shareXFiles() available
```

Only change needed: add audio asset files to `assets/audio/` and add them to the pubspec assets list if the wildcard (`assets/audio/`) doesn't cover them (it already does).

---

## Alternatives Considered

| Feature | Recommended | Alternative | When to Use Alternative |
|---------|-------------|-------------|-------------------------|
| Combo particles | `CustomPainter` + `AnimationController` | `newton` or `particles_flutter` | If future requirement needs 100+ physics particles simultaneously |
| Sequential reveal delay | `flutter_animate` stagger `.delay()` | Frame-based timer in GameBloc | If animation must be cancellable mid-cascade via user input |
| Tutorial overlay | Custom `GlobalKey` spotlight | `spotlight` ^1.0.4 | If tutorial has 10+ steps across multiple screens |
| SFX playback | `AudioPool` (built-in to audioplayers) | `flame_audio` AudioPool | If entire game were migrated to Flame engine |
| Share card capture | Existing `ShareImageService` | `screenshot` ^1.3.0 | If off-screen render has compat issues on specific Android OEM firmware |
| Rewarded undo | Existing `AdService.loadRewardedAd()` | New rewarded ad service | Never — existing is correct and tested |

---

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| `flame_audio` | Pulls in full Flame engine (~3MB); `AudioPool` is identical API already in `audioplayers` | `AudioPool.createFromAsset()` from audioplayers 6.6.0 |
| `screenshot` package | Redundant — `ShareImageService` already implements off-tree render pipeline | Existing `ShareImageService.shareWidget()` |
| `newton` / `particles_flutter` | Physics or canvas particle engines are overkill for 6–12 particle tile bursts | `CustomPainter` + `List<_Particle>` + `AnimationController` |
| `tutorial_overlay` / `overlay_tutorial` | Low pub scores, fragile GlobalKey lifecycle management externalized from project's widget tree | Custom 120-line `TutorialOverlay` using `RenderBox.localToGlobal()` |
| `spotlight` ^1.0.4 | Early-stage (1.0.4, March 2025), 0 community traction — uncertainty about lifecycle with BLoC state rebuilds | Custom overlay or defer if not needed |
| Any new state management (Provider, Riverpod) | Project is fully committed to BLoC; mixing patterns adds cognitive load for zero benefit | Add fields to `GameState` + `GameBloc` event handlers |
| Changing audioplayers version | v6.6.0 is latest; bumping risks audio session breaking changes on iOS | Stay on ^6.6.0 |

---

## Version Compatibility

| Package | Version | Compatible With | Notes |
|---------|---------|-----------------|-------|
| `audioplayers` | ^6.6.0 | Dart ^3.0, Flutter >=3.10, Android API 21+, iOS 12+ | `AudioPool` confirmed in 6.6.0 API docs |
| `flutter_animate` | ^4.5.2 | Dart >=3.0, Flutter >=3.0 | `.delay()`, `.scale()`, `.fadeIn()` stagger confirmed |
| `google_mobile_ads` | ^7.0.0 | Android API 21+, iOS 13+ | `RewardedAd.load()` + `OnUserEarnedRewardCallback` confirmed in admob flutter docs |
| `share_plus` | ^10.1.4 | Android API 21+, iOS 14+ | `Share.shareXFiles()` with `XFile` from `dart:io` confirmed |
| `hive_flutter` | ^1.1.0 | Dart 3.x | Tutorial completion flags use existing `OnboardingLocalDataSource` pattern |

---

## Sources

- [audioplayers 6.6.0 on pub.dev](https://pub.dev/packages/audioplayers) — Current version 6.6.0, published ~24 days before research date. HIGH confidence (pub.dev verified).
- [AudioPool API docs](https://pub.dev/documentation/audioplayers/latest/audioplayers/AudioPool-class.html) — `createFromAsset()`, `start()`, `maxPlayers` parameters confirmed in 6.6.0. HIGH confidence (official API reference).
- [flutter_animate on pub.dev](https://pub.dev/packages/flutter_animate) — v4.5.2, `.delay()` + `.scale()` + stagger pattern confirmed. HIGH confidence (already in project, gskinner official docs).
- [spotlight on pub.dev](https://pub.dev/packages/spotlight) — v1.0.4, last updated March 2025. LOW confidence for production use (early-stage, 0 adoption data available).
- [tutorial_overlay on pub.dev](https://pub.dev/packages/tutorial_overlay) — v1.1.0, 160 pub points, 0 likes as of research date. LOW confidence for production use.
- [Rewarded ads Flutter guide](https://developers.google.com/admob/flutter/rewarded) — `RewardedAd.load()` API, single-use lifecycle, `OnUserEarnedRewardCallback` pattern. HIGH confidence (official Google AdMob docs).
- [RepaintBoundary.toImage() Flutter API](https://api.flutter.dev/flutter/rendering/RenderRepaintBoundary/toImage.html) — official Flutter rendering API used in `ShareImageService`. HIGH confidence (official Flutter docs).
- [jsfxr browser SFX tool](https://sfxr.me/) — Confirmed free browser-based SFX generator, no account required. MEDIUM confidence (tool, not library).
- [itch.io CC0 audio packs](https://itch.io/game-assets/assets-cc0/tag-sound-effects) — CC0 SFX packs available for download. MEDIUM confidence (license must be confirmed per individual pack).
- [freesound.org](https://freesound.org) — CC-licensed ambient loops (requires account to download). MEDIUM confidence (license varies per sound — check each).

---

*Stack research for: MineCrawler v1.2.0 — Engagement & Game Feel (cascade combo, audio, streak rewards, share card, rewarded undo, interactive tutorial)*
*Researched: 2026-03-26*
