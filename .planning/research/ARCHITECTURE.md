# Architecture Research

**Domain:** Flutter mobile game — v1.2.0 Engagement & Game Feel features
**Researched:** 2026-03-26
**Confidence:** HIGH (derived entirely from live codebase inspection)

---

## Existing Architecture Snapshot

The codebase uses Clean Architecture with BLoC per feature. All new features must
integrate within this frame. Nothing here requires a new architectural layer or
external service.

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Presentation Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌─────────────────────────┐   │
│  │  GamePage    │  │  GameBoard   │  │  Overlays / Sheets       │   │
│  │  (StatefulW) │  │  (StatefulW) │  │  (RunOverSheet,         │   │
│  │              │  │  direct draw │  │   BiomeClearedOverlay,  │   │
│  │  BlocProvider│  │  via Canvas) │  │   StreakRewardPopup)    │   │
│  └──────┬───────┘  └──────┬───────┘  └───────────┬─────────────┘   │
│         │                 │                       │                  │
├─────────┴─────────────────┴───────────────────────┴─────────────────┤
│                       BLoC Layer                                     │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │  GameBloc  (injectable, @injectable — NOT lazySingleton)    │    │
│  │  Events: RevealCell, ChordReveal, ToggleFlag, …             │    │
│  │  State: GameState (Freezed) — board, player, overlayFlags   │    │
│  └────────────────────────────┬────────────────────────────────┘    │
│  ┌───────────────┐  ┌─────────┴──────────┐  ┌────────────────┐     │
│  │ AchievementsB │  │ SubscriptionBloc   │  │  AuthBloc      │     │
│  │ (@lazySingle) │  │  (@lazySingleton)  │  │ (@lazySingleton│     │
│  └───────────────┘  └────────────────────┘  └────────────────┘     │
├─────────────────────────────────────────────────────────────────────┤
│                       Domain / Engine Layer                          │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  GameEngine  (static utility — board gen, reveal, scoring)   │  │
│  │  revealCell() → (newBoard, newPlayer, revealedCells, loot)   │  │
│  │  Returns revealedCells: List<Cell> — length > 1 = cascade    │  │
│  └───────────────────────────────────────────────────────────────┘  │
│  ┌───────────────┐  ┌──────────────────────────────────────────┐    │
│  │ PlayerState   │  │  Board / Cell / Chunk (all Freezed)      │    │
│  │ streak, score │  │  CellState enum drives rendering          │    │
│  └───────────────┘  └──────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────────────┤
│                       Core Services Layer                            │
│  ┌───────────────┐  ┌──────────────┐  ┌──────────────────────────┐  │
│  │  SoundService │  │  AdService   │  │  ShareImageService       │  │
│  │ @lazySingleton│  │ @lazySingleton│  │  static, no DI needed   │  │
│  │  play(sound)  │  │ loadRewarded │  │  shareWidget(widget)     │  │
│  │  playAmbient  │  │  (callback)  │  │  off-screen render→PNG  │  │
│  └───────────────┘  └──────────────┘  └──────────────────────────┘  │
├─────────────────────────────────────────────────────────────────────┤
│                       Data Layer (Hive)                              │
│  ┌─────────────────────────┐  ┌──────────────────────────────────┐  │
│  │  hiveSettingsBox        │  │  hiveGameStateBox                │  │
│  │  streak_rewards, skins, │  │  board, player, seed, flags      │  │
│  │  haptic/sound enabled   │  │  (saved/loaded by GameSaveDS)    │  │
│  └─────────────────────────┘  └──────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Feature Integration Map

Each new v1.2.0 feature mapped to where it slots in the existing architecture.

### 1. Cascade Combo Counter + Sequential Reveal Animation

**What already exists:**
- `GameEngine.revealCell()` returns `List<Cell> revealedCells`. Length > 1 means cascade.
- `_emitSafeReveal()` in `GameBloc` already checks `revealedCells.length > 1` to play `GameSound.cascadeReveal`.
- `PlayerState` has `streak` (consecutive safe reveals) but no `cascadeSize` or `comboCount`.

**What is missing:**
- `GameState` has no field to broadcast cascade size to the presentation layer.
- `GameBoard` has no sequential reveal animation — all cells in a cascade reveal simultaneously.
- No escalating visual feedback (counter badge, screen flash).

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `GameState` | MODIFY | Add `@Default(0) int lastCascadeSize` — populated in `_emitSafeReveal` |
| `GameBloc._emitSafeReveal` | MODIFY | Set `lastCascadeSize = revealedCells.length` when > 1; reset to 0 otherwise |
| `GameBoard` (presentation) | MODIFY | Listen on `lastCascadeSize` via `BlocSelector`; stagger `CellWidget` reveal using `AnimationController` + indexed `Interval` |
| `CascadeComboOverlay` (new widget) | NEW | Positioned inside `GamePage` Stack; shows escalating badge (x5, x10, x20) driven by `lastCascadeSize` |
| `SoundService.play` | MODIFY | Add escalating audio calls inside `_emitSafeReveal` based on cascade size tiers (5-9, 10-19, 20+) |

**Data flow:**
```
User tap
  → GameBloc.RevealCell
  → GameEngine.revealCell() → revealedCells (List<Cell>)
  → _emitSafeReveal() → emit(state.copyWith(lastCascadeSize: n))
  → GameBoard BlocSelector rebuilds → stagger animation over revealedCells
  → CascadeComboOverlay BlocSelector shows badge if n >= threshold
```

**Key constraint:** `GameBoard` manages its own local animation state using
`TickerProviderStateMixin`. The stagger must be driven by a local
`AnimationController` triggered when `lastCascadeSize` changes — not by emitting
one state per cell (which would flood the BLoC stream).

---

### 2. Audio System Completion (SFX + Biome Ambient Tracks)

**What already exists:**
- `SoundService` (`@lazySingleton`) has the full `GameSound` enum and `BiomeTrack` enum — all hooks are defined.
- Every game event already calls `_soundService.play(GameSound.xyz)` in `GameBloc`.
- `playBiomeAmbient(zone)` is wired to zone transitions in `GameBloc._emitSafeReveal`.
- The `play()` method currently only fires haptics — no audio file playback yet.
- `_ambientPlayer` (AudioPlayer) is initialized but `AssetSource` paths are defined; only the audio files are missing from `assets/audio/`.

**What is missing:**
- Audio `.mp3`/`.ogg` files in `assets/audio/` (both SFX and ambient).
- `play()` method needs `AudioPlayer` instance(s) for SFX (currently haptics-only).
- `pubspec.yaml` asset declaration for `assets/audio/`.

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `SoundService.play()` | MODIFY | Add per-sound `AudioPlayer.play(AssetSource(...))` calls alongside existing haptics |
| `SoundService` | MODIFY | Add a pool of short-lived `AudioPlayer` instances for SFX (or use `AudioPool` from audioplayers for low-latency) |
| `assets/audio/` | NEW | SFX files (cellReveal, mineExplosion, streakMilestone, etc.) + 6 ambient loops |
| `pubspec.yaml` | MODIFY | Add `- assets/audio/` under flutter.assets |

**No BLoC changes required.** All call sites already exist. This is a pure service-layer completion.

**AudioPool vs multiple AudioPlayer:**
Use `AudioPool` (audioplayers package) for high-frequency SFX like `cellReveal` and
`cascadeReveal` to avoid AudioPlayer object creation overhead. Single `_ambientPlayer`
already exists and is correct for looping ambient.

---

### 3. Streak Rewards — BLoC + Game Integration

**What already exists:**
- `StreakReward` entity (plain Dart class, not Freezed) with hardcoded `all` list.
- `StreakRewardsLocalDataSource` (`@lazySingleton`) — `getClaimedRewards()`, `claimReward()`, `isRewardClaimed()`.
- `StreakRewardPopup` widget — receives `StreakReward` + `onClaim` callback. Fully implemented visually.
- No repository, no BLoC, no domain interface. The data layer exists but nothing consumes it from the game loop.

**What is missing:**
- `StreakRewardsRepository` interface (domain layer).
- `StreakRewardsRepositoryImpl` (data layer).
- `StreakRewardsBloc` (or simpler: `StreakRewardsCubit`) — loads claimed state, exposes claim action.
- Wiring into `GameBloc` — `GameBloc` does not inject `StreakRewardsLocalDataSource` and never checks streak milestones.
- `GamePage` overlay integration — `StreakRewardPopup` is never shown from `GamePage`.
- Reward effect application (e.g., "start with Scanner" at 3 days, "+10% score" at 30 days) in `GameEngine` or `GameBloc._onStartRun`.

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `streak_rewards/domain/repositories/streak_rewards_repository.dart` | NEW | Interface: `getClaimedDays()`, `claimReward(int days)`, `getDailyStreak()` |
| `streak_rewards/data/repositories/streak_rewards_repository_impl.dart` | NEW | Wraps `StreakRewardsLocalDataSource` + delegates streak day reads to `DailyChallengeLocalDataSource` |
| `streak_rewards/presentation/bloc/streak_rewards_cubit.dart` | NEW | State: `{Set<int> claimed, int currentStreak, StreakReward? pendingReward}`; loads on app start; `claimReward()` action |
| `GameBloc._onStartRun` | MODIFY | Inject `StreakRewardsCubit` (or `StreakRewardsRepository`) → apply active reward bonuses to `PlayerState` (extra power-up, score multiplier) |
| `GamePage` (or `DashboardPage` home tab) | MODIFY | Add `BlocListener` on `StreakRewardsCubit` → show `StreakRewardPopup` when `pendingReward != null` |
| `app.dart` or `di.dart` | MODIFY | Register `StreakRewardsCubit` as `@lazySingleton` via Injectable |

**Streak source:** Daily streak count lives in `DailyChallengeLocalDataSource`. The
repository impl must query that datasource — avoid duplicating streak tracking.

**Reward effect architecture:**
- `StreakReward.requiredDays == 3` → inject `PowerUp(type: PowerUpType.scanner)` into `PlayerState.powerUps` at run start.
- `StreakReward.requiredDays == 30` → pass `scoreMultiplierBonus: 0.10` into `GameEngine` score calculation.
- Keep reward logic in `GameBloc._onStartRun`, not in `GameEngine` (engine stays pure/stateless).

---

### 4. Share-Your-Run Card Generation

**What already exists:**
- `ShareCard` widget — complete 1080x1080 off-screen widget, takes `RunSummary` + optional `DailyChallengeGoal` + `dailyStreak`.
- `ShareImageService.shareWidget()` — renders a widget off-screen to PNG and shares via `share_plus`. Fully implemented.
- `RunOverSheet` — already imports both, and has share button logic skeleton.

**What is missing:**
- `RunOverSheet` imports `ShareImageService` and `ShareCard`, but the share button wiring to actually call `ShareImageService.shareWidget(ShareCard(...))` needs confirming.
- The `dailyStreak` field in `ShareCard` is passed as 0 by default — needs to be read from `DailyChallengeLocalDataSource` at share time.

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `RunOverSheet` share button | MODIFY/VERIFY | Wire up the share button: call `ShareImageService.shareWidget(ShareCard(summary: _summary, dailyChallengeGoal: goal, dailyStreak: streak))` with streak read from `DailyChallengeLocalDataSource` |
| `RunOverSheet` constructor | MODIFY | Accept `int dailyStreak` parameter (passed from `GamePage` BlocBuilder) |
| `GamePage` | MODIFY | Pass `dailyStreak` from `DailyChallengeLocalDataSource` when building `RunOverSheet` |

**This feature is ~80% built.** Primary work is verifying the share button is wired and
passing the streak value through.

---

### 5. Rewarded Ads for Undo (Second Chance)

**What already exists:**
- `AdService.loadRewardedAd({onRewarded, onFailed})` — fully implemented.
- `GameState.canContinue` and `GameState.continueCount` — already in state.
- `GameEvent.continuePlaying()` — handler exists in `GameBloc`.
- `RunOverSheet` receives `canContinue: bool` and `onContinue: VoidCallback` — the "Continue" ad button UI is already present.
- `_isLoadingAd` state in `RunOverSheet` manages the loading spinner.

**What is missing:**
- The `onContinue` callback in `RunOverSheet` needs to call `AdService.loadRewardedAd` and on reward fire `GameBloc.add(ContinuePlaying())`. This wiring needs to be verified/completed.
- The undo mechanic itself: `ContinuePlaying` handler in `GameBloc` must restore the board to pre-detonation state. This requires storing a "last safe board snapshot" in `GameState`.

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `GameState` | MODIFY | Add `Board? preMineBoard` — snapshot stored just before detonation in `_handleDetonation` |
| `GameBloc._handleDetonation` | MODIFY | Before emitting run-over state, save `state.board` as `preMineBoard` in new state |
| `GameBloc._onContinuePlaying` | MODIFY | Restore `preMineBoard` into `board`, clear detonation overlay, resume play |
| `RunOverSheet._onContinuePressed` | MODIFY/VERIFY | Call `_adService.loadRewardedAd(onRewarded: () => widget.onContinue(), onFailed: () => setState(() => _isLoadingAd = false))` |
| `GamePage` BlocBuilder | MODIFY | Pass `canContinue: state.canContinue && state.continueCount < 1` (limit to 1 continue per run) |

**Constraint:** `continueCount` already exists to limit continues. Cap at 1 per run
to avoid abuse. The rewarded ad path in `AdService` is already wired; `RunOverSheet`
just needs to call it.

---

### 6. Interactive Tutorial Replacing Onboarding Slides

**What already exists:**
- `OnboardingPage` — static slide-based intro (3 slides). `@RoutePage`, invoked from router.
- `GameOnboardingOverlay` — in-game slide overlay that shows on run 1 (tutorial ID 1) and hardcore run (ID 2). Fully implemented, slides in from bottom.
- `TutorialOverlay` — in-game contextual overlay for 7 tutorial IDs (streak at 5, first loot, zone 2, fog, hot cells, shadow mines). Triggered contextually. Fully implemented.
- `OnboardingLocalDataSource` — `hasCompletedTutorial(id)`, `markTutorialCompleted(id)`, `hasSeenLoot(name)`, `markLootSeen(name)`.

**What "interactive tutorial replacing onboarding slides" means:**
The current `OnboardingPage` is a pre-game static slideshow shown before the first run.
The `GameOnboardingOverlay` and `TutorialOverlay` are already interactive in-game
tutorials. The goal is to replace the static `OnboardingPage` with an in-game experience
— letting the player learn by doing on their first run.

**Recommended approach (minimal-change, maximum payoff):**
Delete `OnboardingPage` route. Change `SplashPage` routing logic to skip the standalone
onboarding screen entirely. `GameOnboardingOverlay` already shows on the first run as a
bottom-sheet overlay over a live game — this is the more engaging experience. The
`TutorialOverlay` handles all further contextual hints (streak, loot, biomes, etc.).

**Integration points:**

| Component | Change Type | What Changes |
|-----------|-------------|--------------|
| `OnboardingPage` | MODIFY or REMOVE | Replace body with an immediate `context.router.replace(DashboardRoute())` — or delete file |
| `SplashPage` routing | MODIFY | Remove `OnboardingRoute` branch; always route new users to `DashboardRoute` |
| `router.dart` | MODIFY | Remove `OnboardingRoute` if page is deleted |
| `GameOnboardingOverlay` | MODIFY (optional) | Add a "tap this cell" interactive step for tutorial step 1 to make it truly action-driven |
| `TutorialOverlay` | EXTEND (optional) | Add tutorial ID 8 for cascade/combo mechanics to support new v1.2.0 feedback loop |

---

## Component Ownership Summary

| New Component | Layer | Feature | New or Modified |
|---------------|-------|---------|-----------------|
| `GameState.lastCascadeSize` | Domain (state) | Cascade combo | MODIFY |
| `CascadeComboOverlay` widget | Presentation | Cascade combo | NEW |
| `GameBoard` stagger animation | Presentation | Sequential reveal | MODIFY |
| Audio files in `assets/audio/` | Assets | Audio system | NEW |
| `SoundService.play()` SFX calls | Core service | Audio system | MODIFY |
| `StreakRewardsRepository` interface | Domain | Streak rewards | NEW |
| `StreakRewardsRepositoryImpl` | Data | Streak rewards | NEW |
| `StreakRewardsCubit` + state | Presentation/BLoC | Streak rewards | NEW |
| `GameBloc._onStartRun` reward bonuses | Presentation/BLoC | Streak rewards | MODIFY |
| `RunOverSheet` share wiring | Presentation | Share card | MODIFY |
| `GameState.preMineBoard` | Domain (state) | Rewarded undo | MODIFY |
| `GameBloc._handleDetonation` snapshot | BLoC | Rewarded undo | MODIFY |
| `GameBloc._onContinuePlaying` restore | BLoC | Rewarded undo | MODIFY |
| `OnboardingPage` removal | Presentation | Tutorial | MODIFY/REMOVE |
| `SplashPage` routing adjustment | Presentation | Tutorial | MODIFY |

---

## Recommended Project Structure Additions

Additions only — existing structure unchanged.

```
lib/
  features/
    streak_rewards/
      domain/
        repositories/
          streak_rewards_repository.dart         [NEW]
      data/
        repositories/
          streak_rewards_repository_impl.dart    [NEW]
      presentation/
        bloc/
          streak_rewards_cubit.dart              [NEW]
          streak_rewards_state.dart              [NEW]
        widgets/
          streak_reward_popup.dart               [EXISTS]
    game/
      presentation/
        widgets/
          cascade_combo_overlay.dart             [NEW]
  core/
    services/
      sound_service.dart                         [MODIFY — add SFX playback]

assets/
  audio/
    cellReveal.mp3                               [NEW]
    cascadeReveal.mp3                            [NEW]
    mineExplosion.mp3                            [NEW]
    streakMilestone.mp3                          [NEW]
    lootPickup.mp3                               [NEW]
    powerUpActivate.mp3                          [NEW]
    achievement.mp3                              [NEW]
    buttonTap.mp3                                [NEW]
    ambient_grasslands.mp3                       [NEW]
    ambient_dustlands.mp3                        [NEW]
    ambient_crystal.mp3                          [NEW]
    ambient_magma.mp3                            [NEW]
    ambient_abyss.mp3                            [NEW]
    ambient_deep_abyss.mp3                       [NEW]
```

---

## Data Flow: Critical Paths

### Cascade Combo Flow
```
RevealCell event
  → GameEngine.revealCell() → revealedCells: List<Cell>
  → GameBloc._emitSafeReveal()
  → emit(state.copyWith(lastCascadeSize: revealedCells.length))
  → GameBoard BlocSelector(lastCascadeSize) triggers stagger animation
  → CascadeComboOverlay BlocSelector(lastCascadeSize) shows badge
  → SoundService.play(cascadeReveal) [already called; extend with escalating tier]
```

### Rewarded Undo Flow
```
Mine detonated
  → GameBloc._handleDetonation()
  → emit(state.copyWith(preMineBoard: state.board, status: runOver, canContinue: true))
  → RunOverSheet shows with "Continue" button visible
  → User taps Continue
  → AdService.loadRewardedAd(onRewarded: () => add(ContinuePlaying()))
  → GameBloc._onContinuePlaying()
  → emit(state.copyWith(board: state.preMineBoard, status: playing, canContinue: false))
```

### Streak Reward Flow
```
App start / DashboardPage
  → StreakRewardsCubit.load()
  → reads DailyChallengeLocalDataSource.getStreak()
  → reads StreakRewardsLocalDataSource.getClaimedRewards()
  → computes pendingReward (first unclaimed reward with threshold met)
  → emit(StreakRewardsState(pendingReward: reward))
  → DashboardPage BlocListener shows StreakRewardPopup
  → User claims → StreakRewardsCubit.claimReward() → clears pendingReward
```

---

## Architectural Patterns to Follow

### Pattern 1: BLoC state fields for overlay coordination

**What:** New overlay states (cascade badge, tutorial steps) go as fields in `GameState`,
not as separate streams or widget `setState` calls. Existing pattern: `showMineHitOverlay`,
`showZoneTransition`, `showBiomeCleared` are all boolean/int flags in `GameState`.

**When to use:** Any transient UI that the game board must coordinate with (timing, z-ordering).
Use `BlocSelector` to rebuild only the overlay widget, not the full `GamePage` tree.

**Example (cascade):**
```dart
// GameState addition
@Default(0) int lastCascadeSize,

// CascadeComboOverlay widget
BlocSelector<GameBloc, GameState, int>(
  selector: (s) => s.lastCascadeSize,
  builder: (context, size) => size >= 5
      ? CascadeComboWidget(count: size)
      : const SizedBox.shrink(),
)
```

### Pattern 2: Local AnimationController for high-frequency rendering

**What:** `GameBoard` already uses local `AnimationController` + `ValueNotifier` for shimmer
(15fps), highlight, and viewport (60fps) to avoid flooding the BLoC with state updates.
Cascade stagger animation must follow this pattern.

**When to use:** Any animation driven by frequent or continuous input (cell animations,
viewport panning). Never emit one BLoC state per frame or per cell.

**Example:**
```dart
// In _GameBoardState — trigger stagger when cascade size changes
void _onCascadeSizeChanged(int cascadeSize, List<Cell> cells) {
  _staggerController.reset();
  _staggeredCells = cells;
  if (cascadeSize > 1) _staggerController.forward();
}
```

### Pattern 3: Cubit for non-event-sourced features

**What:** `StreakRewardsCubit` (not full BLoC) because streak rewards have no complex
event chain — just load state and claim. The project uses BLoC for game events, but
`Cubit` is appropriate for simpler state machines.

**When to use:** Feature state is simple (load once, one mutation action). No event
history needed.

### Pattern 4: Injectable singleton for services, @injectable for BLoCs

**What:** Services (`SoundService`, `AdService`, `StreakRewardsLocalDataSource`) are
`@lazySingleton`. `GameBloc` is `@injectable` (created fresh per game route). `StreakRewardsCubit`
should be `@lazySingleton` (lives for the app session, not per route).

**When to use:** Follow the existing project pattern. Never make `GameBloc` a singleton.

---

## Anti-Patterns to Avoid

### Anti-Pattern 1: Emitting state per revealed cell during cascades

**What people do:** Emit a new `GameState` for each cell in a cascade to drive animations.
**Why it's wrong:** A 20-cell cascade would emit 20 states in rapid succession, rebuilding
the entire `BlocBuilder` tree and causing jank on mid-range devices.
**Do this instead:** Emit once with `lastCascadeSize = N`, then let `GameBoard`'s local
`AnimationController` handle the per-cell stagger using `Interval` curves.

### Anti-Pattern 2: Adding streak day tracking to a new source

**What people do:** Create a new Hive key for daily streak in `StreakRewardsLocalDataSource`.
**Why it's wrong:** `DailyChallengeLocalDataSource` already tracks the daily streak.
Duplicating it creates divergence bugs (two counters that can get out of sync).
**Do this instead:** `StreakRewardsRepositoryImpl` reads streak from `DailyChallengeLocalDataSource`.
Single source of truth.

### Anti-Pattern 3: Rendering ShareCard in the widget tree for capture

**What people do:** Add `ShareCard` as a child widget (via `Offstage` or `Opacity: 0`)
in `RunOverSheet`, then capture it with a `GlobalKey`.
**Why it's wrong:** `ShareImageService` already builds its own render pipeline — it does
not need the widget in the tree. Adding it to the tree adds unnecessary build cost.
**Do this instead:** Call `ShareImageService.shareWidget(ShareCard(...))` directly; it
creates its own `PipelineOwner` internally.

### Anti-Pattern 4: Interactive tutorial as a separate route

**What people do:** Create a new `TutorialGameRoute` with a locked-down board and scripted steps.
**Why it's wrong:** Complex to maintain (separate route, locked board state, tutorial
completion routing). The existing `GameOnboardingOverlay` already achieves the same UX
as an in-game overlay.
**Do this instead:** Remove `OnboardingPage` and rely on `GameOnboardingOverlay` (shows
on first run) + `TutorialOverlay` (contextual triggers). The player learns by playing.

