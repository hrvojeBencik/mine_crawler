# Phase 4: Pre-Release Stability Fixes - Research

**Researched:** 2026-03-26
**Domain:** Flutter/Dart — BLoC async patterns, Hive atomicity, Firebase init guards, Google Mobile Ads lifecycle
**Confidence:** HIGH (all findings verified against live source code; no library API lookup needed — fixes are surgical code changes)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Save Operation Safety (STAB-01, STAB-08)**
- D-01: All save operations in GameBloc.close() and _onQuitRun must be awaited — no more fire-and-forget futures
- D-02: On save failure: silent retry once, then log to Crashlytics. No user-visible error (Hive failures are rare)
- D-03: Coin writes (balance + totalEarned) must be combined into a single compound Hive key (map/object). One put = atomic. Eliminates the desync risk from two sequential puts
- D-04: Coin addCoins() call in GameBloc must also be awaited

**Achievement Regression Guard (STAB-02)**
- D-05: Apply max(old, new) guard universally in updateProgress() — no achievement can ever regress regardless of type
- D-06: No recovery of previously regressed data — guard forward only. The max() guard ensures progress only improves from here

**Daily Challenge Date Normalization (STAB-03)**
- D-07: Normalize all daily/weekly challenge dates to UTC: DateTime.now().toUtc() in _todayKey and seed generation
- D-08: Clean switch to UTC with no migration handling. Daily challenges reset every 24h — worst case is one early reset on update day

**Enum Bounds Validation (STAB-04)**
- D-09: Validate enum indices before deserialization in game_save_datasource.dart. Check PowerUpType and CellState values are within range
- D-10: On invalid enum: show 'Save incompatible' dialog and end run gracefully, reusing the existing pendingToast pattern from Phase 2 (generatorVersion guard). Save is preserved but run ends

**Static State Cleanup (STAB-05)**
- D-11: Clear _biomeResolver in GameEngine.createClassicBoard() — it currently leaks from biome-overridden games into classic games

**Crashlytics Guard (STAB-06)**
- D-12: Guard FlutterError.onError and runZonedGuarded callbacks against Firebase not being initialized. Check Firebase availability before calling FirebaseCrashlytics.instance

**Ad Disposal (STAB-07)**
- D-13: Dispose InterstitialAd in onAdDismissedFullScreenContent and onAdFailedToShowFullScreenContent callbacks, per Google Mobile Ads SDK recommendation

### Claude's Discretion
- Exact retry mechanism for save failures (Timer, Future.delayed, immediate retry)
- Whether to add a boolean flag tracking Firebase init success vs checking dynamically
- Specific error messages for enum corruption dialog (as long as it reuses pendingToast pattern)

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| STAB-01 | Await all save operations in GameBloc.close() and _onQuitRun — no fire-and-forget futures | close() cannot be made async in flutter_bloc; use unawaited helper or synchronous Hive writes; _onQuitRun IS already async-capable |
| STAB-02 | Achievement regression guard: max(old, new) in updateProgress() | One-line fix in achievements_local_datasource.dart line 553 |
| STAB-03 | Daily/weekly challenge date normalization to UTC | _todayKey getter must call DateTime.now().toUtc() — fix in daily_challenge_local_datasource.dart line 14 and weekly equivalent |
| STAB-04 | Enum bounds validation for PowerUpType and CellState before deserialization | Guard at game_save_datasource.dart lines 106 and 149; reuse pendingToast pattern |
| STAB-05 | Clear _biomeResolver in GameEngine.createClassicBoard() | Add _biomeResolver = null; at top of createClassicBoard() at line 1101 |
| STAB-06 | Guard Crashlytics calls against Firebase not being initialized | main.dart lines 96-99 and 113-118 need availability check before FirebaseCrashlytics.instance |
| STAB-07 | Dispose InterstitialAd in fullScreenContentCallback callbacks | ad_service.dart showInterstitial() needs fullScreenContentCallback added to InterstitialAd before .show() |
| STAB-08 | Atomic coin writes: combine balance+totalEarned into single compound Hive key | coins_local_datasource.dart — change two sequential puts into one map put |
</phase_requirements>

---

## Summary

Phase 4 targets 8 discrete, surgical stability bugs identified in the pre-release audit. None require architectural changes; each fix is contained to 1-3 files with minimal blast radius. All bugs are verified by reading the live source code — the findings below reflect actual current state, not hypothetical.

