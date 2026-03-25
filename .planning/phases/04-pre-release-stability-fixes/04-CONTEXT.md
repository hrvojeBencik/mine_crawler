# Phase 4: Pre-Release Stability Fixes - Context

**Gathered:** 2026-03-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Fix 8 critical/high stability issues identified in the pre-release audit to ensure a crash-free, data-safe release. All fixes are surgical — no architectural changes, no new features. Each fix targets a specific code site with a concrete behavior change.

</domain>

<decisions>
## Implementation Decisions

### Save Operation Safety (STAB-01, STAB-08)
- **D-01:** All save operations in GameBloc.close() and _onQuitRun must be awaited — no more fire-and-forget futures
- **D-02:** On save failure: silent retry once, then log to Crashlytics. No user-visible error (Hive failures are rare)
- **D-03:** Coin writes (balance + totalEarned) must be combined into a single compound Hive key (map/object). One put = atomic. Eliminates the desync risk from two sequential puts
- **D-04:** Coin addCoins() call in GameBloc must also be awaited

### Achievement Regression Guard (STAB-02)
- **D-05:** Apply max(old, new) guard universally in updateProgress() — no achievement can ever regress regardless of type
- **D-06:** No recovery of previously regressed data — guard forward only. The max() guard ensures progress only improves from here

### Daily Challenge Date Normalization (STAB-03)
- **D-07:** Normalize all daily/weekly challenge dates to UTC: DateTime.now().toUtc() in _todayKey and seed generation
- **D-08:** Clean switch to UTC with no migration handling. Daily challenges reset every 24h — worst case is one early reset on update day

### Enum Bounds Validation (STAB-04)
- **D-09:** Validate enum indices before deserialization in game_save_datasource.dart. Check PowerUpType and CellState values are within range
- **D-10:** On invalid enum: show 'Save incompatible' dialog and end run gracefully, reusing the existing pendingToast pattern from Phase 2 (generatorVersion guard). Save is preserved but run ends

### Static State Cleanup (STAB-05)
- **D-11:** Clear _biomeResolver in GameEngine.createClassicBoard() — it currently leaks from biome-overridden games into classic games

### Crashlytics Guard (STAB-06)
- **D-12:** Guard FlutterError.onError and runZonedGuarded callbacks against Firebase not being initialized. Check Firebase availability before calling FirebaseCrashlytics.instance

### Ad Disposal (STAB-07)
- **D-13:** Dispose InterstitialAd in onAdDismissedFullScreenContent and onAdFailedToShowFullScreenContent callbacks, per Google Mobile Ads SDK recommendation

### Claude's Discretion
- Exact retry mechanism for save failures (Timer, Future.delayed, immediate retry)
- Whether to add a boolean flag tracking Firebase init success vs checking dynamically
- Specific error messages for enum corruption dialog (as long as it reuses pendingToast pattern)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Core Game State
- `lib/features/game/presentation/bloc/game_bloc.dart` — Primary BLoC with save calls (lines 113, 1046, 1070), achievement updates (lines 1381-1557), coin awards (line 1288)
- `lib/features/game/domain/engine/game_engine.dart` — Static state fields (_removedMines, _biomeResolver, _mineMapCache) and daily seed generation
- `lib/features/game/data/datasources/game_save_datasource.dart` — Enum deserialization (lines 106, 149) with try-catch delete pattern

### Achievement System
- `lib/features/achievements/data/datasources/achievements_local_datasource.dart` — updateProgress() at lines 546-558 with blind overwrite

### Daily Challenge
- `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` — _todayKey getter using DateTime.now() without UTC

### Coins
- `lib/features/coins/data/datasources/coins_local_datasource.dart` — addCoins/spendCoins with two sequential Hive puts

### App Initialization
- `lib/main.dart` — Firebase init try-catch (lines 67-74), unguarded Crashlytics calls (lines 96-99, 113-118)

### Ads
- `lib/core/services/ad_service.dart` — InterstitialAd lifecycle without dispose callbacks (line 60+), unused dispose() method (line 114)

### Phase 2 Pattern (reuse for enum guard)
- `.planning/phases/02-organic-chunk-generation/02-01-PLAN.md` — generatorVersion guard implementation pattern with pendingToast

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **pendingToast pattern (Phase 2):** GameState already has a String? pendingToast field and BlocListener in GamePage that shows toasts. Reuse for enum corruption dialog
- **PowerUpPhase state machine (Phase 1):** Pattern for structured enum-based state transitions, relevant model for how enum validation should work

### Established Patterns
- **BLoC event handlers:** async handlers that emit state changes. Save operations should be awaited within these handlers
- **Hive datasources:** Single-box-per-concern pattern. Coin datasource needs its schema changed to compound key
- **Firebase conditional init:** Already has try-catch in main.dart. Need to propagate the success/failure signal to error handlers

### Integration Points
- **GameBloc.close():** Must become async to await save operations
- **coins_local_datasource.dart:** Schema change from two keys to one compound key — needs backward-compatible migration on first read
- **main.dart error handlers:** Need Firebase availability check before Crashlytics calls
- **ad_service.dart showInterstitial():** Needs ad lifecycle callbacks added to InterstitialAd creation

</code_context>

<specifics>
## Specific Ideas

No specific requirements — open to standard approaches for all fixes. The key constraint is that all fixes must be surgical with minimal blast radius.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 04-pre-release-stability-fixes*
*Context gathered: 2026-03-25*
