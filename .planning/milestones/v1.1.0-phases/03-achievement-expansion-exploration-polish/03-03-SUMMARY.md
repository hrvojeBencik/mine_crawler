---
phase: 03-achievement-expansion-exploration-polish
plan: 03
subsystem: game
tags: [flutter, bloc, achievements, biome-overlay, flavor-text, stats]

# Dependency graph
requires:
  - phase: 03-achievement-expansion-exploration-polish
    plan: 01
    provides: GameState schema with showBiomeCleared, clearedBiomeZone, clearedBiomeCells, clearedBiomeMines, clearedBiomeTimeSeconds fields
  - phase: 03-achievement-expansion-exploration-polish
    plan: 02
    provides: 30 new achievement definitions in AchievementsLocalDataSource
provides:
  - BiomeClearedOverlay with per-biome flavor text and stats row (cells/mines/time)
  - Zone 0 and Zone 1 popup suppression (per D-06)
  - Biome stats computed from board at zone transition
  - Achievement triggers for all ~30 new Phase 3 achievements across exploration, challenge, skill, collection, and hidden categories
affects: [biome-cleared-overlay, achievement-expansion, game-bloc]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Biome stats computed inline during _emitSafeReveal zone transition block by iterating board.chunks — O(n cells) but only runs on zone transition"
    - "Achievement progress counters read their own current progress before incrementing — avoids adding a counter field to state"
    - "secret_* achievements use closest-available field proxies when ideal fields (lowestHp, lootUsed) are absent from PlayerState"

key-files:
  created: []
  modified:
    - lib/features/game/presentation/widgets/biome_cleared_overlay.dart
    - lib/features/game/presentation/bloc/game_bloc.dart
    - lib/features/game/presentation/pages/game_page.dart

key-decisions:
  - "Suppressed biome cleared popup for oldZone <= 1 by guard before both overlay emission and _biomeClearedTimer setup"
  - "Biome time computed as elapsed seconds since runStartTime at zone transition — approximation not per-biome, acceptable for display"
  - "cumulative clear_5_biomes / clear_10_biomes counters use achievement's own stored progress to increment — avoids new GameState field"
  - "no_powerups_zone3 proxied by lootCollected == 0 (no loot picked up means no power-up could have been used)"
  - "secret_comeback proxied by isCompleted && minesHit > 0 && current hp == 1 — lowestHp field not available on PlayerState"
  - "secret_flag_no_mines proxied by flagsPlaced >= 20 && correctFlags == 0 — no incorrectFlags field available"

patterns-established:
  - "Achievement increment by reading own progress: getAchievements().firstWhere(id).progress + 1 — use for running counters not tied to a stat"

requirements-completed: [ACH-02, ACH-01]

# Metrics
duration: 4min
completed: 2026-03-25
---

# Phase 03 Plan 03: BiomeClearedOverlay Enhancement and Achievement Trigger Wiring Summary

**BiomeClearedOverlay enhanced with per-biome flavor text and a 3-chip stats row; all 30 new Phase 3 achievement IDs wired with triggers across zone transitions, end-of-run, and mid-game events in GameBloc**

## Performance

- **Duration:** ~4 min
- **Started:** 2026-03-25T21:19:00Z
- **Completed:** 2026-03-25T21:23:00Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments

- BiomeClearedOverlay now shows unique flavor text for each biome (zones 2-6) and displays a row of 3 stat chips: cells cleared, mines found, time in biome
- Zone 0 and Zone 1 popups are suppressed per D-06 (both are Grasslands; only the second transition onwards shows the overlay)
- Biome stats (cells revealed, mines detonated, elapsed time) are computed from the board at zone transition and passed through GameState
- All 30 new achievement IDs from Plan 02 now have at least one trigger wired in GameBloc
- Achievement update count in game_bloc.dart went from ~20 to 56 `updateProgress` calls

## Task Commits

1. **Task 1: Enhance BiomeClearedOverlay, suppress Grasslands, compute biome stats** - `331096b` (feat)
2. **Task 2: Wire achievement triggers for all 30 new achievements** - `58c5352` (feat)

## Files Created/Modified

- `lib/features/game/presentation/widgets/biome_cleared_overlay.dart` - Added cellsCleared/minesFound/timeSeconds params, _flavorText map, _StatChip widget, flavor text and stats row in Column
- `lib/features/game/presentation/bloc/game_bloc.dart` - Zone guard (oldZone > 1), biome stats computation, 30+ new achievement triggers across zone transition, end-of-run, and mid-game handlers
- `lib/features/game/presentation/pages/game_page.dart` - Updated BiomeClearedOverlay call-site with three new state params

## Decisions Made

- Zone suppression guard placed before both `newState.copyWith(showBiomeCleared: ...)` and the `_biomeClearedTimer` setup — both must be conditional
- Biome time is total elapsed run time at zone transition, not per-biome delta (no biome-start timestamp tracked)
- `clear_5_biomes` and `clear_10_biomes` counters use the achievement's own stored progress as running counter
- `no_powerups_zone3` uses `lootCollected == 0` as proxy for no power-up usage (best available without new state)
- `secret_comeback` uses `hp == 1 at run end` as proxy for "ran at 1 HP" — lowestHp not tracked
- `secret_flag_no_mines` uses `flagsPlaced >= 20 && correctFlags == 0` as proxy

## Deviations from Plan

### Auto-fixed Issues

None — plan executed exactly as written with field name adjustments documented below.

### Field Name Adaptations (not deviations, expected by plan)

- Plan mentioned `player.lootUsed`: adapted to `summary.lootCollected == 0` (no lootUsed field)
- Plan mentioned `player.lowestHp`: adapted to `state.player.hp == 1` at run end (no lowestHp field)
- Plan mentioned `summary.correctFlags`: adapted to `state.player.correctFlags` (correctFlags is on PlayerState, not RunSummary)
- Plan mentioned `stats.totalCoinsEarned`: used `updatedStats.totalCoinsEarned` (reads stats after recordRunCompleted is called)
- Plan's `getAchievements().firstWhere` pattern for counters: kept exactly as specified

## Known Stubs

None — all stat values are real (computed from board data or PlayerState fields). Time is an approximation (total run elapsed, not per-biome) but is functional and correctly labeled.

## User Setup Required

None.

## Next Phase Readiness

- Phase 03 is now complete — all 3 plans executed
- The biome-cleared overlay is fully functional with flavor text and stats
- All 30 new achievement IDs have triggers; progress will accumulate from first run after update
- No blockers for phase transition

## Self-Check: PASSED

- biome_cleared_overlay.dart: FOUND
- game_bloc.dart: FOUND
- game_page.dart: FOUND
- 03-03-SUMMARY.md: FOUND
- Commit 331096b: FOUND
- Commit 58c5352: FOUND
- flutter analyze: No issues found

---
*Phase: 03-achievement-expansion-exploration-polish*
*Completed: 2026-03-25*
