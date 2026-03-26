---
phase: 04-pre-release-stability-fixes
plan: 02
subsystem: achievements, daily_challenge, coins
tags: [data-integrity, hive, achievements, coins, utc, atomicity]
dependency_graph:
  requires: []
  provides: [STAB-02, STAB-03, STAB-08]
  affects: [achievements, daily_challenge, weekly_challenge, coins]
tech_stack:
  added: []
  patterns: [compound-hive-key, max-guard, utc-normalization, legacy-migration]
key_files:
  created: []
  modified:
    - lib/features/achievements/data/datasources/achievements_local_datasource.dart
    - lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart
    - lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart
    - lib/features/coins/data/datasources/coins_local_datasource.dart
decisions:
  - "Achievement updateProgress uses max(old, new) guard — forward-only progress per D-06"
  - "wasUnlocked check preserves original unlockedAt timestamp — prevents clearing on repeat call"
  - "UTC normalization applied to all date-key generators in daily and weekly challenge datasources"
  - "Atomic compound Hive key for coin state replaces two sequential puts — single _box.put per mutation"
  - "Legacy coin keys (coin_balance, coins_total_earned) kept as read-only migration fallback — no data loss"
metrics:
  duration_minutes: 12
  completed_date: "2026-03-26"
  tasks_completed: 2
  files_modified: 4
---

# Phase 04 Plan 02: Data Integrity Fixes Summary

**One-liner:** Achievement regression guard (max progress), UTC date normalization for challenge keys, and atomic compound Hive coin writes with backward-compatible legacy migration.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Achievement regression guard + daily/weekly UTC normalization | 421e585 (merged via parallel agent) | achievements_local_datasource.dart, daily_challenge_local_datasource.dart, weekly_challenge_local_datasource.dart |
| 2 | Atomic coin writes with compound Hive key and legacy migration | e397e13 | coins_local_datasource.dart |
| 2-deviation | UTC normalize _updateStreak yesterday key in daily challenge | 16c87c3 | daily_challenge_local_datasource.dart |

## What Was Built

### Achievement Regression Guard (STAB-02)

`updateProgress()` in `achievements_local_datasource.dart` previously blindly overwrote progress with the incoming value, allowing progress to decrease if an older or lower value arrived. The fix:

- `newProgress = progress > achievement.progress ? progress : achievement.progress` — forward-only guard
- `wasUnlocked` check preserves the original `unlockedAt` timestamp if the achievement was already unlocked — prevents timestamp clearing on repeat calls
- Previously unlocked achievements stay unlocked regardless of incoming progress value

### UTC Date Normalization (STAB-03)

Challenge date/week keys are now derived from `DateTime.now().toUtc()` across all three generators:

- `_todayKey` in `DailyChallengeLocalDataSource` — was `DateTime.now()`, now `DateTime.now().toUtc()`
- `_yesterdayKey` in `_updateStreak()` — was `DateTime.now()`, now `DateTime.now().toUtc()` (deviation fix)
- `_thisWeekKey` in `WeeklyChallengeLocalDataSource` — was `DateTime.now()`, now `DateTime.now().toUtc()`
- `lastWeek` in `_updateStreak()` — was `DateTime.now()`, now `DateTime.now().toUtc()`

Per D-08: clean switch with no migration. Worst case is one reset on update day for users in UTC+N timezones.

### Atomic Coin Writes (STAB-08)

`CoinsLocalDataSource` previously performed two sequential `_box.put()` calls in `addCoins()` — one for balance, one for totalEarned. If the app terminated between the two puts, the state would be desynchronized.

The fix uses a single compound key `coin_state` holding both fields as a map:

- `_getCoinState()` reads from `coin_state` compound key first; falls back to legacy `coin_balance` / `coins_total_earned` keys for backward-compatible migration
- `addCoins()` — single `_box.put(_coinStateKey, {...})` with both fields
- `spendCoins()` — single `_box.put(_coinStateKey, {...})` with updated balance only (totalEarned unchanged — spending is not earning)
- `Map<String, dynamic>.from(existing as Map)` avoids `LinkedHashMap<dynamic, dynamic>` cast errors from Hive
- Legacy keys kept as harmless read-only orphans — zero data loss on upgrade

## Decisions Made

| Decision | Rationale |
|----------|-----------|
| max(old, new) guard not `>=` | Equal values are a no-op on progress field, prevents unnecessary writes |
| wasUnlocked preserves unlockedAt | Original unlock time is user-meaningful data; should not reset |
| UTC normalization no migration | Per D-08: accept one-time reset on upgrade day rather than complex migration |
| Legacy coin keys read-only | Orphan keys cost negligible storage; deleting risks data loss during migration window |
| spendCoins does not update totalEarned | Semantic consistency — totalEarned tracks coins ever earned, not current balance |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical functionality] UTC normalize _updateStreak yesterday key**
- **Found during:** Task 1 verification — `grep -n "DateTime.now()"` revealed bare call at line 72
- **Issue:** `_updateStreak()` in `daily_challenge_local_datasource.dart` computed `yesterday` using `DateTime.now()` without `.toUtc()`, creating a local-timezone key that would not match UTC-normalized `_todayKey` lookups, causing streak miscalculation for users in non-UTC timezones
- **Fix:** Changed to `DateTime.now().toUtc().subtract(const Duration(days: 1))`
- **Files modified:** lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart
- **Commit:** 16c87c3

## Known Stubs

None — all data paths are fully wired with no placeholder values.

## Self-Check: PASSED

Files exist:
- lib/features/achievements/data/datasources/achievements_local_datasource.dart — FOUND
- lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart — FOUND
- lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart — FOUND
- lib/features/coins/data/datasources/coins_local_datasource.dart — FOUND

Commits verified: e397e13, 16c87c3 in git log.
