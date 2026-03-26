# Phase 2: Organic Chunk Generation - Research

**Researched:** 2026-03-25
**Domain:** Flutter game engine — procedural generation, save compatibility, cellular automata
**Confidence:** HIGH (all findings derived from direct codebase analysis)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Use 1-2 cellular automata passes with majority-rule (B5/S5) for subtle smoothing. Rounds off sharp corners while keeping biome shapes readable. Minimal impact on game balance.
- **D-02:** Smoothing affects visual biome assignment only, NOT mine density. Mine placement stays based on original per-cell distance calculation. This preserves game balance at biome borders.
- **D-03:** Add `generatorVersion` integer field to save data. On version mismatch when loading, show a dialog: "Map generation improved — your run has ended." Award partial score for the interrupted run. Clean, honest UX.
- **D-04:** `generatorVersion` starts at 1 for the current generation, increments to 2 with the smoothing change.
- **D-05:** Hard edge with smooth shape — clean color boundary between biomes, but the shape itself is organic/curved instead of squared. No gradient blending. Simplest implementation — just change zone assignment per cell.
- **D-06:** Use a separate deterministic RNG (seeded from the game seed with a unique salt) for the CA smoothing pass. Same seed always produces identical smoothed output. No special daily challenge handling needed — smoothing is deterministic everywhere.

### Claude's Discretion
- Exact CA neighborhood rule parameters (Moore vs Von Neumann, threshold count)
- Number of CA passes (1 or 2) based on visual testing
- The unique RNG salt for the smoothing pass
- `generatorVersion` field naming and placement in save schema
- Exact dialog text and partial score calculation for version mismatch end-run

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VIS-03 | Chunk generation uses cellular automata smoothing for organic, natural-looking edges instead of squared shapes | CA smoothing inserts after Phase 2 mine-cluster placement in `_generateMineMap`. Zone assignment per cell becomes the smoothing target. `_hasMineAtGlobal` must return results consistent with the smoothed map so adjacent mine counts are correct. |
</phase_requirements>

---

## Summary

Phase 2 applies cellular automata (CA) smoothing to biome zone boundaries inside `GameEngine._generateMineMap`. Currently, zone assignment is a hard step function on Chebyshev distance — each cell's zone is computed independently via `getZoneForDistance(cellDistanceToSpawn(...))`. This produces radially symmetric, diamond-shaped biome rings. The CA post-pass reassigns borderline cells to match their majority neighborhood, rounding off the geometric shapes into organic curves.

The smoothing is a **pure post-pass on zone assignment** — it never touches mine placement RNG or the `_removedMines` safety set. Mine density for each cell is already determined by Phase 1 before smoothing runs. The smoothed zone values are used only for rendering (`cell.biomeZone`) and the chunk-level `biomeZone` metadata. Mine placement, adjacency counts, and all RNG salts remain identical to the pre-smoothing state.

Save compatibility is addressed by adding `generatorVersion: 2` to the save JSON. On load, if the stored version is absent (legacy) or does not match the current version, `_onResumeSavedGame` ends the run gracefully via `_createRunSummary` + `_recordRunEnd` before emitting `GameStatus.runOver`, matching the existing mine-hit / run-over flow. The `generatorVersion` guard must land before any algorithm change so in-progress saves encounter it on the first post-update launch.

**Primary recommendation:** Add `generatorVersion` guard to `GameSaveDataSource` and `_onResumeSavedGame` first, then implement CA zone smoothing as a new `_smoothZoneMap` private static method in `GameEngine`, inserted between Phase 2 (clusters) and adjacency counting.

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `dart:math` | SDK built-in | `Random(seed)` for deterministic CA RNG | Already used for all per-cell RNG in `GameEngine`; zero new dependencies |
| `freezed` | ^3.0.0 | Immutable data class generation | Already in use; no schema change needed for save data (JSON map, not Freezed entity) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| None required | — | CA smoothing is pure Dart math | Phase adds no new pub dependencies |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| CA majority-rule on zone IDs | Perlin/simplex noise overlay | Noise adds a dependency (`dart_noise`), changes how seed interacts with generation, and was explicitly rejected in ARCHITECTURE.md research |
| CA majority-rule on zone IDs | Distance-weighted density lerp | Lerp only smooths density, not color boundaries; the decision requires organic shape, not just softer density |

