# Architecture Research

**Domain:** Mobile minesweeper-exploration game (Flutter, Clean Architecture + BLoC)
**Researched:** 2026-03-24
**Confidence:** HIGH (based on direct codebase analysis)

---

## Standard Architecture

### System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                       Presentation Layer                         │
│  ┌──────────┐  ┌────────────────┐  ┌──────────┐  ┌──────────┐  │
│  │ GamePage │  │AchievementsPage│  │DailyChall│  │Dashboard │  │
│  └────┬─────┘  └───────┬────────┘  └────┬─────┘  └────┬─────┘  │
│       │                │               │               │        │
│  ┌────▼─────┐  ┌───────▼────────┐  ┌───▼──────┐       │        │
│  │ GameBloc │  │AchievementsBloc│  │(no bloc) │       │        │
│  └────┬─────┘  └───────┬────────┘  └──────────┘       │        │
├───────┼────────────────┼──────────────────────────────┼─────────┤
│                        Domain Layer                              │
│  ┌────▼──────────────────────────────────────────┐    │        │
│  │  GameEngine (pure Dart, static, deterministic)│    │        │
│  │  generateChunk · revealCell · toggleFlag       │    │        │
│  │  applyScannerPowerUp · applyMagnetPowerUp      │    │        │
│  └────┬──────────────────────────────────────────┘    │        │
│  ┌────▼──────────────────────────────────────────┐              │
│  │  Entities: Board · Chunk · Cell · PlayerState │              │
│  │            Achievement · BiomeConfig           │              │
│  └────┬──────────────────────────────────────────┘              │
├───────┼───────────────────────────────────────────────────────── ┤
│                         Data Layer                               │
│  ┌────▼───────────────┐  ┌────────────────────┐                 │
│  │ GameSaveDataSource │  │AchievementsDataSrc │                 │
│  │   (Hive)           │  │    (Hive)          │                 │
│  └────────────────────┘  └────────────────────┘                 │
│  ┌──────────────────────┐  ┌───────────────────┐                │
│  │StatisticsDataSource  │  │DailyChallengeData │                │
│  │    (Hive)            │  │    Source (Hive)  │                │
│  └──────────────────────┘  └───────────────────┘                │
└─────────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| `GameEngine` | Pure procedural generation, reveal logic, constraint enforcement, power-up math | No dependencies — takes inputs, returns outputs |
| `GameBloc` | Mediates all in-game events, orchestrates engine calls, fires side effects (achievements, stats, challenges) | GameEngine, AchievementsLocalDataSource, StatisticsLocalDataSource, DailyChallengeLocalDataSource, LeaderboardRepository |
| `AchievementsBloc` | Loads/displays achievement state; update writes happen directly from GameBloc | AchievementsRepository |
| `AchievementsLocalDataSource` | Manages the static achievement definition list + per-ID progress overlay in Hive | Hive box |
| `DailyChallengePool / WeeklyChallengePool` | Pure domain data — challenge definitions, deterministic day selection | Nothing (static data) |
| `BiomeConfig` | Zone-to-biome mapping, mine density, loot rates, visual colors | Nothing (static data) |
| `GameState` | Freezed snapshot of all in-game state including targeting mode, overlay flags, player stats | Immutable — emitted by GameBloc |

---

## Architectural Patterns for This Milestone

### Pattern 1: GameEngine as Pure Function Boundary

**What:** All game rule changes (chunk generation smoothing, distance enforcement) belong in `GameEngine` as static pure functions. `GameBloc` calls them and interprets results.

**When to use:** Any logic that manipulates `Board`, `Chunk`, `Cell`, or `PlayerState` deterministically.

**Trade-offs:** Keeps domain logic testable in isolation; adding state to GameEngine (as a class instance) would break this and should be avoided.

**Build implication:** Chunk generation smoothing lives entirely in `GameEngine._generateMineMap`. No BLoC changes needed for the generation algorithm itself.

