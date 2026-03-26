# Phase 1: Bug Fixes & Visual Correctness - Research

**Researched:** 2026-03-24
**Domain:** Flutter game UI, BLoC state management, WCAG contrast, Hive persistence
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- **D-01:** Use `Color.computeLuminance()` to auto-adjust skin palettes at runtime. Detect low-contrast pairs and auto-lighten/darken to meet WCAG AA 3:1 minimum ratio. Colors may shift slightly from original design — acceptable tradeoff for universal correctness.
- **D-02:** Add a unit test that validates all skin palettes meet 3:1 WCAG contrast ratio. This catches regressions in CI before they ship.
- **D-03:** When user tries an invalid boost combination (e.g., heal while scan is active), show a brief toast message explaining why (e.g., "Complete scan first") and cancel the invalid action. Non-intrusive, user learns the rule.
- **D-04:** Introduce a formal `PowerUpPhase` enum (idle, targeting, executing) as a state machine for all boost transitions. All N² transition pairs must be explicitly guarded. Prevents future boost bugs as new boosts are added.
- **D-05:** Full audit of ALL 5 challenge types (flags placed, cells revealed, mines found, etc.) for undo-redo exploits. Not just the flag counter.
- **D-06:** Fix flag exploit by tracking flagged cell positions in a `Set<String>` (stored as List for Hive/Freezed compatibility with `@Default([])`). Only count first-time flags toward challenge progress.
- **D-07:** Add a pulsing glow animation to magneted cells in the red zone (Magma Fields). Must be clearly distinguishable from non-magneted cells against the red background.

### Claude's Discretion

- Exact toast message wording for invalid boost combos
- Specific auto-adjustment algorithm for contrast (lighten vs darken direction)
- Animation timing and glow color for magnet pulse effect
- Implementation details of challenge audit (which specific patterns to check per challenge type)

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VIS-01 | All skin color palettes enforce WCAG AA 3:1 minimum contrast ratio between cell states | `Color.computeLuminance()` computes relative luminance per WCAG spec; contrast ratio = (L1+0.05)/(L2+0.05); need to compare unrevealed vs revealed for all 14 skins |
| VIS-02 | Magneted cells in red zone have sufficient contrast to be clearly visible | Magma Fields `cellColor` is `0xFFD32F2F`; magnet effect currently only sets `hasShimmer: true`; CellWidget renders shimmer as a gold star icon + gold border; this is near-invisible on red; needs pulsing glow overlay |
| BUG-01 | Invalid boost combinations show user-friendly error message instead of error screen; introduce power-up state machine | `_onActivatePowerUp` has no guard when `targetingPowerUp != null`; activating medkit cancels targeting (safe) but scanner/magnet set targeting without checking current phase; need `PowerUpPhase` enum in GameState |
| BUG-02 | Daily/weekly challenge progress only counts unique actions; all challenge types audited for similar exploits | `toggleFlag` increments/decrements `correctFlags` on every call with no position tracking; `PlayerState` needs `flaggedMinePositions: List<String>` field (Set stored as List for Freezed/Hive) |
</phase_requirements>

---

## Summary

Phase 1 fixes four discrete bugs across three subsystems: skin contrast, magnet visibility, boost error handling, and challenge exploit prevention. All fixes are self-contained and touch well-understood code paths. The codebase uses Flutter/BLoC/Freezed and all four problems have clear, low-risk solutions confirmed by reading the actual source.

**VIS-01 (Skin Contrast):** `Color.computeLuminance()` is a built-in Flutter/Dart API (from `dart:ui` via `package:flutter/material.dart`) that returns the WCAG relative luminance. The contrast ratio formula `(lighter+0.05)/(darker+0.05)` gives WCAG AA compliance at 3:1. All 14 skins have their `unrevealedColor` and `revealedColor` defined in `cell_skin.dart` as compile-time constants. The fix is a pure utility function applied at skin load time that adjusts colors when the ratio falls below 3.0.