---

## Build Order (Dependency-aware)

Features ordered by dependency. Each phase can start only when prior dependencies are stable.

```
Phase 1 — Audio system (no deps on new code; pure asset + service completion)
  → Add audio files to assets/audio/
  → Modify SoundService.play() to call AudioPlayer
  → Ship: all existing GameBloc call sites immediately get audio

Phase 2 — Cascade combo (depends on: audio system for escalating sounds)
  → Add lastCascadeSize to GameState
  → Modify _emitSafeReveal in GameBloc
  → Add CascadeComboOverlay widget
  → Add stagger animation to GameBoard

Phase 3 — Streak rewards BLoC (no deps on Phase 1-2; can run in parallel with Phase 2)
  → Add StreakRewardsRepository interface + impl
  → Add StreakRewardsCubit + state
  → Wire into GameBloc._onStartRun for reward application
  → Wire StreakRewardPopup display into DashboardPage or GamePage

Phase 4 — Rewarded undo (depends on: GameState fields; can run in parallel with Phase 2-3)
  → Add preMineBoard to GameState
  → Modify _handleDetonation to snapshot board
  → Modify _onContinuePlaying to restore board
  → Verify RunOverSheet ad wiring

Phase 5 — Share card (minimal — verify wiring only)
  → Verify RunOverSheet share button calls ShareImageService
  → Pass dailyStreak parameter through GamePage → RunOverSheet

Phase 6 — Tutorial replacement (no technical deps; remove/simplify)
  → Remove OnboardingPage route from router
  → Adjust SplashPage routing
  → Optionally add interactive step to GameOnboardingOverlay
```

