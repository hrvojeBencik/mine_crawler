---
phase: 01-bug-fixes-visual-correctness
verified: 2026-03-24T23:30:00Z
status: gaps_found
score: 7/8 must-haves verified
gaps:
  - truth: "All 14 skin palettes produce at least 3:1 WCAG contrast ratio between unrevealedColor and revealedColor"
    status: partial
    reason: "The contrast enforcement utility exists and is tested, but the enforced skin is never used at render time. CellSkin.fromId() (used in game_board.dart) calls CellSkin.all.firstWhere() — returning the raw, unenforced color values. CellSkin.allWithContrast is defined but orphaned — zero production call sites."
    artifacts:
      - path: "lib/features/skins/domain/entities/cell_skin.dart"
        issue: "CellSkin.fromId() at line 243-245 fetches from CellSkin.all (unenforced), not allWithContrast"
      - path: "lib/features/game/presentation/widgets/game_board.dart"
        issue: "_activeSkin getter at line 66-69 uses CellSkin.fromId() — receives raw, unenforced colors"
      - path: "lib/features/skins/presentation/pages/skins_page.dart"
        issue: "Lines 44 and 156 also use CellSkin.all directly — skin preview and selection also bypass enforcement"
    missing:
      - "Fix CellSkin.fromId() to call withEnforcedContrast() on its return value, OR update game_board.dart _activeSkin to call CellSkin.withEnforcedContrast(_activeSkin)"
      - "The runtime enforcement path (allWithContrast / withEnforcedContrast) must be wired to the actual render path"
human_verification:
  - test: "Manual visual check of each of the 14 skins in gameplay"
    expected: "Unrevealed and revealed cell states are visually distinguishable across all skins, including low-contrast pairs like Classic and Ember"
    why_human: "Contrast enforcement is currently bypassed in production rendering — human can confirm whether the raw color values are visually acceptable or need the fix"
  - test: "Activate a scanner boost, then immediately try to activate any other boost"
    expected: "A toast message 'Complete the active boost first' appears and no crash or error screen occurs"
    why_human: "Toast display is a runtime/UI behavior that cannot be verified by static analysis"
  - test: "Flag a mine cell, unflag it, then flag the same cell again; check challenge progress"
    expected: "correctFlags count stays at 1 after the second flag placement on the same mine"
    why_human: "Deduplication correctness requires runtime game state observation"
  - test: "Observe magneted cells in the Magma Fields (red zone) biome during gameplay"
    expected: "Shimmer cells pulse with a visible cyan glow, clearly distinguishable from the red background"
    why_human: "Animation visibility is a perceptual/visual check that cannot be verified statically"
---

# Phase 01: Bug Fixes and Visual Correctness Verification Report

**Phase Goal:** Players experience a correct, exploit-free game with no error screens, no visual ambiguity, and no exploitable challenge mechanics
**Verified:** 2026-03-24T23:30:00Z
**Status:** gaps_found
**Re-verification:** No — initial verification

---

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | All 14 skin palettes produce at least 3:1 WCAG contrast ratio between unrevealedColor and revealedColor | ⚠️ PARTIAL | Utility exists and test passes, but enforcement is never applied at render time — CellSkin.fromId() bypasses allWithContrast |
| 2 | Magneted cells in the red zone (Magma Fields) are clearly distinguishable from non-magneted cells via a pulsing cyan glow | ✓ VERIFIED | cell_widget.dart contains .animate(onPlay: controller.repeat) .boxShadow() with Color(0xCC00E5FF), Duration(650ms), easeInOut |
| 3 | A unit test validates all skin palette contrast ratios and fails CI if any skin drops below 3:1 | ✓ VERIFIED | test/contrast_test.dart exists with 16 tests (14 skin loop + 2 edge cases), all passing per SUMMARY |
| 4 | Activating any boost while another boost is targeting shows a toast message and does not crash | ✓ VERIFIED | game_bloc.dart line 717-720: single phase guard emits pendingToast; game_page.dart line 161-165: MultiBlocListener displays AppToast.info |
| 5 | All N-squared (5x5=25) power-up transition pairs are guarded by a single phase-level check | ✓ VERIFIED | Single guard in _onActivatePowerUp covers all power-ups; no per-handler checks found |
| 6 | Instant-apply boosts (medkit, shield, doubleScore) still work correctly when no targeting is active | ✓ VERIFIED | game_bloc.dart: powerUpPhase.idle set on lines 792, 810, 817 for use/cancel/reset paths |
| 7 | Placing and removing a flag on the same mine cell multiple times counts only once toward correctFlags | ✓ VERIFIED | game_engine.dart lines 769-803: posKey dedup with contains check before increment, newFlagged.contains(posKey) guard on both flag and unflag |
| 8 | Old saved games without flaggedMinePositions field load successfully with an empty list | ✓ VERIFIED | game_save_datasource.dart line 134-135: `(playerData['flaggedMinePositions'] as List?)?.cast<String>() ?? []` |