**Installation:** No new packages required.

---

## Architecture Patterns

### Recommended Change Scope

```
lib/features/game/
├── domain/engine/game_engine.dart          # Add _smoothZoneMap(), static const generatorVersion
├── data/datasources/game_save_datasource.dart  # Save/load generatorVersion field
└── presentation/bloc/game_bloc.dart        # Version mismatch check in _onResumeSavedGame
```

No changes to: entities, repositories, pages, widgets, tests directories.

### Pattern 1: Zone Map Post-Pass (CA Smoothing)

**What:** `_generateMineMap` currently returns `(mines, shadowMines, biome, zone)`. A new parallel `zoneMap` (8x8 grid of zone integers) is built during Phase 1 alongside `mines`. After Phase 2 (clusters), `_smoothZoneMap` runs 1-2 CA passes on the zone grid. The smoothed zone values replace per-cell zone lookups used for `cell.biomeZone` in `generateChunk`.

**When to use:** All infinite-mode chunk generation (adventure, daily/weekly challenge, hardcore). Classic mode is exempt — it uses a finite board with no biome rings.

**Critical constraint:** Mine placement in Phase 1 uses the raw distance-based zone (before any smoothing). Smoothing only changes `zoneMap[r][c]` — the value stored on the cell for color rendering. It never re-runs `_generateMineMap` or changes `mines[r][c]`.

**Where to insert in generation pipeline:**

```
Phase 1: Mine placement (per-cell RNG, raw zone)          ← unchanged
Phase 2: Mine clusters (cluster RNG, clusterChance)       ← unchanged
Phase 2.5: [NEW] CA zone smoothing (_smoothZoneMap)       ← inserts here
Phase 3: Adjacent mine counts (_hasMineAtGlobal)          ← unchanged
Phase 4: Loot + hot cell placement                        ← unchanged
```

**Implementation sketch:**

```dart
// lib/features/game/domain/engine/game_engine.dart

/// Current generator version. Increment when generation changes
/// would break in-progress saves.
static const int generatorVersion = 2;

/// Build a per-cell zone map for a chunk (8x8 grid of zone ints).
/// Called during _generateMineMap alongside Phase 1.
static List<List<int>> _buildZoneMap(
  int chunkX,
  int chunkY,
  int spawnRow,
  int spawnCol,
) {
  return List.generate(chunkSize, (r) {
    return List.generate(chunkSize, (c) {
      final globalRow = chunkX * chunkSize + r;
      final globalCol = chunkY * chunkSize + c;
      return getZoneForDistance(
        cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol),
      );
    });
  });
}

/// Apply 1-2 CA majority-rule passes to smooth zone boundaries.
/// Uses Moore neighborhood (8 neighbors). A cell takes the majority
/// zone of its neighbors + itself; ties keep current zone.
/// RNG is seeded deterministically so same seed = same smoothed output.
static List<List<int>> _smoothZoneMap(
  List<List<int>> zoneMap,
  int chunkX,
  int chunkY,
  int seed,
  int spawnRow,
  int spawnCol,
  int passes,
) {
  // Salt chosen to avoid collision with mine placement salt (73856093)
  // and cluster salt (48611). Kept here for planner to confirm.
  const int smoothingSalt = 31415927;
  final rng = Random(seed ^ (chunkX * smoothingSalt) ^ (chunkY * 96769));
  _ = rng; // RNG available for tie-breaking if needed

  var current = zoneMap;
  for (int pass = 0; pass < passes; pass++) {
    final next = List.generate(
      chunkSize,
      (r) => List.generate(chunkSize, (c) {
        // Count zone occurrences in 3x3 Moore neighborhood
        final counts = <int, int>{};
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            final nr = r + dr;
            final nc = c + dc;
            if (nr >= 0 && nr < chunkSize && nc >= 0 && nc < chunkSize) {
              final z = current[nr][nc];
              counts[z] = (counts[z] ?? 0) + 1;
            } else {
              // Out-of-chunk neighbors: query via _getZoneAtGlobal
              final globalRow = chunkX * chunkSize + nr;
              final globalCol = chunkY * chunkSize + nc;
              final z = getZoneForDistance(
                cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol),
              );
              counts[z] = (counts[z] ?? 0) + 1;
            }
          }
        }
        // Majority vote; ties keep current zone (stable)
        final best = counts.entries.fold(
          MapEntry(current[r][c], 0),
          (a, b) => b.value > a.value ? b : a,
        );
        return best.key;
      }),
    );
    current = next;
  }
  return current;
}
```