**Example — noise-smoothed biome edge (where to add):**
```dart
// lib/features/game/domain/engine/game_engine.dart
// Inside _generateMineMap, after Phase 1 (mine placement):

// Phase 1.5: Cellular automaton smoothing pass
// For each mine cell, count mine neighbors. Remove isolated mines (< 2 neighbors),
// fill in dense clusters. Run 1-2 passes for organic edges.
static List<List<bool>> _smoothMineMap(
  List<List<bool>> mines,
  int chunkX,
  int chunkY,
) {
  // 1-2 cellular automaton passes using neighbor counts
  // Does not need to re-check biome — operates on already-placed mines
}
```

---

### Pattern 2: BLoC as Constraint Gate

**What:** Behavioral constraints (cell opening distance, boost combo validation) are checked inside `GameBloc` event handlers before delegating to `GameEngine`. `GameEngine` performs the action; `GameBloc` decides whether to allow it.

**When to use:** Any rule that depends on current `GameState` context — active targeting mode, `player.deepestZone`, revealed cell positions.

**Trade-offs:** BLoC guard logic is harder to unit test than pure engine functions. Keep guards thin (boolean predicate → early return), push complex computation into engine helpers.

**Current state of `_isCellReachable`:** Checks zone gating and 5x5 neighborhood adjacency. The new "max 5 cells from nearest opened cell" requirement is a tightening of this existing check — change the `dr/dc` loop range from `±2` to `±5` (or whatever the new radius is), or replace with a stricter Chebyshev/Euclidean distance limit.

**Build implication:** The constraint lives in `_isCellReachable` in `GameBloc`. Both `_onRevealCell` and `_onToggleFlag` already call this guard — the fix propagates automatically.

**Example — boost combo validation (where to add):**
```dart
// lib/features/game/presentation/bloc/game_bloc.dart
// Inside _onActivatePowerUp, before the switch statement:

// Guard: disallow activating a new targeting power-up while another is active
if (state.targetingPowerUp != null && powerUp.type.requiresTargeting) {
  // Emit error state or show toast — do NOT just silently drop the tap
  emit(state.copyWith(boostErrorMessage: 'Complete or cancel current boost first'));
  return;
}
```

---

### Pattern 3: Achievement Progress Push from GameBloc

**What:** `GameBloc` directly calls `_achievementsSource.updateProgress(id, value)` at run-end and at specific in-run milestones. It does not go through `AchievementsBloc` or a repository interface.

**When to use:** All new achievement triggers follow this same pattern — add a call to `_recordRunEnd` or a relevant event handler, call `_achievementsSource.updateProgress(newId, value)`.

**Trade-offs:** This tight coupling (GameBloc → AchievementsLocalDataSource directly) bypasses the repository layer but is already the established pattern in the codebase. Introducing a new use case layer here would be over-engineering for this milestone. Follow the existing pattern.

**Build implication:** New achievements require two changes:
1. Add `Achievement(id: 'new_id', ...)` to `_defaultAchievements` in `AchievementsLocalDataSource`
2. Add `_achievementsSource.updateProgress('new_id', value)` call in the right `GameBloc` handler

**Backward compatibility:** `getAchievements()` merges the static `_defaultAchievements` list with saved Hive data by ID. New achievements with no saved data default to `progress: 0, isUnlocked: false`. No migration needed — the pattern handles new entries automatically.

---

### Pattern 4: Challenge Exploit Prevention via Atomic State

**What:** The flag exploit (place/remove/place on same mine increments `correctFlags` multiple times) happens because `toggleFlag` in `GameEngine` increments/decrements based on current cell state — it does not track whether a specific cell has ever been flagged before. The fix requires tracking flagged-mine positions to prevent double-counting.

**Where the fix lives:** Two options:

**Option A — Track in PlayerState (preferred):** Add a `Set<String> flaggedMinePositions` to `PlayerState`. In `GameEngine.toggleFlag`, when placing a flag on a mine cell, only increment `correctFlags` if the position is NOT already in the set. On unflag, remove from set and decrement. This is deterministic and self-consistent.

**Option B — Track per challenge type:** The challenge pool's `correctFlags` type could count distinct positions rather than net deltas. This requires the challenge tracking layer (in `GameBloc._challengeProgress`) to count distinct flagged positions, not cumulative increments.