**Score:** 7/8 truths verified (1 partial — contrast enforcement not wired to render path)

---

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `lib/core/utils/contrast_utils.dart` | WCAG contrast ratio calculation and auto-adjustment | ✓ VERIFIED | Exists; exports `contrastRatio()` and `enforceMinContrast()` with bidirectional step logic |
| `test/contrast_test.dart` | Unit tests for all 14 skin contrast ratios | ✓ VERIFIED | Exists; 16 tests covering all 14 skins via loop + 2 edge cases |
| `lib/features/game/presentation/widgets/cell_widget.dart` | Pulsing cyan glow animation on shimmer cells | ✓ VERIFIED | Contains `.animate(onPlay:`, `controller.repeat(reverse: true)`, `Duration(milliseconds: 650)`, `Color(0xFF00E5FF)` |
| `lib/features/game/presentation/bloc/game_state.dart` | PowerUpPhase enum and powerUpPhase field | ✓ VERIFIED | `enum PowerUpPhase { idle, targeting, executing }` at line 14; fields at lines 40-41 |
| `lib/features/game/presentation/bloc/game_bloc.dart` | Phase guard in _onActivatePowerUp and toast message | ✓ VERIFIED | Guard at lines 717-720; `pendingToast: 'Complete the active boost first'` |
| `lib/features/game/domain/entities/player_state.dart` | flaggedMinePositions field for deduplication | ✓ VERIFIED | `@Default([]) List<String> flaggedMinePositions` at line 19 |
| `lib/features/game/domain/engine/game_engine.dart` | Set-based deduplication in toggleFlag | ✓ VERIFIED | posKey pattern, `!newFlagged.contains(posKey)` guard, `flaggedMinePositions: newFlagged` in copyWith |
| `lib/features/game/data/datasources/game_save_datasource.dart` | Serialization and backward-compatible deserialization of flaggedMinePositions | ✓ VERIFIED | saveGame line 90, loadGame lines 134-135 with `?? []` fallback |

---

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `lib/core/utils/contrast_utils.dart` | `lib/features/skins/domain/entities/cell_skin.dart` | `enforceMinContrast` called in `withEnforcedContrast` | ✓ WIRED | cell_skin.dart line 250 calls `enforceMinContrast(skin.revealedColor, skin.unrevealedColor)` |
| `lib/features/skins/domain/entities/cell_skin.dart` | `lib/features/game/presentation/widgets/game_board.dart` | `allWithContrast` / `withEnforcedContrast` used at render time | ✗ NOT_WIRED | `allWithContrast` has zero call sites in production. `game_board.dart` uses `CellSkin.fromId()` which returns raw, unenforced colors from `CellSkin.all` |
| `lib/features/game/presentation/widgets/cell_widget.dart` | `flutter_animate` | `.animate()` extension on shimmer cells | ✓ WIRED | Import at line 2; `.animate(onPlay: ...)` at line 42 |
| `lib/features/game/presentation/bloc/game_bloc.dart` | `lib/features/game/presentation/bloc/game_state.dart` | `PowerUpPhase.targeting` used in guard condition | ✓ WIRED | Lines 717-718: `state.powerUpPhase == PowerUpPhase.targeting` |
| `lib/features/game/presentation/pages/game_page.dart` | `lib/features/game/presentation/bloc/game_state.dart` | `BlocListener` reacts to `pendingToast` field | ✓ WIRED | MultiBlocListener at line 133; listenWhen at line 161; AppToast.info at line 164 |
| `lib/features/game/domain/engine/game_engine.dart` | `lib/features/game/domain/entities/player_state.dart` | `toggleFlag` reads/writes `flaggedMinePositions` via copyWith | ✓ WIRED | Lines 775-803: reads from `player.flaggedMinePositions`, writes via `copyWith(flaggedMinePositions: newFlagged)` |
| `lib/features/game/data/datasources/game_save_datasource.dart` | `lib/features/game/domain/entities/player_state.dart` | `saveGame` serializes and `loadGame` deserializes `flaggedMinePositions` | ✓ WIRED | saveGame line 90, loadGame lines 134-135 |

---

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `cell_widget.dart` | `cell.hasShimmer` | `Cell` entity passed from `GameBloc` state via `game_board.dart` | Yes — live game state | ✓ FLOWING |
| `game_board.dart` | `_activeSkin` (skin colors) | `CellSkin.fromId(getIt<SkinsLocalDataSource>().getActiveSkin())` | Yes — reads from Hive, but uses `CellSkin.all` (unenforced) | ⚠️ STATIC (raw colors, contrast not enforced) |
| `game_page.dart` | `state.pendingToast` | `GameBloc` emits `pendingToast: 'Complete the active boost first'` on guard trigger | Yes — reactive to user action | ✓ FLOWING |
| `game_engine.dart` toggleFlag | `player.flaggedMinePositions` | `List<String>` accumulated across `toggleFlag` calls | Yes — builds from runtime positions | ✓ FLOWING |

---

### Behavioral Spot-Checks