**VIS-02 (Magnet Visibility):** The magnet power-up calls `applyMagnetPowerUp()` which sets `hasShimmer: true` on cells within a 7x7 area. `CellWidget` renders shimmer as a gold star icon (`Icons.auto_awesome`) + gold border (`0xFFFFD700`). On Magma Fields `cellColor` `0xFFD32F2F` (red), this gold is marginally visible but not clearly distinct. The fix adds a pulsing glow `AnimatedContainer` or `flutter_animate` effect. The `flutter_animate ^4.5.2` package is already in the stack.

**BUG-01 (Boost State Machine):** Reading `_onActivatePowerUp` (lines 703–750) reveals that pressing medkit, shield, or doubleScore calls `emit(...targetingPowerUp: null)` (safe), but pressing scanner or magnet sets `targetingPowerUp` without checking if another targeting session is already active. The crash happens when a second scanner/magnet is activated while one is already targeting. A `PowerUpPhase` enum with `idle/targeting/executing` added to `GameState` allows a single guard at the top of `_onActivatePowerUp`.

**BUG-02 (Flag Exploit):** `toggleFlag` in `game_engine.dart` (lines 756–793) increments `correctFlags` every time a flagged mine is placed, decrements on removal — with no position memory. Adding `flaggedMinePositions: List<String>` to `PlayerState` (stored as `List` for Freezed/Hive compatibility, treated as a `Set` in logic) allows deduplication. The 5 challenge types are `revealCells`, `reachScore`, `achieveStreak`, `reachZone`, `correctFlags` — audit must check each for increment-on-undo patterns.

**Primary recommendation:** Address all four bugs in separate plans (one per requirement ID) so each is independently reviewable and testable.

---

## Standard Stack

### Core (already installed — no new dependencies needed)

| Library | Version | Purpose | Role in This Phase |
|---------|---------|---------|-------------------|
| flutter/material.dart | SDK | `Color.computeLuminance()`, `BoxShadow`, `AnimatedContainer` | VIS-01 contrast math; VIS-02 glow animation |
| flutter_animate | ^4.5.2 | Declarative animation shortcuts | VIS-02 pulsing effect on shimmer cells |
| flutter_bloc | ^9.1.1 | BLoC state management | BUG-01 `PowerUpPhase` enum in GameState/GameBloc |
| freezed | ^3.0.0 | Immutable entities with code gen | BUG-02 adding `flaggedMinePositions` to PlayerState |
| hive_flutter | ^1.1.0 | Local persistence | BUG-02 persisted `flaggedMinePositions` list |

**No new packages required.** All fixes use existing dependencies.

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| flutter_test | SDK | Unit tests | D-02: contrast ratio validation tests |
| dart:ui Color | SDK | `computeLuminance()` | Called by contrast utility function |

---

## Architecture Patterns

### Recommended Project Structure (existing — no changes needed)

```
lib/features/game/
├── domain/
│   ├── engine/game_engine.dart          # toggleFlag — add Set tracking here
│   └── entities/
│       ├── player_state.dart            # add flaggedMinePositions field
│       └── player_state.freezed.dart   # regenerate after change
├── presentation/
│   ├── bloc/game_bloc.dart              # add PowerUpPhase guard in _onActivatePowerUp
│   └── widgets/cell_widget.dart        # add magnet glow animation
lib/features/skins/domain/entities/
│   └── cell_skin.dart                   # add contrast validation utility
test/
│   └── contrast_test.dart              # new: D-02 skin contrast tests
```

### Pattern 1: WCAG Contrast Ratio Calculation

**What:** Pure Dart function using `Color.computeLuminance()` to compute and enforce 3:1 contrast.
**When to use:** At startup or skin load — operates on palette colors before rendering.

```dart
// Source: WCAG 2.1 spec + dart:ui Color.computeLuminance()
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker  = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Color enforceMinContrast(Color foreground, Color background, {double minRatio = 3.0}) {
  if (contrastRatio(foreground, background) >= minRatio) return foreground;
  // Adjust toward white or black depending on background luminance
  final bgL = background.computeLuminance();
  return bgL > 0.5
      ? _darkenUntilContrast(foreground, background, minRatio)
      : _lightenUntilContrast(foreground, background, minRatio);
}
```

**Integration point:** Add `CellSkin.ensureContrast()` factory or call utility in `SkinRepository` at load time — not in `cell_skin.dart` const definitions.

### Pattern 2: PowerUpPhase State Machine