Option A is cleaner because it fixes both the achievement `flag_master` tracking AND the daily challenge tracking in one place.

**Build implication:** `PlayerState` gets a new field (`flaggedMinePositions`). `GameEngine.toggleFlag` signature changes slightly. `GameSaveDataSource` must serialize/deserialize the new field (Hive box stores JSON of `PlayerState` — check how `PlayerState` is currently persisted before adding the field).

---

### Pattern 5: Procedural Generation Smoothing

**What:** The current chunk generation uses per-cell deterministic RNG — each cell independently decides if it has a mine based on its biome's `mineDensity`. This produces organic density transitions at biome boundaries but can still yield noisy, isolated single-mine clusters that create "squared" visual artifacts.

**Smoothing approaches that fit the existing architecture:**

1. **Cellular automaton post-pass (recommended):** After Phase 1 mine placement, run 1-2 passes: cells with fewer than N mine neighbors get their mine removed; cells surrounded by mines gain one. Operates on the already-generated mine grid, no new dependencies.

2. **Perlin/simplex noise overlay:** Replace or supplement the `cellRng.nextDouble() < mineDensity` check with a value sampled from coherent noise. Adds organic large-scale structure but requires a Dart noise library (`dart_noise`, `fast_noise`) or an inline implementation.

3. **Distance-weighted density blending:** Already partially present — per-cell biome uses `cellDistanceToSpawn`. Explicitly lerp `mineDensity` between biome thresholds rather than hard-switching at `getZoneForDistance` boundaries. Zero new dependencies.

**Recommended approach:** Option 3 first (density lerp — minimal change, no new deps), then Option 1 (cellular automaton — pure Dart, no deps). Avoid Option 2 unless Options 1+3 are insufficient, because it adds a dependency and changes how the deterministic seed interacts with generation.

**Build implication:** Changes are fully contained to `GameEngine._generateMineMap` and `GameEngine._hasMineAtGlobal` (which must stay consistent with generation for adjacent-mine counting). No BLoC changes.

---

## Data Flow

### In-Game Event Flow

```
User taps cell
    ↓
GamePage dispatches RevealCell(row, col) to GameBloc
    ↓
GameBloc._onRevealCell
    ↓ (guard)
_isCellReachable(row, col)  — zone gate + adjacency check
    ↓ (pass)
GameEngine.revealCell(board, player, row, col, seed)
    ↓
Returns (newBoard, newPlayer, revealedCells, pickedLoot)
    ↓
GameBloc checks: isDailyChallengeComplete? isWeeklyChallengeComplete?
    ↓              achievement thresholds? zone transition? biome cleared?
emit(GameState.copyWith(board: newBoard, player: newPlayer, ...))
    ↓
GamePage rebuilds via BlocBuilder
```

### Achievement Update Flow

```
GameBloc._recordRunEnd(summary, player)
    ↓
_achievementsSource.updateProgress('achievement_id', value)
    ↓
AchievementsLocalDataSource reads current list from Hive
merges progress for matching ID, sets isUnlocked if progress >= targetValue
writes JSON back to Hive
    ↓
AchievementsBloc.add(LoadAchievements) [called separately when needed]
    ↓
AchievementsPage rebuilds
```

### Challenge Progress Flow

```
Any game event (RevealCell, ToggleFlag)
    ↓
GameBloc handler updates PlayerState (cellsRevealed++, correctFlags±=1, etc.)
    ↓
_isDailyChallengeComplete(newPlayer)
  → _challengeProgress(goal, player) — switches on DailyChallengeType
    ↓ (complete)
_createRunSummary → _recordRunEnd → emit(runOver)
    ↓ (not complete)
Normal emit(playing state)
```

### Chunk Generation Flow (current)

