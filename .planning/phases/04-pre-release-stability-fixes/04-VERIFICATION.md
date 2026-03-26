---
phase: 04-pre-release-stability-fixes
verified: 2026-03-26T10:00:00Z
status: passed
score: 8/8 must-haves verified
re_verification: false
---

# Phase 4: Pre-Release Stability Fixes — Verification Report

**Phase Goal:** Fix 8 critical/high stability issues from pre-release audit to ensure crash-free, data-safe release
**Verified:** 2026-03-26T10:00:00Z
**Status:** PASSED
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|---------|
| 1 | Game save in close() and _onQuitRun is awaited, not fire-and-forget | VERIFIED | `Future<void> close() async` with `await _gameSaveSource.saveGame` + retry pattern at lines 104-142 of game_bloc.dart |
| 2 | Coin addCoins call in _recordRunEnd is awaited | VERIFIED | `await _coinsSource.addCoins(summary.coinsEarned)` at line 1331 of game_bloc.dart; `Future<void> _recordRunEnd` at line 1282 |
| 3 | Save failure retries once silently before logging | VERIFIED | Nested try-catch in both close() and _onQuitRun: first catch triggers identical retry; second catch calls debugPrint only |
| 4 | Invalid PowerUpType or CellState index in saved data does not crash — shows toast and ends run | VERIFIED | Bounds guard at lines 113 and 160 of game_save_datasource.dart; SaveIncompatibleException caught in _onResumeSavedGame (line 309) emits `pendingToast: 'Save incompatible — starting fresh'` |
| 5 | Save file is preserved when enum corruption is detected (not deleted) | VERIFIED | `on SaveIncompatibleException { rethrow; }` at line 181-183 of game_save_datasource.dart; generic catch at line 186 (non-enum corruption) still deletes; BLoC catch branch does NOT call deleteSave() |
| 6 | Classic board started after a hardcore biome game does not inherit _biomeResolver | VERIFIED | `_biomeResolver = null;` at line 1104 of game_engine.dart inside createClassicBoard(), between _removedMines.clear() and `final spawnRow` |
| 7 | Achievement progress can never decrease — updateProgress uses max(old, new) | VERIFIED | `final newProgress = progress > achievement.progress ? progress : achievement.progress;` at line 553 of achievements_local_datasource.dart; `progress: newProgress` at line 557 (no blind overwrite) |
| 8 | Previously unlocked achievements preserve their unlockedAt timestamp | VERIFIED | `wasUnlocked` guard at line 554; `unlockedAt: wasUnlocked ? achievement.unlockedAt : ...` at lines 559-560 |
| 9 | Daily and weekly challenge dates are UTC-normalized | VERIFIED | `DateTime.now().toUtc()` at lines 14 and 72 of daily_challenge_local_datasource.dart; lines 20 and 78 of weekly_challenge_local_datasource.dart; no bare DateTime.now() calls remain in date-key generators |
| 10 | Coin balance and totalEarned are written atomically in a single Hive put | VERIFIED | Single `_box.put(_coinStateKey, {...})` in addCoins (line 35) and spendCoins (line 46) of coins_local_datasource.dart |
| 11 | Existing coin data migrates seamlessly to compound key on first read | VERIFIED | `_getCoinState()` reads `_coinStateKey` first; falls back to legacy `_balanceKey`/`_totalEarnedKey` on first access (lines 16-26); legacy keys are read-only (no _box.put for them) |
| 12 | App does not crash if Firebase fails to initialize and an error occurs | VERIFIED | `bool _firebaseInitialized = false;` at line 19 of main.dart; set to true at line 73 inside try block; `if (_firebaseInitialized)` guards both Crashlytics callbacks at lines 101 and 122; `FlutterError.presentError(details)` at line 100 is unconditional |
| 13 | Crashlytics calls are guarded by a boolean flag set after successful Firebase init | VERIFIED | 4 occurrences of `_firebaseInitialized` (declaration + assignment + 2 guard checks) confirmed in main.dart |
| 14 | InterstitialAd is disposed after dismissal or show failure | VERIFIED | `fullScreenContentCallback` set before `.show()` at line 62; `onAdDismissedFullScreenContent` disposes at line 64; `onAdFailedToShowFullScreenContent` disposes at line 67; null guard at line 61 |

**Score:** 14/14 observable truths verified (covering all 8 STAB requirements)