---

## Integration Boundaries

| Boundary | Communication | Notes |
|----------|---------------|-------|
| `GameBloc` → `SoundService` | Direct method call (injected) | Already wired; Phase 1 is internal to SoundService only |
| `GameBloc` → `StreakRewardsRepository` | Inject repository into GameBloc constructor | Prefer over injecting cubit into BLoC to avoid BLoC-reads-BLoC coupling |
| `GameBoard` → `GameBloc` | `BlocSelector` + local `AnimationController` | Never add `BuildContext` reads inside animation callbacks |
| `RunOverSheet` → `AdService` | `getIt<AdService>()` direct call | AdService is `@lazySingleton`, safe to call from widget |
| `RunOverSheet` → `ShareImageService` | Static call `ShareImageService.shareWidget(...)` | No injection needed; already the pattern in the file |
| `StreakRewardsCubit` → `DailyChallengeLocalDataSource` | Via `StreakRewardsRepositoryImpl` | Do not inject datasource directly into cubit |

---

## Confidence Assessment

| Area | Level | Reason |
|------|-------|--------|
| Existing integration points | HIGH | Direct codebase inspection |
| New component design | HIGH | Follows established patterns already in codebase |
| Audio asset format | MEDIUM | MP3 works with audioplayers on both platforms; OGG is smaller but requires per-platform validation |
| Rewarded ad undo UX | MEDIUM | `canContinue` + `continueCount` exists but board snapshot pattern is new to the codebase |
| Tutorial replacement scope | MEDIUM | "Interactive tutorial" is ambiguous; low-effort interpretation (remove OnboardingPage) recommended to avoid scope creep |

---

## Sources

- Live codebase inspection: `lib/features/game/`, `lib/features/streak_rewards/`, `lib/core/services/`
- `SoundService` — audio framework confirmed present, SFX playback absent (`play()` only fires haptics)
- `ShareImageService` + `ShareCard` — both fully implemented; wiring needs verification
- `RunOverSheet` + `AdService.loadRewardedAd` — infrastructure present; board restore mechanic absent
- `GameOnboardingOverlay` + `TutorialOverlay` — full in-game tutorial infrastructure exists; OnboardingPage is redundant

---

*Architecture research for: MineCrawler v1.2.0 Engagement & Game Feel*
*Researched: 2026-03-26*