Step 7b: SKIPPED — Flutter mobile app requires a device/simulator to run; no CLI-testable entry points without starting the app. The test suite can be run but requires Flutter toolchain.

---

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|----------|
| VIS-01 | 01-01-PLAN.md | All skin color palettes enforce WCAG AA 3:1 minimum contrast ratio between cell states | ⚠️ PARTIAL | Utility and test exist; enforcement wired between `contrast_utils` and `cell_skin.dart`. Critical gap: `CellSkin.fromId()` (the production fetch path) returns raw unenforced colors — `allWithContrast` is not called in any render path |
| VIS-02 | 01-01-PLAN.md | Magneted cells in red zone have sufficient contrast to be clearly visible | ✓ SATISFIED | cyan glow (0xFF00E5FF) replaces gold in all shimmer paths; pulsing animation wired via flutter_animate |
| BUG-01 | 01-02-PLAN.md | Invalid boost combinations show user-friendly error message instead of error screen; introduce power-up state machine | ✓ SATISFIED | PowerUpPhase enum, single guard, pendingToast field, AppToast.info wiring all present and connected |
| BUG-02 | 01-03-PLAN.md | Daily/weekly challenge progress only counts unique actions; all challenge types audited | ✓ SATISFIED | flaggedMinePositions dedup logic in toggleFlag, backward-compatible save/load, D-05 audit comment covering all 5 challenge types |

**Orphaned requirements check:** No phase-1-mapped requirements in REQUIREMENTS.md beyond VIS-01, VIS-02, BUG-01, BUG-02. All accounted for.

---

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `lib/features/skins/domain/entities/cell_skin.dart` | 243-245 | `fromId()` fetches from `CellSkin.all` (unenforced) instead of `allWithContrast` | 🛑 Blocker | Contrast enforcement never reaches the renderer — VIS-01 goal not achieved at runtime |
| `lib/features/game/presentation/widgets/game_board.dart` | 67-68 | `_activeSkin` uses `CellSkin.fromId()` without enforcement | 🛑 Blocker | The skin passed to `_BoardPainter` uses raw colors — contrast fix is bypassed |
| `lib/features/skins/presentation/pages/skins_page.dart` | 44, 156 | `CellSkin.all` used for skin preview and listing | ⚠️ Warning | Skin picker shows unenforced colors — players see different colors in picker vs gameplay (if enforcement were applied) |
| `lib/features/skins/domain/entities/cell_skin.dart` | 268-269 | `allWithContrast` defined but never called in production | ⚠️ Warning | Dead code — enforcement utility is complete but wiring to render path is missing |

---

### Human Verification Required

#### 1. Visual Skin Contrast in Gameplay

**Test:** Start a game, switch through each of the 14 skins, and compare unrevealed vs revealed cell colors
**Expected:** All skins show visually distinct unrevealed/revealed states (3:1 WCAG minimum)
**Why human:** Contrast enforcement is currently bypassed at render time — must visually confirm whether raw color values happen to be acceptable, or whether enforcement is essential

#### 2. Boost Combination Toast

**Test:** During an active game, obtain a scanner boost, activate it (entering targeting mode), then immediately tap a second boost
**Expected:** A toast reading "Complete the active boost first" appears; no crash, no error screen
**Why human:** Toast display and absence of crash are runtime/UI behaviors

#### 3. Flag Exploit Deduplication

**Test:** In an active game, flag a mine cell, unflag it, flag it again; observe challenge progress counter
**Expected:** correctFlags increments by 1 total (not 2) across flag-unflag-reflag cycle
**Why human:** Challenge progress state requires a live game session to observe

#### 4. Magneted Cell Visibility in Magma Fields

**Test:** Play into the Magma Fields biome with a scanner boost active; observe magneted cells
**Expected:** Magneted cells pulse with a visible cyan glow clearly distinguishable from the red background
**Why human:** Animation visibility and contrast are perceptual — require visual inspection on device

---

### Gaps Summary

**One gap blocks full VIS-01 goal achievement.**

The contrast enforcement infrastructure is complete and correct: `contrast_utils.dart` exists with a bidirectional `enforceMinContrast()`, `CellSkin.withEnforcedContrast()` calls it correctly, and the test suite validates all 14 skins post-enforcement. However, the enforcement is never invoked in the production rendering path.

`game_board.dart` fetches the active skin via `CellSkin.fromId()`, which calls `CellSkin.all.firstWhere()` — returning the raw, compile-time `const` color values. `CellSkin.allWithContrast` exists as a getter but has zero call sites anywhere in the application. The fix is one line: either change `fromId()` to return `withEnforcedContrast(skin)`, or change `_activeSkin` in `game_board.dart` to apply enforcement after the `fromId()` call.

All other truths (VIS-02, BUG-01, BUG-02) are fully verified with complete artifact presence, substantive implementations, and correct wiring.

---

_Verified: 2026-03-24T23:30:00Z_
_Verifier: Claude (gsd-verifier)_