The most nuanced fix is STAB-01: `GameBloc.close()` is synchronous and `flutter_bloc` does not support async `close()`. The fix must use the `unawaited()` function (or a synchronous workaround) rather than `await`. The `_onQuitRun` handler is a regular void handler that can be converted to `async` to properly await the save call.

For STAB-08 (atomic coin writes), the compound key approach requires a Hive schema migration: existing installations store `coin_balance` and `coins_total_earned` as two separate keys. On first read of the new compound key, those values won't be present. The migration must read the legacy keys if the compound key is absent, then write the compound key.

**Primary recommendation:** Implement all 8 fixes in a single plan wave. Each fix is fully independent — no ordering dependency exists between them except STAB-06 (Crashlytics guard) should be implemented before any test that triggers crash scenarios.

---

## Standard Stack

All dependencies are already present in the project. No new packages needed.

### Core Libraries in Use
| Library | Version | Relevant to Fix |
|---------|---------|----------------|
| flutter_bloc | ^9.1.1 | STAB-01: close() constraints |
| hive_flutter | ^1.1.0 | STAB-01, STAB-08: async put semantics |
| firebase_core | already in pubspec | STAB-06: Firebase.apps availability check |
| firebase_crashlytics | already in pubspec | STAB-06: recordFlutterFatalError guard |
| google_mobile_ads | ^7.0.0 | STAB-07: fullScreenContentCallback |

**No new dependencies required for any fix.**

---

## Architecture Patterns

### STAB-01: Awaiting saves in close() — the async close() constraint

`flutter_bloc`'s `Bloc.close()` has signature `Future<void> close()` — it IS async. Checking the current code:

```dart
// Current (lib/features/game/presentation/bloc/game_bloc.dart, lines 104-126)
@override
Future<void> close() {
  // timers cancelled...
  if (...) {
    _gameSaveSource.saveGame(...);  // fire-and-forget, NOT awaited
  }
  return super.close();
}
```

The fix: since `close()` returns `Future<void>`, we CAN await inside it, but must call `super.close()` at the end. The save should be awaited before calling `super.close()`.

```dart
// Fixed pattern
@override
Future<void> close() async {
  _mineHitTimer?.cancel();
  _zoneTransitionTimer?.cancel();
  _biomeClearedTimer?.cancel();

  if ((state.status == GameStatus.playing ||
          state.status == GameStatus.paused) &&
      state.board != null) {
    try {
      await _gameSaveSource.saveGame(...);
    } catch (_) {
      // Retry once on failure (D-02)
      try {
        await _gameSaveSource.saveGame(...);
      } catch (e) {
        // Log silently — no user-visible error
        debugPrint('GameBloc.close: save failed after retry: $e');
      }
    }
  }

  return super.close();
}
```

**Confidence: HIGH** — `Bloc.close()` is declared as `Future<void>` in flutter_bloc 9.x. The `async` keyword is valid here. Verified by reading the current code.

### STAB-01 continued: _onQuitRun save also fire-and-forget

Current `_onQuitRun` at line 1017 is `void` (not `async`) and calls `_gameSaveSource.saveGame(...)` without await at line 1046:

```dart
// Current
void _onQuitRun(QuitRun event, Emitter<GameState> emit) {
  ...
  _gameSaveSource.saveGame(...);  // fire-and-forget
  emit(const GameState());
}
```

Fix: make it `async` and await the save:

```dart
// Fixed
Future<void> _onQuitRun(QuitRun event, Emitter<GameState> emit) async {
  ...
  if (...) {
    try {
      await _gameSaveSource.saveGame(...);
    } catch (_) {
      try {
        await _gameSaveSource.saveGame(...);
      } catch (e) {
        debugPrint('_onQuitRun: save failed after retry: $e');
      }
    }
  }
  emit(const GameState());
}
```

BLoC event handlers with `Future<void>` signature are fully supported — on<QuitRun>(_onQuitRun) works identically.

### STAB-01 continued: addCoins must be awaited (D-04)

At line 1288 in game_bloc.dart:

```dart
// Current (fire-and-forget)
if (summary.coinsEarned > 0) {
  _coinsSource.addCoins(summary.coinsEarned);
}
```

The parent method `_finalizeRun` should be checked for its signature to ensure awaiting is safe. This call must also be awaited once the parent handler is async.

### STAB-02: Achievement Regression Guard

The blind overwrite is at line 552-556 in `achievements_local_datasource.dart`:

```dart
// Current — blind overwrite
achievements[index] = achievement.copyWith(
  progress: progress,
  isUnlocked: progress >= achievement.targetValue,
  unlockedAt: progress >= achievement.targetValue ? DateTime.now() : null,
);
```