---

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `lib/features/game/presentation/bloc/game_bloc.dart` | Awaited saves in close() and _onQuitRun, pendingToast on enum error, awaited addCoins | VERIFIED | All patterns present; close() async, _onQuitRun async, _recordRunEnd async, all callers await _recordRunEnd (7 call sites) |
| `lib/features/game/data/datasources/game_save_datasource.dart` | Enum bounds validation with SaveIncompatibleException | VERIFIED | Class definition at line 11; PowerUpType guard at line 113; CellState guard at line 160; rethrow at line 183 |
| `lib/features/game/domain/engine/game_engine.dart` | Static _biomeResolver cleanup in createClassicBoard | VERIFIED | `_biomeResolver = null;` at line 1104 in correct position |
| `lib/features/achievements/data/datasources/achievements_local_datasource.dart` | max(old, new) guard in updateProgress with unlockedAt preservation | VERIFIED | max guard at line 553; wasUnlocked preservation at lines 554, 559-560; `progress: newProgress` not `progress: progress` |
| `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` | UTC-normalized date key | VERIFIED | `DateTime.now().toUtc()` at lines 14 (\_todayKey) and 72 (\_updateStreak yesterday); no bare DateTime.now() in key generators |
| `lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart` | UTC-normalized week key | VERIFIED | `DateTime.now().toUtc()` at lines 20 (\_thisWeekKey) and 78 (lastWeek in \_updateStreak) |
| `lib/features/coins/data/datasources/coins_local_datasource.dart` | Atomic compound coin state with migration | VERIFIED | `_coinStateKey` at line 10; `_getCoinState()` with legacy fallback at lines 16-26; single put in addCoins and spendCoins |
| `lib/main.dart` | Firebase init flag guarding Crashlytics callbacks | VERIFIED | Module-level `bool _firebaseInitialized = false;`; assigned after Firebase.initializeApp(); guards both error handlers |
| `lib/core/services/ad_service.dart` | InterstitialAd fullScreenContentCallback with dispose | VERIFIED | fullScreenContentCallback set before .show(); both onAdDismissed and onAdFailedToShow call ad.dispose() |

---

### Key Link Verification

| From | To | Via | Status | Details |
|------|-----|-----|--------|---------|
| game_save_datasource.dart loadGame() | game_bloc.dart _onResumeSavedGame() | SaveIncompatibleException thrown on invalid enum, caught in BLoC | WIRED | Rethrow at datasource line 183; caught at BLoC line 309; emits pendingToast without deleteSave() |
| game_bloc.dart close() | game_save_datasource.dart saveGame() | await with try-catch retry | WIRED | 2 await calls in close() (primary + retry); 2 in _onQuitRun (primary + retry); 1 additional at line 1113 |
| coins_local_datasource.dart _getCoinState() | Hive box | compound key with legacy migration fallback | WIRED | Reads _coinStateKey first; returns legacy key values as fallback map if absent |
| main.dart Firebase.initializeApp | main.dart FlutterError.onError callback | _firebaseInitialized flag guards FirebaseCrashlytics.instance calls | WIRED | `if (_firebaseInitialized)` at line 101 before recordFlutterFatalError |
| ad_service.dart showInterstitial | InterstitialAd.show() | fullScreenContentCallback set before show, dispose in callbacks | WIRED | Callback set at line 62; .show() called at line 70 (after callback); dispose in both success and failure paths |

---

### Data-Flow Trace (Level 4)

Not applicable — all artifacts are data sources and BLoC handlers (no UI rendering components). Data flows are verified via key link checks above.

---

### Behavioral Spot-Checks

Step 7b: SKIPPED — no runnable entry points available without starting the Flutter app/simulator. All fixes are in BLoC, datasource, and service layers verified via static analysis.

**Commit verification (proxy for behavioral correctness):**

| Commit | Description | Status |
|--------|-------------|--------|
| 3e3f8a4 | fix(04-01): enum bounds validation and biome resolver cleanup | VERIFIED — exists in git log |
| cf6ac48 | fix(04-01): await saves with retry, await addCoins, handle SaveIncompatibleException | VERIFIED — exists in git log |
| 421e585 | fix(04-03): guard Crashlytics calls with Firebase init flag | VERIFIED — exists in git log |
| e397e13 | fix(04-02): atomic coin writes with compound Hive key and legacy migration | VERIFIED — exists in git log |
| 16c87c3 | fix(04-02): UTC normalize _updateStreak yesterday key in daily challenge datasource | VERIFIED — exists in git log |
| 41ec017 | fix(04-03): dispose InterstitialAd via fullScreenContentCallback | VERIFIED — exists in git log |

---

### Requirements Coverage