```
GameBloc._onRevealCell or _ensureChunksLoaded
    ↓
GameEngine.generateChunk(chunkX, chunkY, seed, spawnRow, spawnCol)
    ↓
_generateMineMap → per-cell deterministic RNG (seed ^ globalRow ^ globalCol)
    → Phase 1: mine placement per cell biome
    → Phase 2: cluster expansion
    ↓
Adjacent mine counts via _hasMineAtGlobal (uses _mineMapCache)
    ↓
Loot/hot cell placement (separate per-cell RNG salt)
    ↓
Returns Chunk with cells grid
```

**Smoothing inserts here — between Phase 2 and adjacent counting.**

---

## Component Boundaries: What Talks to What

| From | To | Via | Notes |
|------|----|-----|-------|
| `GameBloc` | `GameEngine` | Direct static call | No interface — GameEngine has no constructor |
| `GameBloc` | `AchievementsLocalDataSource` | Direct (injected) | Bypasses repository layer by design |
| `GameBloc` | `StatisticsLocalDataSource` | Direct (injected) | Same pattern |
| `GameBloc` | `DailyChallengeLocalDataSource` | Direct (injected) | Same pattern |
| `GameBloc` | `LeaderboardRepository` | Interface (injected) | Uses domain interface |
| `AchievementsBloc` | `AchievementsRepository` | Interface (injected) | Proper layer separation |
| `GamePage` | `GameBloc` | `BlocProvider.of` / `context.read` | Standard Flutter BLoC |
| `AchievementsPage` | `AchievementsBloc` | `BlocProvider.of` | Standard Flutter BLoC |
| `GameBloc` | `SoundService`, `AnalyticsService`, `AdService` | Direct (injected core services) | Platform services from `lib/core/services/` |

**Cross-feature boundary rule (existing pattern):** GameBloc directly accesses `AchievementsLocalDataSource` rather than going through `AchievementsBloc`. This is intentional — achievement updates happen in the game loop, not via UI events. New achievements must follow this pattern, not route through `AchievementsBloc`.

---

## Suggested Build Order

Dependencies between the milestone's features:

```
1. Chunk generation smoothing (GameEngine only — no BLoC changes)
   └─ No dependencies. Can be done first or in parallel.

2. Boost combo validation fix (GameBloc._onActivatePowerUp guard)
   └─ Depends on: understanding current targetingPowerUp state shape (already read).
   └─ Prerequisite for: nothing, but should be done before testing boosts.

3. Cell opening distance enforcement (GameBloc._isCellReachable tightening)
   └─ Depends on: nothing. Standalone BLoC change.
   └─ Risk: changing from ±2 to ±5 neighborhood check changes feel significantly.
      Verify the correct distance semantics with the user before implementing.

4. Challenge exploit prevention (PlayerState + GameEngine.toggleFlag)
   └─ Depends on: understanding how PlayerState is persisted (GameSaveDataSource).
   └─ Must not break existing save/load — add field with @Default([]) so old saves work.

5. Achievement expansion (AchievementsLocalDataSource + GameBloc._recordRunEnd)
   └─ Depends on: understanding all existing achievement IDs (read — 24 total).
   └─ Pattern is established; purely additive. Can be done at any point.

6. Visual fixes (skin contrast, magnet visibility)
   └─ Depends on: BiomeConfig colors, CellWidget rendering logic, app_colors.dart.
   └─ No domain changes — UI layer only.

7. Biome-cleared popup dialog
   └─ Depends on: GameState.showBiomeCleared (already present), biome_cleared_overlay.dart.
   └─ Dialog widget likely already exists (biome_cleared_overlay.dart in STRUCTURE.md).
      Verify implementation completeness before building.
```

---

## Anti-Patterns to Avoid

### Anti-Pattern 1: Adding State to GameEngine

**What people do:** Make `GameEngine` a singleton or stateful class to cache board state or share noise generators.

**Why it's wrong:** `GameEngine` is used as a pure static utility. `_removedMines` and `_mineMapCache` are the only static state, and they are managed explicitly. Adding instance state breaks the deterministic, testable contract.

**Do this instead:** Pass any needed context (seed, spawnRow, spawnCol) as function parameters. Cache at the BLoC/Board level, not in the engine.

---

### Anti-Pattern 2: Routing Achievement Updates Through AchievementsBloc