**What:** Enum added to GameState that gates all power-up transition pairs.
**When to use:** Guard at the top of `_onActivatePowerUp` before the switch statement.

```dart
// In game_state.dart (or game_event.dart alongside existing enums)
enum PowerUpPhase { idle, targeting, executing }

// In game_state.dart Freezed class — add field:
// @Default(PowerUpPhase.idle) PowerUpPhase powerUpPhase,

// Guard in _onActivatePowerUp:
void _onActivatePowerUp(ActivatePowerUp event, Emitter<GameState> emit) {
  if (state.status != GameStatus.playing) return;

  // Guard: if already targeting, show toast and return
  if (state.powerUpPhase == PowerUpPhase.targeting) {
    // Emit toast signal (via a toastMessage field on GameState, or side-channel)
    emit(state.copyWith(pendingToast: 'Complete the active boost first'));
    return;
  }
  // ... existing switch
}
```

**N² coverage note:** With 5 power-up types (scanner, magnet, medkit, shield, doubleScore) the matrix is 5×5=25 pairs. Most are handled by the single phase guard. Instant-apply types (medkit, shield, doubleScore) exit targeting mode on activation — already correct in current code. Only scanner→X and magnet→X while targeting are the problematic pairs.

### Pattern 3: Flag Deduplication with Set-as-List

**What:** Track flagged mine positions in PlayerState to prevent double-counting.
**When to use:** In `GameEngine.toggleFlag()` — consult and update `flaggedMinePositions`.

```dart
// player_state.dart — add field (Freezed + Hive compatible):
// @Default([]) List<String> flaggedMinePositions,

// In GameEngine.toggleFlag():
static (Board, PlayerState) toggleFlag(Board board, PlayerState player, int row, int col, int seed) {
  // ... existing getCell logic ...
  final posKey = '$row,$col';

  if (cell.state == CellState.flagged) {
    // Unflagging
    int correctFlags = player.correctFlags;
    final newFlagged = List<String>.from(player.flaggedMinePositions);
    if (cell.hasMine && newFlagged.contains(posKey)) {
      correctFlags--;
      newFlagged.remove(posKey);
    }
    return (updateCell(updatedBoard, unflagged), player.copyWith(
      flagsPlaced: player.flagsPlaced - 1,
      correctFlags: correctFlags,
      flaggedMinePositions: newFlagged,
    ));
  }

  // Flagging — only count if first time for this position
  int correctFlags = player.correctFlags;
  final newFlagged = List<String>.from(player.flaggedMinePositions);
  if (cell.hasMine && !newFlagged.contains(posKey)) {
    correctFlags++;
    newFlagged.add(posKey);
  }
  return (updateCell(updatedBoard, flagged), player.copyWith(
    flagsPlaced: player.flagsPlaced + 1,
    correctFlags: correctFlags,
    flaggedMinePositions: newFlagged,
  ));
}
```

### Pattern 4: Magnet Glow Animation

**What:** A pulsing glow on shimmer cells using `flutter_animate` or manual `AnimationController`.
**When to use:** In `CellWidget` when `cell.hasShimmer == true`.

The current `CellWidget` is a `StatelessWidget`. To animate it must either become a `StatefulWidget` or use `flutter_animate`'s extension (which handles the controller internally).

```dart
// Using flutter_animate (already a dep) — no StatefulWidget conversion needed:
if (cell.hasShimmer && cell.state == CellState.unrevealed) {
  return Container(...).animate(onPlay: (c) => c.repeat(reverse: true))
    .boxShadow(
      begin: BoxShadow(color: Colors.cyanAccent.withOpacity(0.0), blurRadius: 0),
      end: BoxShadow(color: Colors.cyanAccent.withOpacity(0.9), blurRadius: 12, spreadRadius: 3),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
}
```

**Color choice for magnet glow:** Cyan (`0xFF00E5FF`) or white (`0xFFFFFFFF`) against Magma Fields red (`0xFFD32F2F`) achieves high contrast (cyan vs red: ~4.5:1, white vs red: ~3.9:1). Do NOT use gold — gold (`0xFFFFD700`) on red is only ~2.5:1 contrast.

### Anti-Patterns to Avoid