**Note on STAB-01 through STAB-08:** These requirement IDs are defined in the phase CONTEXT file (`04-CONTEXT.md`) as internal stability audit identifiers. They do NOT appear in `.planning/REQUIREMENTS.md`, which tracks v1/v2 product requirements (VIS-xx, BUG-xx, ACH-xx). This is expected — the STAB IDs represent pre-release audit findings surfaced after the formal requirements were written. No orphaned requirements in REQUIREMENTS.md point to Phase 4.

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|---------|
| STAB-01 | 04-01-PLAN.md | Await game saves (fire-and-forget eliminated) | SATISFIED | close() async + await, _onQuitRun async + await, retry pattern verified |
| STAB-02 | 04-02-PLAN.md | Achievement regression guard (progress cannot decrease) | SATISFIED | max(old,new) guard + unlockedAt preservation verified |
| STAB-03 | 04-02-PLAN.md | Daily challenge date UTC normalization | SATISFIED | toUtc() on _todayKey, yesterday, _thisWeekKey, lastWeek verified |
| STAB-04 | 04-01-PLAN.md | Enum bounds validation (no RangeError crash) | SATISFIED | PowerUpType and CellState bounds guards throwing SaveIncompatibleException verified |
| STAB-05 | 04-01-PLAN.md | Static state cleanup (_biomeResolver cleared in createClassicBoard) | SATISFIED | `_biomeResolver = null;` in createClassicBoard verified |
| STAB-06 | 04-03-PLAN.md | Crashlytics guard against Firebase init failure | SATISFIED | _firebaseInitialized flag + 2 guards verified |
| STAB-07 | 04-03-PLAN.md | InterstitialAd disposal (memory leak prevention) | SATISFIED | fullScreenContentCallback + dispose in both callbacks verified |
| STAB-08 | 04-02-PLAN.md | Atomic coin writes (balance/totalEarned synchronized) | SATISFIED | Single compound Hive put per mutation + legacy migration verified |

**Requirements coverage:** 8/8 STAB requirements satisfied. 0 orphaned Phase 4 entries in REQUIREMENTS.md.

---

### Anti-Patterns Found

Scan of all 9 modified files for TODO/FIXME/placeholder/empty implementations:

| File | Pattern | Severity | Result |
|------|---------|----------|--------|
| All 9 modified files | TODO/FIXME/XXX/HACK | — | None found |
| All 9 modified files | `return null` / `return []` / `return {}` stubs | — | None found |
| coins_local_datasource.dart | `_box.put` for legacy keys | Blocker if present | Not found — legacy keys are read-only |
| daily_challenge_local_datasource.dart | bare `DateTime.now()` without toUtc() | Blocker if present | Not found — all date-key generators use toUtc() |
| game_bloc.dart | fire-and-forget `_gameSaveSource.saveGame` (no await) | Blocker if present | Not found — all 5 saveGame calls are awaited |

No anti-patterns found in any modified file.

---

### Human Verification Required

#### 1. Save retry on real device under I/O pressure

**Test:** Force-quit the app during an active game session on a mid-range Android device with low storage. Relaunch and verify the save was preserved (or gracefully degraded to a fresh start).
**Expected:** Game resumes from saved state, or if save failed after retry, user sees a toast "Save incompatible — starting fresh" rather than a crash.
**Why human:** Cannot simulate async I/O failure + app kill in static analysis.

#### 2. Enum corruption recovery UX

**Test:** Manually corrupt a Hive save file by writing an invalid enum index (e.g., PowerUpType index 99), then launch the app and attempt to resume the saved game.
**Expected:** Toast "Save incompatible — starting fresh" appears; app continues to a fresh run; save file is not deleted (can inspect Hive box).
**Why human:** Requires direct Hive box manipulation and UI observation.

#### 3. Achievement progress forward-only on repeat event

**Test:** Unlock an achievement, then force a lower progress value through a debug call to updateProgress. Verify the achievement stays at its current (higher) progress and unlockedAt is not changed.
**Expected:** Achievement progress does not regress; unlockedAt timestamp is preserved.
**Why human:** Requires debug hook or manual Hive state inspection.

#### 4. UTC date challenge reset behavior at midnight boundary

**Test:** Set device to a non-UTC timezone (e.g., UTC+5:30), play a daily challenge, then advance device time past UTC midnight. Verify the challenge correctly resets on UTC midnight rather than local midnight.
**Expected:** New challenge available at UTC midnight, not local midnight.
**Why human:** Requires timezone manipulation on device and timing observation.

#### 5. InterstitialAd memory profile

**Test:** Use the Flutter DevTools memory profiler to display interstitial ads repeatedly in a session. Verify ad objects are collected after dismissal (no memory growth).
**Expected:** Memory profile shows ad objects released after each fullScreenContentCallback dismissal.
**Why human:** Requires DevTools profiler session on device.

---

### Gaps Summary

No gaps found. All 8 STAB requirements are implemented, verified at code level across all three artifact levels (exists, substantive, wired), and backed by concrete git commits. The human verification items above are quality/behavioral confirmations, not blockers — the goal of "crash-free, data-safe release" is achievable with the current implementation.

---

_Verified: 2026-03-26T10:00:00Z_
_Verifier: Claude (gsd-verifier)_
