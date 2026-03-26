# Phase 2: Organic Chunk Generation - Context

**Gathered:** 2026-03-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Apply cellular automata smoothing to biome zone boundaries so they appear organic and curved instead of squared/diamond-shaped. Add a `generatorVersion` field to save data so in-progress runs are gracefully ended when generation changes.

</domain>

<decisions>
## Implementation Decisions

### Smoothing Algorithm
- **D-01:** Use 1-2 cellular automata passes with majority-rule (B5/S5) for subtle smoothing. Rounds off sharp corners while keeping biome shapes readable. Minimal impact on game balance.
- **D-02:** Smoothing affects visual biome assignment only, NOT mine density. Mine placement stays based on original per-cell distance calculation. This preserves game balance at biome borders.

### Save Compatibility
- **D-03:** Add `generatorVersion` integer field to save data. On version mismatch when loading, show a dialog: "Map generation improved — your run has ended." Award partial score for the interrupted run. Clean, honest UX.
- **D-04:** `generatorVersion` starts at 1 for the current generation, increments to 2 with the smoothing change.

### Visual Transition
- **D-05:** Hard edge with smooth shape — clean color boundary between biomes, but the shape itself is organic/curved instead of squared. No gradient blending. Simplest implementation — just change zone assignment per cell.

### Seed Determinism
- **D-06:** Use a separate deterministic RNG (seeded from the game seed with a unique salt) for the CA smoothing pass. Same seed always produces identical smoothed output. No special daily challenge handling needed — smoothing is deterministic everywhere.

### Claude's Discretion
- Exact CA neighborhood rule parameters (Moore vs Von Neumann, threshold count)
- Number of CA passes (1 or 2) based on visual testing
- The unique RNG salt for the smoothing pass
- `generatorVersion` field naming and placement in save schema
- Exact dialog text and partial score calculation for version mismatch end-run

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Game Engine (chunk generation)
- `lib/features/game/domain/engine/game_engine.dart` — Core generation: `generateChunk()` (line 44), `_generateMineMap()` (line 158), per-cell deterministic RNG pattern, `_removedMines` static set, Phase 1 (mine placement) and Phase 2 (clusters) structure
- `lib/features/game/domain/engine/game_engine.dart` lines 184-215 — Per-cell biome assignment using `cellDistanceToSpawn` and `getZoneForDistance` — this is where zone boundaries are determined

### Save System (version guard)
- `lib/features/game/data/datasources/game_save_datasource.dart` — `saveGame()` (line 40) and `loadGame()` (line 103). No `generatorVersion` field exists yet.
- `lib/features/game/domain/entities/player_state.dart` — Freezed entity, Hive-persisted. Phase 1 added `flaggedMinePositions` field here.

### Biome Configuration
- `lib/features/game/domain/entities/biome_config.dart` — `BiomeConfig.forZone()` maps zone numbers to biome parameters (density, colors, etc.)

### Phase 1 Decisions (carry forward)
- `.planning/phases/01-bug-fixes-visual-correctness/01-CONTEXT.md` — Per-cell deterministic RNG must be preserved; `_removedMines` untouched

### Research (project-level)
- `.planning/research/ARCHITECTURE.md` — Integration points for chunk generation smoothing
- `.planning/research/PITFALLS.md` — Save compatibility risks with generation changes

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- Per-cell deterministic RNG pattern (`seed ^ (globalRow * salt1) ^ (globalCol * salt2)`) — reuse same pattern for CA smoothing RNG
- `getZoneForDistance()` + `cellDistanceToSpawn()` — current zone assignment functions, smoothing operates as post-pass on their output
- `_mineMapCache` — existing chunk cache, may need invalidation if zone assignments change

### Established Patterns
- Generation is split into Phase 1 (mine placement) and Phase 2 (clusters) — CA smoothing inserts as Phase 0 (zone assignment) or Phase 3 (post-pass on zone display)
- All RNGs use `dart:math Random(seed)` with position-derived seeds for determinism
- Chunk size is `chunkSize` (8x8) constant

### Integration Points
- CA smoothing needs to consider neighboring chunks for seamless boundaries — use `_hasMineAtGlobal` pattern to query neighbor chunk zones
- `game_save_datasource.dart` needs `generatorVersion` in both `saveGame()` and `loadGame()`
- `GameBloc` needs to handle version mismatch detection and end-run dialog

</code_context>

<specifics>
## Specific Ideas

- Smoothing should make biome boundaries look like natural terrain, not geometric shapes
- The end-run dialog should feel fair, not punitive — award partial score
- CA smoothing must be a pure post-pass that never changes mine placement RNG

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-organic-chunk-generation*
*Context gathered: 2026-03-25*