**What people do:** When adding new achievements, dispatch `TrackAchievementProgress` event to `AchievementsBloc` from within `GameBloc`.

**Why it's wrong:** `AchievementsBloc` is injected into the widget tree as a global BLoC (via `MineCrawlerApp`). Dispatching events to it from `GameBloc` creates an inter-BLoC dependency that is hard to reason about and untestable in isolation.

**Do this instead:** Call `_achievementsSource.updateProgress(id, value)` directly from `GameBloc`, as all existing achievements do. `AchievementsBloc.add(LoadAchievements())` is only needed when navigating to the achievements screen, not during gameplay.

---

### Anti-Pattern 3: Modifying Achievement Definitions by Index

**What people do:** Add new achievements to `_defaultAchievements` list in `AchievementsLocalDataSource` at positions other than the end, or remove existing entries.

**Why it's wrong:** `getAchievements()` merges by `id`, not by index position. Inserting in the middle is safe. However, removing or renaming an existing `id` will cause existing users to lose progress for that achievement — Hive still has the old progress data but the definition no longer exists in `_defaultAchievements`.

**Do this instead:** Only add new entries. Never remove or rename existing `id` values. If an achievement needs to change description, update only the display fields (`title`, `description`, `iconName`), not `id` or `targetValue`.

---

### Anti-Pattern 4: Changing Generation Salts

**What people do:** Modify the per-cell RNG seed formula (e.g., `seed ^ (globalRow * 73856093) ^ (globalCol * 19349663)`) to fix noise patterns.

**Why it's wrong:** The seed formula is the deterministic contract for all existing saved games. Changing it regenerates the entire map for any player with a saved game in progress — mines are now in different positions. Players with a saved game that relied on a specific board layout will hit an unexpected mine.

**Do this instead:** Add a new smoothing pass (cellular automaton or density lerp) that operates on the already-generated mine map, rather than changing the initial placement formula. The post-pass runs after `_generateMineMap` and produces consistent results given the same input grid.

---

## Integration Points

### External Services (unchanged by this milestone)

| Service | Integration | Notes |
|---------|-------------|-------|
| Hive | Direct box access via datasources | All local state; no schema changes for most fixes except PlayerState |
| Firebase Analytics | `AnalyticsService.logEvent()` | Log new achievement unlocks; no structural change |
| Firebase Crashlytics | Automatic crash reporting | No changes needed |
| RevenueCat | `SubscriptionBloc` | Not affected by this milestone |

### Internal Boundaries Affected by This Milestone

| Boundary | Change | Risk |
|----------|--------|------|
| `GameEngine._generateMineMap` | Add smoothing post-pass | Must not change RNG salts; post-pass is safe |
| `GameBloc._isCellReachable` | Tighten adjacency radius | May feel restrictive; validate radius value |
| `GameBloc._onActivatePowerUp` | Add combo guard, emit error state | `GameState` may need new `boostErrorMessage` field |
| `PlayerState` + `GameEngine.toggleFlag` | Add `flaggedMinePositions` tracking | Must use `@Default([])` for save compat |
| `AchievementsLocalDataSource._defaultAchievements` | Append new entries | Purely additive; zero risk |
| `GameBloc._recordRunEnd` | Add `updateProgress` calls for new achievement IDs | Additive; test for off-by-one in threshold values |

---

## Sources

- Direct analysis of `lib/features/game/domain/engine/game_engine.dart`
- Direct analysis of `lib/features/game/presentation/bloc/game_bloc.dart`
- Direct analysis of `lib/features/achievements/data/datasources/achievements_local_datasource.dart`
- Direct analysis of `lib/features/game/domain/entities/` (Board, Cell, Chunk, PlayerState, BiomeConfig)
- Direct analysis of `lib/features/daily_challenge/domain/daily_challenge_pool.dart`
- `.planning/codebase/ARCHITECTURE.md` — architecture overview
- `.planning/codebase/STRUCTURE.md` — file structure map

---

*Architecture research for: MineCrawler — milestone 1.1.0 improvements*
*Researched: 2026-03-24*