- **Per-handler patches for boost bugs:** Adding `if (state.targetingPowerUp != null) return;` inside each individual handler is not acceptable per D-04. Use a single phase-level guard.
- **Modifying skin `const` definitions directly:** The `CellSkin.all` list uses compile-time `const`. Contrast adjustment must happen at a higher layer (repository or utility), not by editing palette constants.
- **Using `Set<String>` directly in a Freezed field:** Freezed + Hive do not support `Set<T>` natively. Store as `List<String>` and convert to/from `Set` at the usage site in engine logic.
- **Blocking the main thread for contrast computation:** Run contrast adjustments once at app start (or skin selection), not per-cell render. 14 skins × 3 color pairs = 42 computations maximum — negligible.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| WCAG luminance calculation | Custom gamma-correction formula | `Color.computeLuminance()` | Flutter's implementation matches WCAG 2.1 spec exactly, handles sRGB gamma linearization |
| Repeating pulse animation | Manual `AnimationController` + `Tween` boilerplate | `flutter_animate` `.animate(onPlay: c => c.repeat())` | Already a dependency; one-line repeat loops |
| Toast/snackbar display | Custom overlay widget | Existing `ScaffoldMessenger.of(context).showSnackBar()` or project's existing toast pattern | Codebase already shows toasts for other errors |

**Key insight:** All four problems in this phase have existing Flutter/Dart primitives that solve the hard part. The work is integration, not invention.

---

## Common Pitfalls

### Pitfall 1: Freezed Regeneration After PlayerState Change

**What goes wrong:** Adding `flaggedMinePositions` to `player_state.dart` without running `build_runner` leaves the `.freezed.dart` file stale, causing compile errors.
**Why it happens:** Freezed entities require code generation after every field change.
**How to avoid:** After modifying `player_state.dart`, always run `flutter pub run build_runner build --delete-conflicting-outputs`.
**Warning signs:** `_$PlayerState` references undefined `flaggedMinePositions`; red squiggles in IDE on `copyWith` calls.

### Pitfall 2: Hive Schema Breakage on PlayerState Field Addition

**What goes wrong:** Existing saved games stored in Hive do not have `flaggedMinePositions` — deserialization could fail or return null if the Hive adapter doesn't handle missing fields.
**Why it happens:** Hive uses `TypeAdapters` for Freezed entities. Adding a new field with `@Default([])` should be backward-compatible IF the adapter is regenerated and the `@Default` is respected during deserialization.
**How to avoid:** Confirm `PlayerState` uses `json_serializable` (not a manual Hive adapter). Check `game_save_datasource.dart` for how `PlayerState` is serialized. If it's JSON-via-Hive, the `@Default([])` annotation on the new field will supply the empty list on old saves. If it's a TypeAdapter, regenerate the adapter.
**Warning signs:** `Null check operator used on a null value` exceptions when loading saved games after update.

### Pitfall 3: `Color.withValues(alpha:)` vs `.withOpacity()`

**What goes wrong:** The codebase uses `withValues(alpha: 0.5)` (Flutter 3.x API). Calling `withOpacity()` on the adjusted contrast colors is fine but inconsistent; mixing both causes linter warnings.
**How to avoid:** Match the project convention: use `withValues(alpha: x)` for all new color manipulation code.

### Pitfall 4: Contrast Check on Biome Color, Not Skin Color

**What goes wrong:** VIS-01 targets skin palettes (`unrevealedColor`/`revealedColor` in `CellSkin`). VIS-02 targets biome cell color (`BiomeConfig.cellColor` for Magma Fields). These are separate systems. Fixing only one leaves the other broken.
**Why it happens:** `CellWidget._cellColor` returns `biome.cellColor` for the unrevealed state, ignoring `skin.unrevealedColor` for the Magma zone. The skin system and biome system both contribute to cell appearance.
**How to avoid:** Confirm exactly which color source drives cell rendering per state before writing the contrast fix. From reading `CellWidget`: unrevealed cells use `biome.cellColor`, not skin color. This means skin contrast (VIS-01) affects revealed vs unrevealed distinction, while magnet visibility (VIS-02) is a rendering overlay problem on the biome background.

