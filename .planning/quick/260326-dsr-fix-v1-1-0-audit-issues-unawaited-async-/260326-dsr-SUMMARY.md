---
phase: quick
plan: 01
subsystem: game-core
tags: [bugfix, async, performance, correctness]
dependency_graph:
  requires: []
  provides: [reliable-achievement-persistence, optimized-fog-rendering]
  affects: [game_bloc, game_board]
tech_stack:
  added: []
  patterns: [awaited-futures, integer-keyed-cache]
key_files:
  created: []
  modified:
    - lib/features/game/presentation/bloc/game_bloc.dart
    - lib/features/game/presentation/widgets/game_board.dart
key_decisions:
  - Removed debug bypass only from game_bloc.dart; daily_challenge_page.dart and dev_options_page.dart still reference dev_infinite_daily (out of scope)
  - Used containsKey+assignment pattern for chunk cache instead of putIfAbsent to avoid closure allocation
  - Issues 3 (unsafe orElse fallbacks) and 4 (weekly streak boundary) do not exist in current codebase -- skipped
metrics:
  duration: "3m 21s"
  completed: "2026-03-26"
  tasks_completed: 2
  tasks_total: 2
  files_modified: 2
---

# Quick Task 260326-dsr: Fix v1.1.0 Audit Issues Summary

Awaited all fire-and-forget async calls in game_bloc to prevent achievement/challenge data loss, removed debug bypass, and cached fog-of-war chunk lookups by integer key to eliminate per-cell string allocation.

## What Changed

### Task 1: Fix async/await and remove debug bypass in game_bloc.dart (f4c7aed)

**Unawaited async calls (Issues 1 + 2):**
- Changed `_updateAchievements` from `void` to `Future<void> async`
- Added `await` before all 13 `_achievementsSource.updateProgress(...)` calls
- Changed `_recordRunEnd` from `void` to `Future<void> async`
- Added `await` before `_dailyChallengeSource.recordAttempt(...)` call
- Added `await` before `_updateAchievements(summary)` call in `_recordRunEnd`

**Debug bypass removal (Issue 6):**
- Removed `infiniteDaily` variable and Hive box read for `dev_infinite_daily`
- Simplified guard to `if (_dailyChallengeSource.hasCompletedToday()) return;`
- Replaced `infiniteDaily` ternary for seed with direct `GameEngine.dailySeed(date)`
- Replaced `infiniteDaily` ternary for goal with direct `getTodayChallenge(date)`
- Removed now-unused `hive_flutter` and `app_constants` imports

### Task 2: Optimize fog-of-war hot path in game_board.dart (96a3df8)

**Chunk cache (Issue 5):**
- Added `chunkCache` map with integer key (`cx * 100003 + cy`) before the cell loop
- Replaced per-cell `'$chunkX,$chunkY'` string creation + map lookup with `getChunk(chunkX, chunkY)` call
- String allocation now happens once per unique chunk coordinate (~10-20 per frame) instead of once per visible cell (~400+ per frame)
- Imported `Chunk` type for proper cache typing

## Deviations from Plan

### Skipped Issues (not present in codebase)

**1. Issue 3 -- Unsafe orElse fallbacks:** The `allAchs.firstWhere(..., orElse: () => allAchs.first)` pattern does not exist in the current code. The `_updateAchievements` method uses direct `updateProgress` calls with string IDs, not achievement lookups. No `daily_10_completions`, `daily_30_completions`, or `weekly_5_completions` achievement IDs exist.

**2. Issue 4 -- Weekly streak boundary:** No `weekly_challenge_local_datasource.dart` file exists. The `_weeklyChallengeSource` field is not present in `GameBloc`. Weekly challenges appear to not be implemented in the current codebase.

### Out-of-scope Discovery

The `dev_infinite_daily` key is still referenced in:
- `lib/features/daily_challenge/presentation/pages/daily_challenge_page.dart:61`
- `lib/features/settings/presentation/pages/dev_options_page.dart:482-503`

These are the UI toggle (dev settings) and page-level check. The plan scoped removal to game_bloc.dart only. The remaining references are harmless in production (`kDebugMode` guard) but could be cleaned up in a follow-up task.

## Verification

- `dart analyze lib/features/game/presentation/bloc/game_bloc.dart` -- no issues
- `dart analyze lib/features/game/presentation/widgets/game_board.dart` -- no issues
- `dart analyze lib/` -- 1 pre-existing worktree artifact error (type path mismatch), no new issues
- Zero unawaited `updateProgress()` or `recordAttempt()` calls in game_bloc.dart
- `dev_infinite_daily` removed from game_bloc.dart
- Fog-of-war uses integer-keyed chunk cache

## Known Stubs

None.

## Self-Check: PASSED

- game_bloc.dart: FOUND
- game_board.dart: FOUND
- Commit f4c7aed: FOUND
- Commit 96a3df8: FOUND
