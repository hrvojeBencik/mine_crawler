---
phase: 04-pre-release-stability-fixes
plan: 01
subsystem: game
tags: [flutter, bloc, hive, save-system, enum-validation, async]

# Dependency graph
requires:
  - phase: 03-achievement-expansion-exploration-polish
    provides: GameBloc with pendingToast, isHardcoreMode, _biomeResolver static field on GameEngine
provides:
  - SaveIncompatibleException class with rethrow pattern preserving save file on enum corruption
  - Awaited saveGame calls in close() and _onQuitRun with single-retry on failure
  - Awaited addCoins in _recordRunEnd
  - _biomeResolver = null in createClassicBoard to prevent hardcore biome leak
  - SaveIncompatibleException caught in _onResumeSavedGame with pendingToast (save preserved)
affects: [game-save-system, game-startup-resume, classic-mode]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "SaveIncompatibleException rethrown from datasource, caught in BLoC — datasource does not delete, BLoC decides fate"
    - "Try-catch-retry pattern for async saves: first failure triggers identical retry, second failure logs via debugPrint"
    - "Async propagation from _recordRunEnd up through _emitSafeReveal/_handleDetonation to BLoC event handlers"

key-files:
  created: []
  modified:
    - lib/features/game/data/datasources/game_save_datasource.dart
    - lib/features/game/domain/engine/game_engine.dart
    - lib/features/game/presentation/bloc/game_bloc.dart

key-decisions:
  - "SaveIncompatibleException is rethrown from datasource (save preserved), NOT caught with deletion — BLoC emits pendingToast and lets user start fresh without wiping potentially-recoverable data"
  - "close() uses async/await with retry-once pattern — BLoC dispose is awaited by flutter_bloc framework in 8.x+"
  - "_biomeResolver cleared in createClassicBoard (not only in createBoard) so finite classic boards after hardcore don't inherit biome density"

patterns-established:
  - "Pattern: Enum bounds validation guard before CellState.values[index] and PowerUpType.values[index] lookups in save deserialization"
  - "Pattern: Fire-and-forget saves are forbidden — all saveGame() calls must be awaited with retry"

requirements-completed: [STAB-01, STAB-04, STAB-05]

# Metrics
duration: 15min
completed: 2026-03-26
---

# Phase 4 Plan 1: Save Crash-Safety Summary

**Hardened game-save path: awaited saves with retry, enum index guards throwing SaveIncompatibleException (save preserved), and _biomeResolver cleared in createClassicBoard**

## Performance

- **Duration:** ~15 min
- **Started:** 2026-03-26T08:00:00Z
- **Completed:** 2026-03-26T08:06:13Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Added `SaveIncompatibleException` to `GameSaveDataSource` with rethrow pattern — enum corruption no longer deletes the save file
- Validated `PowerUpType` and `CellState` enum indices before lookup in `loadGame()`, throwing structured exception instead of RangeError crash
- Made `close()` and `_onQuitRun` async with try-catch-retry save pattern — fire-and-forget saves eliminated
- Made `_recordRunEnd` async and awaited `_coinsSource.addCoins` — coins now reliably persisted before state transitions
- Cleared `_biomeResolver` in `createClassicBoard()` — hardcore biome density no longer leaks into subsequent classic runs
- `_onResumeSavedGame` catches `SaveIncompatibleException`, emits `pendingToast: 'Save incompatible — starting fresh'` without deleting the save

## Task Commits

Each task was committed atomically:

1. **Task 1: Enum bounds validation in GameSaveDataSource + static cleanup in GameEngine** - `3e3f8a4` (fix)
2. **Task 2: Await saves in close() and _onQuitRun, await addCoins, handle SaveIncompatibleException** - `cf6ac48` (fix)

## Files Created/Modified
- `lib/features/game/data/datasources/game_save_datasource.dart` - Added `SaveIncompatibleException` class, enum bounds guards for PowerUpType and CellState, rethrow before generic catch
- `lib/features/game/domain/engine/game_engine.dart` - Added `_biomeResolver = null;` in `createClassicBoard()` between `_removedMines.clear()` and `final spawnRow`
- `lib/features/game/presentation/bloc/game_bloc.dart` - Made close() async, _onQuitRun async (both with retry), _recordRunEnd async (awaited addCoins), all callers async-propagated, SaveIncompatibleException caught in _onResumeSavedGame

## Decisions Made
- SaveIncompatibleException is rethrown from datasource (not caught-and-deleted): BLoC decides fate. This preserves potentially-recoverable data and lets future versions handle the save differently.
- Retry-once pattern (not retry-N): keeps close() fast; a second write failure is unlikely to succeed and is logged via debugPrint.
- `_biomeResolver` cleared in `createClassicBoard` in addition to `createBoard` — covers the code path used by classic finite boards after hardcore runs.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None - `dart analyze lib/features/game/` reported no issues after all changes.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Save crash-safety hardened; ready for Plan 02 (remaining stability fixes in phase 04)
- No blockers

---
*Phase: 04-pre-release-stability-fixes*
*Completed: 2026-03-26*