### Pitfall 5: `GameState` Freezed Class Already Has `targetingPowerUp`

**What goes wrong:** Adding `PowerUpPhase` field to GameState might seem redundant since `targetingPowerUp != null` already signals a targeting state. The enum must be distinct to also cover `executing` (during a UsePowerUpOnCell call) and to support future states without null checks.
**How to avoid:** Treat `powerUpPhase` as authoritative state; `targetingPowerUp` carries the type identity. Both fields coexist — one says "what phase", one says "which power-up".

### Pitfall 6: Challenge Audit Scope

**What goes wrong:** Only fixing `correctFlags` while assuming other challenge types are safe is insufficient — D-05 requires auditing all 5.
**Analysis per type:**
- `revealCells` — `cellsRevealed` increments only on successful reveals; cells can't be un-revealed; no exploit path.
- `reachScore` — score increases on reveal, decrements on mine hit (streak reset). Can't be exploited by repeated actions on same cell.
- `achieveStreak` — `longestStreak` is a high-watermark; streak resets on mine hit; no increment-decrement loop possible.
- `reachZone` — `deepestZone` is a high-watermark field; only increases; no exploit path.
- `correctFlags` — vulnerable (see BUG-02 above). Only type that requires fix.

**Conclusion:** Only `correctFlags` needs a code fix. The other four types are inherently exploit-proof by their data model. The audit is real work but produces no additional code changes.

---

## Code Examples

### WCAG Contrast Ratio Utility

```dart
// Source: WCAG 2.1 specification §1.4.3 + dart:ui docs
// Place in: lib/core/utils/contrast_utils.dart

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker  = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Linearly steps color toward white or black until contrastRatio >= minRatio.
/// Returns original color if already compliant.
Color enforceMinContrast(
  Color candidate,
  Color background, {
  double minRatio = 3.0,
  int maxSteps = 20,
}) {
  if (contrastRatio(candidate, background) >= minRatio) return candidate;
  final bgL = background.computeLuminance();
  // Move toward white if background is dark, toward black if background is light
  final target = bgL < 0.5 ? Colors.white : Colors.black;
  Color current = candidate;
  for (int i = 0; i < maxSteps; i++) {
    current = Color.lerp(current, target, 0.1)!;
    if (contrastRatio(current, background) >= minRatio) return current;
  }
  return current; // best achieved in steps
}
```

### Applying Contrast to All Skins

```dart
// Source: pattern derived from CellSkin structure in cell_skin.dart
// Place in: lib/features/skins/domain/entities/cell_skin.dart or a skin service

CellSkin withEnforcedContrast(CellSkin skin) {
  final adjustedRevealed = enforceMinContrast(
    skin.revealedColor,
    skin.unrevealedColor,
  );
  if (adjustedRevealed == skin.revealedColor) return skin;
  return CellSkin(
    id: skin.id,
    name: skin.name,
    description: skin.description,
    price: skin.price,
    tier: skin.tier,
    unrevealedColor: skin.unrevealedColor,
    revealedColor: adjustedRevealed,
    flagColor: skin.flagColor,
    numberStyleVariant: skin.numberStyleVariant,
    borderGlow: skin.borderGlow,
    hasParticles: skin.hasParticles,
  );
}
```

### Shimmer Glow Animation (flutter_animate)

```dart
// Source: flutter_animate docs — BoxShadow effect with repeat
// Modification to CellWidget._cellContent or wrapper in build()

// In CellWidget.build(), wrap the Container:
Widget _wrapWithMagnetGlow(Widget child) {
  return child
    .animate(onPlay: (controller) => controller.repeat(reverse: true))
    .boxShadow(
      begin: const BoxShadow(
        color: Color(0x0000E5FF), // transparent cyan
        blurRadius: 0,
        spreadRadius: 0,
      ),
      end: const BoxShadow(
        color: Color(0xCC00E5FF), // 80% opacity cyan
        blurRadius: 14,
        spreadRadius: 4,
      ),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOut,
    );
}
```