**Neighborhood choice — Moore vs Von Neumann:**
- Moore (8 neighbors) produces more rounded, natural curves. Recommended.
- Von Neumann (4 neighbors, cardinal only) produces diamond-shaped softening — only marginally better than the current pure Chebyshev boundary.

**Pass count — 1 vs 2:**
- 1 pass: removes isolated single-cell outliers, slight rounding. Less impact on biome area.
- 2 passes: more pronounced rounding, noticeable organic curves. Slightly shrinks inner zones.
- Decision is Claude's discretion. Start with 1 pass; upgrade to 2 if visual testing shows insufficient rounding.

### Pattern 2: Neighbor Chunk Zone Queries

**What:** When smoothing cells at chunk edges (rows 0, 7 and cols 0, 7), some Moore neighbors fall in adjacent chunks. For those out-of-chunk cells, use `getZoneForDistance(cellDistanceToSpawn(...))` directly — the raw zone formula is cheap (O(1)) and avoids generating neighboring chunks just for CA.

**Why this is correct:** The smoothing pass does not need the neighbor's smoothed zone — it needs a representative zone value for the boundary region. The raw zone formula gives the same value the neighbor would start with before smoothing, which is sufficient for the majority-vote. Fully cross-chunk CA (querying smoothed neighbor zones) would require generating neighbors first and introduce ordering dependencies — avoid this.

**When to use:** All chunk edge cells in `_smoothZoneMap`. See implementation sketch above.

### Pattern 3: generatorVersion Guard in Save/Load

**What:** `GameSaveDataSource.saveGame()` writes `'generatorVersion': GameEngine.generatorVersion` into the save JSON map. `loadGame()` reads `data['generatorVersion'] as int?` (null for legacy saves). Returns a new `GameSaveState` variant or exposes the version so `_onResumeSavedGame` can check it.

**Version mismatch handling:**

Two implementation options:

**Option A — loadGame() returns null on mismatch (simplest):** Before returning `GameSaveState`, check `savedVersion != GameEngine.generatorVersion`. If mismatched, delete the save and return null. `_onResumeSavedGame` already handles null by calling `StartRun()`. Downside: no partial score awarded — D-03 requires awarding partial score.

**Option B — loadGame() returns GameSaveState with a version mismatch flag (recommended for D-03):** `GameSaveState` gains a `bool generatorVersionMismatch` field. `_onResumeSavedGame` checks this flag; if true, calls `_createRunSummary(save.player)` + `_recordRunEnd(summary, save.player)` then emits `GameStatus.runOver` with `lastRunSummary: summary` and a version-mismatch-specific `pendingToast` or dialog text. Matches the exact run-end flow already established for HP=0 deaths.

**Recommended:** Option B. Partial score award is a decision constraint (D-03).

**generatorVersion save/load pattern:**

```dart
// In saveGame() — add to saveData map:
'generatorVersion': GameEngine.generatorVersion,

// In loadGame() — read after parsing data:
final savedVersion = data['generatorVersion'] as int? ?? 1;
// Version 1 = pre-smoothing (no generatorVersion field in old saves → default 1)
```

**Placement in save JSON:** Top-level key alongside `seed`, `isDailyChallenge`. Not inside the `player` sub-object.

### Pattern 4: Version Mismatch End-Run Dialog

**What:** When `_onResumeSavedGame` detects a version mismatch, it awards partial score by calling `_createRunSummary(save.player)` + `_recordRunEnd(summary, save.player)`. Then it emits the standard `GameStatus.runOver` state with `lastRunSummary`. The existing `GamePage` run-over overlay displays the summary automatically.