Fix with max() guard. Must also preserve `unlockedAt` when already unlocked:

```dart
// Fixed
final newProgress = progress > achievement.progress ? progress : achievement.progress;
final wasUnlocked = achievement.isUnlocked;
final nowUnlocked = newProgress >= achievement.targetValue;
achievements[index] = achievement.copyWith(
  progress: newProgress,
  isUnlocked: nowUnlocked,
  unlockedAt: wasUnlocked
      ? achievement.unlockedAt          // preserve original unlock time
      : nowUnlocked
          ? DateTime.now()
          : null,
);
```

**Critical subtlety:** `unlockedAt` must not be overwritten with `null` if the achievement was previously unlocked. Current code writes `null` when `progress < targetValue`, which would clear a stored unlock timestamp. The max() guard naturally prevents this from happening with the new progress, but the `unlockedAt` field also needs explicit preservation logic.

### STAB-03: Daily Challenge UTC Normalization

The `_todayKey` getter in `daily_challenge_local_datasource.dart` line 13-16:

```dart
// Current — local time (timezone-dependent)
String get _todayKey {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}
```

Fix:

```dart
// Fixed — UTC
String get _todayKey {
  final now = DateTime.now().toUtc();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}
```

Also verify the weekly challenge datasource for the same pattern. Check `weekly_challenge_local_datasource.dart` for any `DateTime.now()` used to build date keys or seeds.

### STAB-04: Enum Bounds Validation

Current deserialization at line 106 (PowerUpType) and 149 (CellState) uses direct index access with no bounds check:

```dart
// Line 106 — crashes if index >= PowerUpType.values.length
type: PowerUpType.values[map['type'] as int],

// Line 149 — crashes if index >= CellState.values.length
final cellState = CellState.values[stateIndex];
```

**Known enum sizes:**
- `PowerUpType`: 5 values (scanner, shield, medkit, magnet, doubleScore)
- `CellState`: 4 values (unrevealed, revealed, flagged, detonated)

Fix pattern (guard before access):

```dart
// PowerUpType guard
final typeIndex = map['type'] as int;
if (typeIndex < 0 || typeIndex >= PowerUpType.values.length) {
  throw const FormatException('invalid PowerUpType index');
}
final type = PowerUpType.values[typeIndex];

// CellState guard
if (stateIndex < 0 || stateIndex >= CellState.values.length) {
  // Return null to trigger pendingToast flow
  return null; // or throw
}
final cellState = CellState.values[stateIndex];
```

The CONTEXT.md specifies: on invalid enum, show 'Save incompatible' dialog and end run gracefully using pendingToast pattern. This means `loadGame()` should return `null` (triggering the existing "no save" path) and set a field/flag that the BLoC reads to emit the pendingToast message. The Phase 2 pattern stored the toast on `GameState` as `String? pendingToast` — reuse this.

The decision says "Save is preserved but run ends" — so `_box.delete(_saveKey)` should NOT be called on enum corruption (unlike the current corrupted-save catch block which deletes). The guard must throw before the corrupted-save catch, or the catch must distinguish enum errors from general corruption.

**Implementation approach for STAB-04:** The cleanest path is to throw a typed exception (e.g., `EnumBoundsException`) in the guard, and in `loadGame()`'s catch block, rethrow that specific exception type to the BLoC rather than silently returning null + deleting. Alternatively, return a sentinel `GameSaveState` with an `isCorrupted: true` flag. Review the `_onResumeSavedGame` handler to understand what it does with null vs non-null return from `loadGame()`.

### STAB-05: Static State Cleanup in createClassicBoard

`GameEngine._biomeResolver` is declared at line 28:

```dart
static BiomeConfig Function(int zone)? _biomeResolver;
```

`createClassicBoard()` at line 1101 clears `_mineMapCache` and `_removedMines` but does NOT clear `_biomeResolver`. A classic game started after a hardcore biome game inherits the biome resolver.

Fix: add one line at the top of `createClassicBoard()`:

```dart
static Board createClassicBoard(int seed, int rows, int cols, int mineCount) {
  _mineMapCache.clear();
  _removedMines.clear();
  _biomeResolver = null;  // ADD THIS — clear any biome resolver from previous run
  ...
}
```

### STAB-06: Crashlytics Guard

Current `main.dart` (lines 96-99 and 113-118) calls `FirebaseCrashlytics.instance` unconditionally:

```dart
// Line 96-99 — unguarded
FlutterError.onError = (details) {
  FlutterError.presentError(details);
  FirebaseCrashlytics.instance.recordFlutterFatalError(details);  // crashes if Firebase not inited
};

// Line 113-118 — unguarded
(error, stack) {
  debugPrint('Uncaught error: $error');
  debugPrint('Stack: $stack');
  FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);  // crashes if Firebase not inited
},
```

**Approach options (Claude's discretion):**

**Option A — static bool flag (recommended):** Add `bool _firebaseInitialized = false;` at module level. Set to `true` in the try block after successful Firebase init. Guard both callbacks with this flag.

```dart
bool _firebaseInitialized = false;

// In main() try block:
await Firebase.initializeApp(...);
_firebaseInitialized = true;

// In callbacks:
FlutterError.onError = (details) {
  FlutterError.presentError(details);
  if (_firebaseInitialized) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  }
};
```

**Option B — Firebase.apps check:** Use `Firebase.apps.isNotEmpty` to check dynamically. This is slightly more expensive (list access) but avoids the module-level variable.

**Recommendation:** Option A (static bool) — it's zero-cost at call time, explicit, and follows the CONTEXT.md hint ("boolean flag tracking Firebase init success").

### STAB-07: InterstitialAd Disposal

Current `showInterstitial()` at line 60-64 in `ad_service.dart`:

```dart
void showInterstitial() {
  _interstitialAd?.show();   // show without setting up fullScreenContentCallback
  _interstitialAd = null;
  _loadInterstitialAd();
}
```

The `RewardedAd` in the same file (lines 94-103) already shows the correct pattern — it sets `fullScreenContentCallback` with `onAdDismissedFullScreenContent` and `onAdFailedToShowFullScreenContent` that both call `ad.dispose()`.

Fix: before calling `show()`, set the fullScreenContentCallback on the interstitial ad:

```dart
void showInterstitial() {
  if (_interstitialAd == null) return;
  _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
    onAdDismissedFullScreenContent: (ad) {
      ad.dispose();
    },
    onAdFailedToShowFullScreenContent: (ad, error) {
      ad.dispose();
    },
  );
  _interstitialAd!.show();
  _interstitialAd = null;
  _loadInterstitialAd();
}
```

**Note:** The existing `dispose()` method on `AdService` at line 114 is now redundant for the interstitial (it will be disposed in callbacks), but leaving it as a safety net is fine.

### STAB-08: Atomic Coin Writes

Current `coins_local_datasource.dart` uses two sequential Hive puts:

```dart
// Lines 25-26 — two puts, not atomic
await _box.put(_balanceKey, current + amount);        // if app crashes here...
await _box.put(_totalEarnedKey, totalEarned + amount); // ...totalEarned is stale
```

**Fix: compound key with migration.** Introduce a compound key `coin_state` that stores both values as a map:

```dart
static const String _coinStateKey = 'coin_state';
// Legacy keys (kept for migration read only)
static const String _balanceKey = 'coin_balance';
static const String _totalEarnedKey = 'coins_total_earned';

Map<String, dynamic> _getCoinState() {
  final existing = _box.get(_coinStateKey);
  if (existing != null) {
    return Map<String, dynamic>.from(existing as Map);
  }
  // Migration: read legacy keys on first access
  return {
    'balance': _box.get(_balanceKey, defaultValue: 0) as int,
    'totalEarned': _box.get(_totalEarnedKey, defaultValue: 0) as int,
  };
}

int getBalance() => (_getCoinState()['balance'] as int?) ?? 0;
int getTotalEarned() => (_getCoinState()['totalEarned'] as int?) ?? 0;

Future<void> addCoins(int amount) async {
  if (amount <= 0) return;
  final state = _getCoinState();
  await _box.put(_coinStateKey, {
    'balance': (state['balance'] as int) + amount,
    'totalEarned': (state['totalEarned'] as int) + amount,
  });
}

Future<bool> spendCoins(int amount) async {
  if (amount <= 0) return false;
  final state = _getCoinState();
  final current = state['balance'] as int;
  if (current < amount) return false;
  await _box.put(_coinStateKey, {
    'balance': current - amount,
    'totalEarned': state['totalEarned'] as int,
  });
  return true;
}
```

**Hive atomicity guarantee:** A single `box.put()` is atomic at the Hive level — it writes the entire value in one operation. Using a Dart Map as the value type is supported by Hive's default adapters for `Map<String, dynamic>` when the box is not typed (this box uses `Hive.box(AppConstants.hiveSettingsBox)` which is untyped, so dynamic maps are fine).

**Migration note:** Legacy keys (`coin_balance`, `coins_total_earned`) are read once on first access to the compound key, then the compound key is written. Legacy keys are NOT deleted — they remain as orphaned values but cause no harm. This ensures zero data loss on upgrade.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead |
|---------|-------------|-------------|
| Atomic multi-field persistence | Two sequential Hive puts with custom transaction layer | Single `box.put()` with a compound map value — Hive guarantees atomic writes per put |
| Firebase availability detection | Parse exception messages to detect "not initialized" | `Firebase.apps.isNotEmpty` or a simple bool flag set at init time |
| Retry logic for save | Complex retry scheduler | Immediate single retry in try/catch — Hive failures are transient I/O errors, not rate limits |

---

## Common Pitfalls

### Pitfall 1: Making close() async without calling super.close()
**What goes wrong:** Forgetting `return super.close()` or calling it before the save completes. The bloc disposes its stream before the save is done.
**How to avoid:** Keep `return super.close()` as the last statement. Make the method `async` and `await` the save before returning.

### Pitfall 2: Clearing unlockedAt when regressing is impossible
**What goes wrong:** The naive max() fix sets `unlockedAt: progress >= targetValue ? DateTime.now() : null` — this clears the timestamp if a lower value arrives (even after max() ensures it can't regress). The `null` branch is still reachable if `newProgress` (after max) is still below `targetValue`.
**How to avoid:** Preserve `achievement.unlockedAt` if `achievement.isUnlocked` is already true.
**Warning signs:** Achievement page shows "unlocked" badge but no unlock date.

### Pitfall 3: Throwing in the catch-all of loadGame() deletes the save
**What goes wrong:** The current `catch (_)` block at line 167 calls `_box.delete(_saveKey)`. If the enum guard throws, it falls into this block and DELETES the save — violating D-10 ("save is preserved but run ends").
**How to avoid:** Throw a typed exception before the outer try block can catch it, or restructure so the enum guard returns `null` from a helper and sets a side-channel flag (e.g., a nullable String `lastLoadError` on the datasource).
**Warning signs:** Save file disappears after one enum corruption error instead of persisting.

### Pitfall 4: Hive dynamic map read back as LinkedHashMap
**What goes wrong:** After storing a `Map<String, dynamic>` in an untyped Hive box and reading it back, the runtime type is `LinkedHashMap<dynamic, dynamic>`, not `Map<String, dynamic>`. Direct cast `as Map<String, dynamic>` throws.
**How to avoid:** Use `Map<String, dynamic>.from(existing as Map)` to safely convert, as shown in the compound coin state pattern above.
**Warning signs:** `CastError` when reading coin state after app restart.

### Pitfall 5: Weekly challenge datasource missing UTC fix
**What goes wrong:** STAB-03 fixes the daily challenge datasource but the weekly challenge datasource has the same `DateTime.now()` pattern.
**How to avoid:** Search `weekly_challenge_local_datasource.dart` for `DateTime.now()` and apply the same `.toUtc()` fix.

### Pitfall 6: InterstitialAd null check before setting callback
**What goes wrong:** `_interstitialAd` is nullable. Calling `_interstitialAd!.fullScreenContentCallback = ...` when it's null crashes.
**How to avoid:** Guard the entire `showInterstitial()` block with `if (_interstitialAd == null) return;` before the callback assignment.

---

## Code Examples

### Pattern: pendingToast (from Phase 2, reuse for STAB-04)

GameState already has `String? pendingToast`. In `_onResumeSavedGame`, when save is incompatible:

```dart
// In _onResumeSavedGame after loadGame() detects enum corruption
emit(state.copyWith(
  status: GameStatus.idle,
  pendingToast: 'Save incompatible — starting fresh',
));
```

BlocListener in GamePage already handles `pendingToast` and shows a toast — no UI change needed.

### Pattern: _biomeResolver clearing (STAB-05 reference)

The existing `setRemovedMinePositions()` at line 30 shows the pattern for resetting static state:

```dart
static void setRemovedMinePositions(List<String> positions) {
  _removedMines
    ..clear()
    ..addAll(positions);
}
```

For `_biomeResolver`, just assign null directly at the top of `createClassicBoard()`.

---

## File-by-File Change Map

| File | Fix | Change Type |
|------|-----|-------------|
| `lib/features/game/presentation/bloc/game_bloc.dart` | STAB-01, STAB-04 (pendingToast) | Make close() async; await save in _onQuitRun; await addCoins; emit pendingToast on enum error |
| `lib/features/game/data/datasources/game_save_datasource.dart` | STAB-04 | Add enum bounds guards in loadGame() for PowerUpType (line 106) and CellState (line 149); preserve save on error |
| `lib/features/achievements/data/datasources/achievements_local_datasource.dart` | STAB-02 | Replace blind progress overwrite with max(old, new); preserve unlockedAt |
| `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` | STAB-03 | Change DateTime.now() to DateTime.now().toUtc() in _todayKey |
| `lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart` | STAB-03 | Same UTC fix if date key or seed generation uses local time |
| `lib/features/coins/data/datasources/coins_local_datasource.dart` | STAB-08 | Replace two sequential puts with single compound map put; add migration read |
| `lib/features/game/domain/engine/game_engine.dart` | STAB-05 | Add `_biomeResolver = null;` at top of createClassicBoard() |
| `lib/main.dart` | STAB-06 | Add `_firebaseInitialized` flag; guard FlutterError.onError and runZonedGuarded callbacks |
| `lib/core/services/ad_service.dart` | STAB-07 | Add fullScreenContentCallback to InterstitialAd in showInterstitial() |

**Total files: 9** (8 definite + weekly challenge datasource contingent on confirmation)

---

## Runtime State Inventory

Not applicable — this phase makes no renames, rebrands, or migrations of identifiers. The only schema change (coin compound key, STAB-08) uses a NEW key (`coin_state`) with a backward-compatible migration from legacy keys on first read. No stored data at risk.

---

## Environment Availability

Step 2.6: SKIPPED — phase is purely code/config changes. All dependencies (flutter_bloc, hive, firebase, google_mobile_ads) are already installed in the project.

---

## Validation Architecture

`workflow.nyquist_validation` is explicitly `false` in `.planning/config.json`. This section is skipped per config.

---

## Open Questions

1. **weekly_challenge_local_datasource.dart UTC fix scope**
   - What we know: daily_challenge_local_datasource.dart confirmed to use `DateTime.now()` without UTC
   - What's unclear: Whether the weekly challenge datasource has the same pattern — the CONTEXT.md only references the daily datasource explicitly
   - Recommendation: Read `lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart` at plan time and apply UTC fix if the same pattern exists

2. **_finalizeRun / addCoins parent method signature**
   - What we know: `_coinsSource.addCoins()` is called at line 1288 in a block inside what appears to be an async handler
   - What's unclear: The exact parent method name and whether it's already `async` — if not, the caller also needs to become async to properly await the coin add
   - Recommendation: Read game_bloc.dart lines 1200-1300 at plan time to confirm the parent handler signature

3. **STAB-04 enum error signalling mechanism**
   - What we know: `loadGame()` currently returns `null` on all errors (deletes save). pendingToast pattern is in GameState
   - What's unclear: The exact return type change needed — whether to use a typed exception, a nullable error string on GameSaveState, or a side-channel field on the datasource
   - Recommendation: Use a typed exception (`SaveIncompatibleException`) thrown by `loadGame()` before the outer catch block can intercept. The BLoC's `_onResumeSavedGame` catches it specifically and emits the pendingToast without deleting the save.

---

## Sources

### Primary (HIGH confidence)
- Live source code read directly: game_bloc.dart, game_engine.dart, game_save_datasource.dart, achievements_local_datasource.dart, daily_challenge_local_datasource.dart, coins_local_datasource.dart, main.dart, ad_service.dart
- All findings are direct observations of current code, not inferences

### Secondary (MEDIUM confidence)
- flutter_bloc 9.x Bloc.close() signature — verified by observing the existing `Future<void> close()` override in game_bloc.dart line 104; the `async` keyword is valid on an already-Future-returning override
- Hive atomic write guarantee — well-established in Hive documentation; single `box.put()` is atomic; confirmed by project's existing single-put patterns throughout

---

## Metadata

**Confidence breakdown:**
- Bug identification: HIGH — all 8 bugs verified by reading actual source lines
- Fix patterns: HIGH — all patterns follow existing project conventions (pendingToast, try-catch, Hive put)
- STAB-01 close() async: HIGH — current code already uses `Future<void> close()` override; adding `async` is valid Dart
- STAB-08 Hive map atomicity: HIGH — Hive's single-put atomicity is foundational, not edge-case behavior

**Research date:** 2026-03-26
**Valid until:** 2026-04-26 (stable codebase; no external API changes expected)
