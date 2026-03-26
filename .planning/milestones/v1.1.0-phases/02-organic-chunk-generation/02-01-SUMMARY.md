---
phase: 02-organic-chunk-generation
plan: 01
subsystem: game-engine
tags: [biome, ca-smoothing, save-system, version-guard]
dependency_graph:
  requires: []
  provides: [CA-smoothed biome zones, generatorVersion save tracking, graceful version mismatch end-run]
  affects: [game_engine, game_save_datasource, game_bloc, game_state, cell, game_board]
tech_stack:
  added: []
  patterns: [cellular-automata-majority-rule, moore-neighborhood, freezed-field-addition]
key_files:
  created: []
  modified:
    - lib/features/game/domain/engine/game_engine.dart
    - lib/features/game/data/datasources/game_save_datasource.dart
    - lib/features/game/presentation/bloc/game_bloc.dart
    - lib/features/game/presentation/bloc/game_state.dart
    - lib/features/game/presentation/bloc/game_state.freezed.dart
    - lib/features/game/domain/entities/cell.dart
    - lib/features/game/domain/entities/cell.freezed.dart
    - lib/features/game/presentation/widgets/game_board.dart
decisions:
  - "CA smoothing is a post-pass only; mine placement RNG salts are never touched"
  - "pendingToast added to GameState as String? to carry version mismatch message"
  - "biomeResolver parameter not used in game_board.dart paint — simplified to direct BiomeConfig.forZone(cell.biomeZone)"
  - "isHardcoreMode omitted from RunSummary in version mismatch path — field does not exist in codebase"
metrics:
  duration_minutes: 25
  completed_date: "2026-03-25"
  tasks_completed: 2
  files_changed: 8
---

# Phase 02 Plan 01: Organic Chunk Generation Summary

**One-liner:** CA majority-rule zone smoothing for organic biome boundaries, plus generatorVersion=2 guard for graceful save invalidation on algorithm changes.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Add generatorVersion guard to save system and game bloc | 6e70cf4 | game_engine.dart, game_save_datasource.dart, game_bloc.dart, game_state.dart, game_state.freezed.dart |
| 2 | Implement CA zone smoothing and per-cell biome rendering | c0338b3 | game_engine.dart, cell.dart, cell.freezed.dart, game_board.dart |

## What Was Built

### Task 1: generatorVersion Guard

- `GameEngine.generatorVersion = 2` constant added
- `saveGame()` writes `'generatorVersion': GameEngine.generatorVersion` at top-level in saveData map (not inside 'player' sub-object)
- `loadGame()` reads `data['generatorVersion'] as int? ?? 1` — legacy saves default to version 1
- `GameSaveState` gains `final int generatorVersion` field with `this.generatorVersion = 1` default
- `_onResumeSavedGame` checks `save.generatorVersion != GameEngine.generatorVersion` before emitting playing state
- Version mismatch path: `deleteSave()`, build `RunSummary` from save data, `_recordRunEnd()`, emit `GameStatus.runOver` with `pendingToast`
- `_createRunSummary` is NOT modified

### Task 2: CA Zone Smoothing

- `Cell` entity gains `@Default(0) int biomeZone` field (smoothed zone for rendering)
- `_buildZoneMap` static method: builds raw per-cell zone grid (chunkSize x chunkSize) using `cellDistanceToSpawn` + `getZoneForDistance`
- `_smoothZoneMap` static method: applies 1 Moore-neighborhood CA majority-rule pass; ties keep current zone; out-of-chunk neighbors use raw zone formula (no cross-chunk dependency)
- `generateChunk` calls `_buildZoneMap` then `_smoothZoneMap` AFTER mine placement and first-click removal, BEFORE cell building
- Cell constructor receives `biomeZone: cellZone` (smoothed value)
- Per-cell loot spawn rates and hot cell chance now use `cellBiome = BiomeConfig.forZone(cellZone)` (smoothed biome, matching the displayed color)
- `game_board.dart` renderer: when chunk is available, uses `BiomeConfig.forZone(cell.biomeZone)`; falls back to raw distance formula for unloaded chunks
- Mine placement RNG salts (`73856093`, `19349663`) unchanged
- `_hasMineAtGlobal` and `_mineMapCache` not modified

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] pendingToast field missing from GameState**
- **Found during:** Task 1
- **Issue:** Plan referenced `pendingToast` field in `GameState` constructor but the field did not exist in the Freezed class
- **Fix:** Added `String? pendingToast` to `GameState` Freezed class; regenerated `game_state.freezed.dart`
- **Files modified:** `lib/features/game/presentation/bloc/game_state.dart`, `lib/features/game/presentation/bloc/game_state.freezed.dart`
- **Commit:** 6e70cf4

**2. [Rule 1 - Bug] isHardcoreMode does not exist in codebase**
- **Found during:** Task 1
- **Issue:** Plan's RunSummary constructor call included `isHardcoreMode: save.isHardcoreMode` but neither `GameSaveState` nor `RunSummary` have this field — it is not implemented in the codebase
- **Fix:** Omitted `isHardcoreMode` from both `GameSaveState` additions and the version mismatch `RunSummary` constructor call
- **Files modified:** none (omission, not a change)
- **Commit:** 6e70cf4

**3. [Rule 1 - Bug] biomeResolver not available in game_board.dart paint method**
- **Found during:** Task 2
- **Issue:** Plan suggested using `biomeResolver!(cell.biomeZone)` for custom skin resolvers, but no `biomeResolver` parameter or variable exists in the `_BoardPainter.paint` method
- **Fix:** Simplified to `BiomeConfig.forZone(cell.biomeZone)` directly (matching existing pattern in the codebase)
- **Files modified:** `lib/features/game/presentation/widgets/game_board.dart`
- **Commit:** c0338b3

## Known Stubs

None — all data is wired end-to-end. `biomeZone` is computed during chunk generation, stored in Cell, and read by the renderer.

## Verification Results

- `dart analyze` — No issues found
- `dart run build_runner build` — Succeeded, 68 outputs written
- `grep "generatorVersion"` — Present in engine, datasource (save + load), bloc, GameSaveState
- `grep "_smoothZoneMap"` — Method defined and called in game_engine.dart
- `grep "cell.biomeZone"` — Used in game_board.dart renderer
- `grep "73856093"` — Mine RNG salt unchanged (present in _generateMineMap and generateChunk loot RNG setup)
- `_hasMineAtGlobal` — No biomeZone or smoothZone references

## Self-Check: PASSED

Files verified:
- lib/features/game/domain/engine/game_engine.dart — FOUND
- lib/features/game/data/datasources/game_save_datasource.dart — FOUND
- lib/features/game/presentation/bloc/game_bloc.dart — FOUND
- lib/features/game/presentation/bloc/game_state.dart — FOUND
- lib/features/game/domain/entities/cell.dart — FOUND
- lib/features/game/presentation/widgets/game_board.dart — FOUND

Commits verified:
- 6e70cf4 — FOUND
- c0338b3 — FOUND