**Dialog text (Claude's discretion area):** The run-over overlay already shows score, cells revealed, deepest zone, etc. For version mismatch, a subtitle line distinguishing it from a mine-hit death is sufficient: "Map generation improved — this run has ended." This can be passed as `pendingToast` or a new `String? versionMismatchReason` field on `GameState`. The simplest approach is `pendingToast`.

**Partial score calculation:** `_createRunSummary` already calculates coins + score naturally from `PlayerState`. No special partial-score logic needed — the player gets whatever they earned up to the save point. `isCompleted: false` (this is not a successful run completion) so the daily/weekly completion bonus is not awarded.

**What `_recordRunEnd` does:** Updates statistics, achievement progress, leaderboard, coins. Calling it with the partial player state is correct — this ensures stats are not lost even though the run is ended by the version change.

### Anti-Patterns to Avoid

- **Changing mine placement RNG salts:** The per-cell mine RNG `seed ^ (globalRow * 73856093) ^ (globalCol * 19349663)` is the immutable contract. Never touch it.
- **Running CA smoothing inside `_hasMineAtGlobal`:** `_hasMineAtGlobal` is called for adjacent mine counting, which must be consistent with `_generateMineMap`. CA smoothing is on zone IDs, not mines, so `_hasMineAtGlobal` needs no changes.
- **Smoothing mine presence (not zones):** D-02 is explicit — smoothing is zone assignment only. A CA pass on `mines[r][c]` would change game balance and mine counts. Do not do this.
- **Adding CA smoothing before generatorVersion guard:** The guard must ship first (or in the same deploy, as a single wave). If smoothing ships without the guard, existing saves silently get mixed generation styles.
- **Adding `generatorVersion` to `PlayerState` Freezed entity:** Save data is a JSON map, not a Freezed entity. The version field goes directly in the `saveData` map in `GameSaveDataSource`, alongside `seed`. No Freezed regeneration needed.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Deterministic per-chunk RNG for CA | Custom seed mixing | `Random(seed ^ (chunkX * salt) ^ (chunkY * salt))` | Exact same pattern as mine placement and cluster RNG — already proven deterministic |
| Cross-chunk neighbor zone lookup | Cache or generate neighbor chunks | `getZoneForDistance(cellDistanceToSpawn(...))` | Raw zone formula is O(1), no caching needed, no neighbor chunk generation required |
| Run-end for version mismatch | New dialog widget | `_createRunSummary` + `_recordRunEnd` + `GameStatus.runOver` | Existing run-over flow handles everything; no new widget needed |

**Key insight:** All the machinery for ending a run gracefully (summary, stats, coins, leaderboard) already exists. The version mismatch case is just another trigger for the same flow.

---

## Common Pitfalls

### Pitfall 1: CA Smoothing Diverges Across Chunk Boundaries

**What goes wrong:** Two adjacent chunks are generated independently. If the CA pass for chunk A uses the raw zone formula for chunk B's border cells, and chunk B uses the raw zone formula for chunk A's border cells, the smoothed output at the seam is consistent (both sides use raw zone values for out-of-chunk neighbors). However, if a developer instead queries `_mineMapCache` or tries to get the already-smoothed zone from a neighbor chunk, ordering becomes critical — chunk A must be smoothed before chunk B reads it, which is not guaranteed during on-demand generation.

**Why it happens:** Attempting to be "more accurate" by using smoothed neighbor zones rather than raw zones.

**How to avoid:** Always use raw `getZoneForDistance(cellDistanceToSpawn(...))` for out-of-chunk neighbor zone lookups during smoothing. This is correct because the zone formula gives the same value both sides would start with — the seam will be visually consistent without inter-chunk coordination.

**Warning signs:** Visible zone ID discontinuities at chunk edges even after smoothing; generation hangs due to recursive chunk generation triggered by CA pass.

### Pitfall 2: Cache Invalidation After Adding Zone Map

**What goes wrong:** `_mineMapCache` caches `(mines, shadowMines)` tuples keyed by `'$seed,$cx,$cy'`. After this phase, `generateChunk` also returns smoothed zone data per cell. If `_hasMineAtGlobal` were changed to query smoothed zones (which it should NOT be), the cache would need to store zone maps too and cache keys might collide or return stale data.

**Why it happens:** Conflating mine presence (what `_hasMineAtGlobal` returns) with zone assignment (what CA smoothing changes).

**How to avoid:** `_hasMineAtGlobal` returns `(hasMine, isShadowMine)` — it has nothing to do with zone assignment. CA smoothing only affects zone IDs stored on `Cell.biomeZone`. The `_mineMapCache` requires zero changes.

**Warning signs:** `_hasMineAtGlobal` is modified as part of this phase — this is a red flag. If you find yourself changing `_hasMineAtGlobal`, stop and reconsider.

### Pitfall 3: generatorVersion Missing on First Save After Deploy

**What goes wrong:** If `saveGame()` is called before `generatorVersion` is added to the save map, existing users update the app and their next save omits the field. On next launch, `loadGame()` reads `null` for `generatorVersion` and defaults to 1. This is actually correct behavior — legacy saves (version 1) default to 1, and if the save was written after the update (version 2), the defaulting to 1 causes a false mismatch on the next load.

**Why it happens:** The save is written after the algorithm change has already run. Any save written with version 2 code but without the `generatorVersion` field in `saveGame()` will appear as version 1 on next load.

**How to avoid:** `saveGame()` and the CA smoothing change must ship together. The `saveGame()` change writes `generatorVersion: 2`. The `loadGame()` change reads it with `?? 1` default. This is exactly one atomic change — do both in the same task/wave.

**Warning signs:** A task that only adds the CA smoothing without touching `GameSaveDataSource` — incomplete.

### Pitfall 4: generatorVersion Stored in PlayerState Instead of Top-Level

**What goes wrong:** If `generatorVersion` is added to the Hive-persisted `PlayerState` Freezed entity instead of the JSON save map, it requires Freezed code regeneration (`dart run build_runner build`) and Hive adapter regeneration. More critically, `PlayerState` is deserialized inside `loadGame()` — if the Freezed schema changes in a breaking way, the `catch (_)` in `loadGame()` will silently delete the save rather than triggering the version mismatch dialog.

**Why it happens:** Developers look at `PlayerState` (the entity with most save fields) and put new fields there by habit.

**How to avoid:** `generatorVersion` goes in the top-level `saveData` map in `GameSaveDataSource.saveGame()`, not in the `player` sub-object. This requires zero Freezed changes. The version check runs before `PlayerState` is deserialized, so a deserialization failure cannot swallow the version mismatch signal.

**Warning signs:** Freezed regeneration is listed as a task step for this phase. It should not be needed.

### Pitfall 5: Version Mismatch Dialog Fails for Daily Challenges

**What goes wrong:** A player has a daily challenge in progress. After the update, the version mismatch triggers `_createRunSummary(save.player)` with `isCompleted: false`. The daily challenge is not marked complete. The player lost their progress but also cannot replay today's challenge because... they can. `_onStartDailyChallenge` checks `_dailyChallengeSource.hasCompletedToday()` — which is false because `_recordRunEnd` doesn't mark the challenge complete when `isCompleted: false`. This is acceptable per D-03 ("award partial score") — the player gets their stats/coins but can retry the daily challenge.

**Why this is a potential pitfall:** Developers may try to call `_recordRunEnd(summary, save.player, isCompleted: true)` to "be nice" to daily challenge players, but this marks the daily challenge as done for a run that was interrupted by the app update — not a real completion.

**How to avoid:** Use `isCompleted: false` for all version mismatch end-runs regardless of run type. The player gets partial score and coins; they can replay the daily challenge cleanly.

---

## Code Examples

### Zone Map Build (verified from direct codebase analysis)

```dart
// Pattern: per-cell zone assignment (existing, in _generateMineMap Phase 1)
// Source: lib/features/game/domain/engine/game_engine.dart lines 187-215
final cellDist = cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol);
final cellZone = getZoneForDistance(cellDist);
final cellBiome = biomeResolver != null
    ? biomeResolver!(cellZone)
    : BiomeConfig.forZone(cellZone);
```

```dart
// New pattern: zone map for CA smoothing
// Build alongside Phase 1 mines grid in _generateMineMap
List<List<int>> zoneMap = List.generate(
  chunkSize,
  (r) => List.generate(chunkSize, (c) {
    final globalRow = chunkX * chunkSize + r;
    final globalCol = chunkY * chunkSize + c;
    return getZoneForDistance(
      cellDistanceToSpawn(globalRow, globalCol, spawnRow, spawnCol),
    );
  }),
);
// After Phase 2:
zoneMap = _smoothZoneMap(zoneMap, chunkX, chunkY, seed, spawnRow, spawnCol, 1);
```

### generatorVersion Save/Load (verified from direct codebase analysis)

```dart
// In saveGame() — add to saveData map:
// Source: lib/features/game/data/datasources/game_save_datasource.dart line 66
final saveData = {
  'seed': seed,
  'generatorVersion': GameEngine.generatorVersion,  // NEW
  'isDailyChallenge': isDailyChallenge,
  // ... rest unchanged
};

// In loadGame() — read and return version for caller:
// Source: lib/features/game/data/datasources/game_save_datasource.dart line 108
final data = jsonDecode(raw as String) as Map<String, dynamic>;
final savedVersion = data['generatorVersion'] as int? ?? 1;
// ... parse player, board as before
return GameSaveState(
  // ... existing fields
  generatorVersion: savedVersion,  // NEW field on GameSaveState
);
```

### Version Mismatch End-Run (verified from _onResumeSavedGame pattern)

```dart
// In game_bloc.dart _onResumeSavedGame, add version check before emitting playing state:
// Source: lib/features/game/presentation/bloc/game_bloc.dart line 288
void _onResumeSavedGame(ResumeSavedGame event, Emitter<GameState> emit) {
  final save = _gameSaveSource.loadGame();
  if (save == null) {
    add(StartRun());
    return;
  }

  // NEW: version mismatch guard
  if (save.generatorVersion != GameEngine.generatorVersion) {
    _gameSaveSource.deleteSave();
    // Reconstruct a minimal GameState to build the summary
    final tempState = GameState(
      status: GameStatus.playing,
      player: save.player,
      seed: save.seed,
      isDailyChallenge: save.isDailyChallenge,
      runStartTime: save.runStartTime,
    );
    // _createRunSummary uses state fields — emit temp state first or pass player directly
    final summary = _createRunSummaryFromPlayer(save.player, save);
    _recordRunEnd(summary, save.player);
    emit(GameState(
      status: GameStatus.runOver,
      lastRunSummary: summary,
      pendingToast: 'Map generation improved — your run has ended.',
    ));
    return;
  }

  // ... existing resume logic unchanged
}
```

Note: `_createRunSummary` reads from `state` (the BLoC's current state). Since `state` is `GameState.idle` at resume time, the implementation needs to either: (a) emit an intermediate playing state and immediately end it, or (b) create a helper that accepts `PlayerState` + `GameSaveState` directly. Option (b) is cleaner — name it `_createRunSummaryFromSave(PlayerState, GameSaveState)`.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Zone assigned once per chunk (center distance) | Zone assigned per cell (individual cell distance) | Pre-existing in codebase | Smooth density transitions at chunk borders — already better than center-only |
| No generator version tracking | `generatorVersion` field in save JSON | This phase | Future generation changes can be detected and handled gracefully |
| Square/diamond biome boundaries from Chebyshev step function | CA-smoothed zone boundaries with organic curves | This phase (VIS-03) | Visual improvement only — game balance unchanged |

**Deprecated/outdated:**
- Nothing deprecated. Phase is purely additive to existing patterns.

---

## Open Questions

1. **B5/S5 CA rule vs pure majority vote**
   - What we know: D-01 specifies "B5/S5 majority-rule." In Conway's Life notation, B5 = "born if 5 neighbors alive," S5 = "survives if 5 neighbors alive." But zone CA uses integer zones, not binary alive/dead. The natural translation is majority vote (cell takes the most common zone value in its 3x3 neighborhood).
   - What's unclear: Does "B5/S5" specifically mean "threshold of 5 out of 9 neighbors" (i.e., strict majority), or is it shorthand for "majority rule"? With 9-cell Moore neighborhood, 5 = majority.
   - Recommendation: Implement as majority vote (zone with highest count wins; ties keep current zone). This is the correct interpretation of B5/S5 in a multi-state CA and produces the intended rounding behavior.

2. **`_createRunSummary` reads from `state` — needs refactor for version mismatch path**
   - What we know: `_createRunSummary` reads `state.runStartTime`, `state.isDailyChallenge`, `state.isWeeklyChallenge`, `state.seed`, etc. When called from `_onResumeSavedGame`, `state` is the initial `GameState()` (idle, no board). The calculation would produce incorrect duration (0) and incorrect seed (0).
   - What's unclear: Whether to (a) emit an intermediate state first then immediately end, or (b) create a dedicated helper.
   - Recommendation: Create `_createRunSummaryFromSave(PlayerState player, GameSaveState save)` that reads duration from `save.runStartTime` and seed from `save.seed`. Keeps the logic clean and avoids the state mutation race.

3. **Classic mode and CA smoothing**
   - What we know: Classic mode uses a finite board (`isFiniteBoard: true`) with a single biome. The CA smoothing pass operates on zone IDs — but classic mode has only one zone, so smoothing would be a no-op.
   - What's unclear: Does `generateChunk` in classic mode ever assign multiple zone IDs?
   - Recommendation: Add a guard in the smoothing insertion point: `if (board.isClassicMode) skip smoothing`. Safe to skip since biome rings don't exist in classic.

---

## Environment Availability

Step 2.6: SKIPPED (no external dependencies identified — phase is pure Dart code changes, no external tools, services, or CLIs required beyond the existing Flutter SDK).

---

## Project Constraints (from CLAUDE.md)

All directives from the project CLAUDE.md that apply to this phase:

| Constraint | Applies How |
|------------|-------------|
| Clean Architecture — GameEngine is pure domain logic | CA smoothing stays in `GameEngine` as static pure functions. No BLoC, no data layer changes except `GameSaveDataSource`. |
| No state in GameEngine (beyond `_removedMines`, `_mineMapCache`) | `_smoothZoneMap` is a pure static function — no new static state |
| Per-cell deterministic RNG pattern: `Random(seed ^ (globalRow * salt) ^ (globalCol * salt))` | CA smoothing RNG uses same pattern with unique salt |
| Freezed for immutable entities | `GameSaveState` (a plain Dart class, not Freezed) gains `generatorVersion` field. No Freezed regeneration needed. |
| `@Default([])` for new Freezed list fields | Not applicable — `generatorVersion` is not added to a Freezed class |
| No path aliases — use relative or full package imports | Any new imports use existing pattern |
| `build_runner` for code generation | Only needed if Freezed entities change — they do not in this phase |
| `flutter_lints` strict mode | New code follows same patterns; no new linter issues expected |
| Compatibility: Must not break existing saved game data | Handled by `generatorVersion` guard; legacy saves (no version field) default to version 1 |

---

## Sources

### Primary (HIGH confidence)
- Direct analysis: `lib/features/game/domain/engine/game_engine.dart` — `_generateMineMap`, `generateChunk`, `_hasMineAtGlobal`, `cellDistanceToSpawn`, `getZoneForDistance`, `_mineMapCache`
- Direct analysis: `lib/features/game/data/datasources/game_save_datasource.dart` — `saveGame()`, `loadGame()`, `GameSaveState`
- Direct analysis: `lib/features/game/presentation/bloc/game_bloc.dart` — `_onResumeSavedGame`, `_createRunSummary`, `_recordRunEnd`
- Direct analysis: `lib/features/game/presentation/bloc/game_state.dart` — `GameState`, `GameStatus`, `PowerUpPhase`
- Direct analysis: `lib/features/game/domain/entities/player_state.dart` — Freezed entity with `@Default` fields
- Direct analysis: `lib/features/game/domain/entities/biome_config.dart` — zone-to-biome mapping, zone distance boundaries
- Direct analysis: `lib/features/game/domain/entities/run_summary.dart` — `RunSummary` fields

### Secondary (MEDIUM confidence)
- `.planning/research/ARCHITECTURE.md` — Pattern 5 (Procedural Generation Smoothing), recommended CA post-pass approach
- `.planning/research/PITFALLS.md` — Pitfall 3 (Chunk Generation Seed Change), `generatorVersion` guidance

### Tertiary (LOW confidence)
- Conway's Life B/S notation interpretation for multi-state CA — standard interpretation, no project-specific citation needed

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new libraries; all patterns are established in codebase
- Architecture: HIGH — based on direct reading of all four integration point files
- Pitfalls: HIGH — derived from codebase patterns and existing PITFALLS.md research

**Research date:** 2026-03-25
**Valid until:** 2026-04-25 (stable codebase, no external dependencies to expire)