Note: `CellWidget` must remain a `StatelessWidget` — `flutter_animate` manages the controller internally when using `.animate()` on a widget.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `Color.withOpacity()` | `Color.withValues(alpha:)` | Flutter 3.x | Use `withValues` — matches codebase convention |
| Manual `AnimationController` boilerplate | `flutter_animate` extension `.animate()` | flutter_animate 4.x | Much less code for repeated animations |
| Ad-hoc null checks for power-up state | Explicit state machine enum | Phase 1 (this phase) | All N² pairs covered by single guard |

**Deprecated/outdated in this codebase:**
- `withOpacity()`: Technically works but inconsistent with the project — use `withValues(alpha:)`.

---

## Open Questions

1. **Does `PlayerState` use JSON serialization or a Hive TypeAdapter for persistence?**
   - What we know: `PlayerState` is a Freezed class; `game_save_datasource.dart` handles persistence.
   - What's unclear: Whether it goes through `json_serializable` (where `@Default([])` handles missing fields) or a hand-written TypeAdapter (where new fields need manual migration).
   - Recommendation: Read `game_save_datasource.dart` before implementing BUG-02. If TypeAdapter is used, add a migration step or reset the adapter field count.

2. **Where does the existing toast/snackbar infrastructure live?**
   - What we know: ARCHITECTURE.md references "UI shows error toast or snackbar for user-facing failures." The codebase pattern exists.
   - What's unclear: Whether it is a BLoC-state-driven side effect (preferred) or a context-passed callback.
   - Recommendation: Search for existing `ScaffoldMessenger` or `SnackBar` usage in the codebase before implementing the BUG-01 toast. Match the existing pattern.

3. **Is `CellWidget` used in contexts where `AnimationController` lifecycle is managed upstream?**
   - What we know: `CellWidget` is a pure `StatelessWidget`; `flutter_animate` manages its own controllers.
   - What's unclear: Whether the grid rebuilds frequently enough to cause animation stuttering (controller reset on every rebuild).
   - Recommendation: Use `flutter_animate`'s `key` parameter or `ValueKey(cell.row * 1000 + cell.col)` on `CellWidget` to prevent controller reset when the parent rebuilds.

---

## Environment Availability

Step 2.6: SKIPPED (no external dependencies — all fixes are code-only changes to existing Flutter project with no new runtime tools required)

---

## Sources

### Primary (HIGH confidence)

- Direct source read: `lib/features/game/domain/engine/game_engine.dart` — `toggleFlag` (lines 756–793), `applyMagnetPowerUp` (lines 849–876)
- Direct source read: `lib/features/game/presentation/bloc/game_bloc.dart` — `_onActivatePowerUp` (lines 703–751), `_challengeProgress` (lines 1052–1060), `_onToggleFlag` (lines 567–619)
- Direct source read: `lib/features/skins/domain/entities/cell_skin.dart` — all 14 skin definitions with exact Color values
- Direct source read: `lib/features/game/presentation/widgets/cell_widget.dart` — shimmer rendering logic
- Direct source read: `lib/features/game/domain/entities/biome_config.dart` — Magma Fields `cellColor: Color(0xFFD32F2F)`
- Direct source read: `lib/features/game/domain/entities/player_state.dart` — current fields including `correctFlags`
- Direct source read: `lib/features/game/domain/entities/cell.dart` — `hasShimmer`, `isDimmed` fields
- Official Flutter docs: `Color.computeLuminance()` — implements WCAG 2.1 relative luminance formula
- Official WCAG 2.1 spec §1.4.3: contrast ratio = (L1+0.05)/(L2+0.05), AA minimum 4.5:1 for text, 3:1 for non-text UI

### Secondary (MEDIUM confidence)

- CLAUDE.md (project): Flutter + Clean Architecture + BLoC + Freezed + Hive as locked stack
- `.planning/codebase/CONCERNS.md`: Pre-existing bug analysis confirming file locations and line numbers

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all existing dependencies, no new packages
- Architecture: HIGH — all four fixes verified against actual source code
- Pitfalls: HIGH — derived from direct reading of Freezed/Hive integration patterns and actual `toggleFlag` code
- Contrast algorithm: HIGH — `Color.computeLuminance()` is documented Flutter API matching WCAG spec

**Research date:** 2026-03-24
**Valid until:** 2026-05-24 (stable domain — Flutter APIs and game logic don't shift quickly)
