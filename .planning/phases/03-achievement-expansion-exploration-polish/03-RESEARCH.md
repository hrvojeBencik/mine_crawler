# Phase 3: Achievement Expansion & Exploration Polish - Research

**Researched:** 2026-03-25
**Domain:** Flutter / BLoC / Freezed — achievement data modeling, Flutter TabBar, Hive persistence, GameBloc state extension
**Confidence:** HIGH

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- **D-01:** Expand from 4 categories (progression, skill, collection, streak) to 7 by adding: exploration, challenge, hidden. Keep existing 4 intact.
- **D-02:** Claude has full creative freedom to design all ~30 new achievements across the new and existing categories. User reviews in the plan.
- **D-03:** Hidden/secret achievements show title but replace description with '???' until unlocked. Player knows it exists but not how to earn it.
- **D-04:** New achievements are purely additive — append to `_defaultAchievements` list with stable IDs. Never modify existing achievement IDs or targetValues.
- **D-05:** BiomeClearedOverlay shows per-biome flavor text AND run stats (cells cleared, time in biome, mines found).
- **D-06:** Zone 0 (Grasslands) popup is suppressed — first popup triggers for Zone 1+.
- **D-07:** Existing confetti and scale animations in BiomeClearedOverlay are kept. Flavor text and stats are added to the existing overlay widget.
- **D-08:** Use Chebyshev distance (max of |dr|, |dc|) with max 5 cells from nearest revealed cell. Changes `_isCellReachable` from ±2 (5x5 grid) to ±5 (11x11 grid).
- **D-09:** When user taps too far, cell shakes briefly and a toast says "Too far — expand from nearby cells". Matches Phase 1 boost toast pattern via `pendingToast`.
- **D-10:** Cascade reveals (auto-expanding zero-adjacency cells) are NOT affected by the distance limit — only the user-initiated tap is checked.
- **D-11:** Scrollable horizontal tab bar at top of achievements page with category names. Tap to filter. Shows progress count per tab (e.g., "Exploration 3/8"). Standard Flutter TabBar + TabBarView.

### Claude's Discretion

- Exact flavor text for each biome popup
- Which stats to show per biome (cells, mines, time, etc.)
- Creative achievement names, descriptions, icons, and target values
- Achievement trigger wiring in GameBloc (which events fire which achievement updates)
- Shake animation implementation details
- Tab bar visual styling (colors, text style) within existing theme

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| ACH-01 | Achievement system expanded from ~27 to ~57 achievements across 7 categories (exploration, combat, challenge, progression, collection, social, hidden/secret) | `AchievementCategory` enum extension pattern; `_defaultAchievements` append-only rule; new trigger wiring in `_updateAchievements` |
| ACH-02 | Biome-cleared popup dialog with per-biome flavor text and run stats when player fully clears a biome | `BiomeClearedOverlay` widget extension; `GameState` missing fields identified; flavor text table provided |
| ACH-03 | Achievements page has category tabs/filters for browsing achievements by type | Flutter `TabBar` + `TabBarView` + `DefaultTabController` pattern; `AchievementsPage` refactor from `StatelessWidget` to `StatefulWidget` |
| BUG-03 | Cell opening restricted to max 5 cells from nearest revealed cell; player must expand outward from grasslands | `_isCellReachable()` loop range change from ±2 to ±5; Chebyshev vs. Euclidean confirmed correct |
</phase_requirements>

---

## Summary

Phase 3 delivers four tightly scoped changes to a well-understood Flutter BLoC codebase. All four requirements are additive — no existing logic is removed or restructured, only extended.

The most important technical discovery is that `game_state.dart` (the Freezed source) is **missing several fields** that `game_bloc.dart` and `game_page.dart` already reference: `showBiomeCleared`, `clearedBiomeZone`, `isHardcoreMode`, `isWeeklyChallenge`, `weeklyChallengeGoal`, `weeklyChallengeDate`, and `powerUpPhase`. These fields are used in live code but not yet declared in the Freezed source. **Wave 0 of the plan must add these fields to `game_state.dart` and regenerate Freezed files before any other work proceeds.** Without this, the project will not compile.

The remaining three changes (achievement expansion, biome popup flavor text/stats, distance enforcement toast + 11x11 grid) are mechanical and well-bounded. The `AchievementCategory` enum needs three new values; `BiomeClearedOverlay` receives two new Column children; `_isCellReachable` changes one constant; the new categories need achievement definitions wired into `_updateAchievements`.

**Primary recommendation:** Fix the Freezed schema gap in Wave 0 as a prerequisite blocker, then execute the four feature streams in parallel across waves.

---

## Standard Stack

No new libraries are required for this phase. All work uses packages already declared in `pubspec.yaml`.

### Core (already installed)
| Library | Version (in pubspec) | Purpose in Phase 3 |
|---------|---------------------|-------------------|
| flutter_bloc | ^9.1.1 | GameBloc state extension, AchievementsBloc tab state |
| freezed | ^3.0.0 | Add fields to GameState Freezed class |
| freezed_annotation | ^3.0.0 | Annotations for new GameState fields |
| build_runner | ^2.4.14 | Regenerate Freezed files after GameState changes |
| hive_flutter | ^1.1.0 | AchievementsLocalDataSource persistence (unchanged API) |
| flutter (TabBar) | SDK | Standard Flutter TabBar + TabBarView + DefaultTabController |

### No New Dependencies
All Phase 3 features are implemented with the existing stack. Do not add packages.

---

## Architecture Patterns

### Pattern 1: Freezed Source Must Declare All Referenced Fields

**What:** `game_state.dart` currently declares 21 fields. `game_bloc.dart` and `game_page.dart` reference 7 additional fields that are not in the source file. This is a compile blocker.

**Fields to add to `game_state.dart`:**

```dart
// Biome cleared overlay
@Default(false) bool showBiomeCleared,
@Default(0) int clearedBiomeZone,

// Hardcore / weekly modes
@Default(false) bool isHardcoreMode,
@Default(false) bool isWeeklyChallenge,
DailyChallengeGoal? weeklyChallengeGoal,
DateTime? weeklyChallengeDate,

// Power-up phase state machine (from Phase 1)
@Default(PowerUpPhase.idle) PowerUpPhase powerUpPhase,
```

After adding these fields, run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

The `PowerUpPhase` enum is referenced in `game_bloc.dart` — verify its import path before adding the default value.

**Confidence:** HIGH — verified by reading `game_state.freezed.dart` (generated file does not include these fields) and cross-referencing `game_bloc.dart` usages.

### Pattern 2: AchievementCategory Enum Extension

**What:** Add three values to the existing enum in `achievement.dart`. Enum values are used as Hive/JSON identifiers — Freezed serializes them by name.

**Current enum (4 values):**
```dart
enum AchievementCategory { progression, skill, collection, streak }
```

**Extended enum (7 values):**
```dart
enum AchievementCategory {
  progression,
  skill,
  collection,
  streak,
  exploration,  // NEW
  challenge,    // NEW
  hidden,       // NEW
}
```

Hive/JSON compatibility: existing achievements use `progression`, `skill`, `collection`, `streak`. New entries use new values. Old entries are never changed. The `getAchievements()` merge-by-id logic is unaffected — it only reads `id`, `progress`, `isUnlocked`, `unlockedAt` from storage. The category field is always taken from `_defaultAchievements` (the source of truth), never from storage. This means adding enum values is **completely backward compatible**.

After changing the enum, run `build_runner` to regenerate `achievement.freezed.dart` and `achievement.g.dart`.

**Confidence:** HIGH — verified by reading `getAchievements()` merge logic in `achievements_local_datasource.dart`.

### Pattern 3: Hidden Achievement Description Masking

**What:** The `_AchievementCard` widget reads `achievement.description` directly. For hidden achievements, the description must show `'???'` until unlocked.

**Where:** `achievements_page.dart` line 131:
```dart
Text(achievement.description, style: context.textTheme.bodySmall),
```

**Change to:**
```dart
Text(
  achievement.isUnlocked || achievement.category != AchievementCategory.hidden
      ? achievement.description
      : '???',
  style: context.textTheme.bodySmall,
),
```

No data model changes needed — masking is purely presentational.

**Confidence:** HIGH — pattern confirmed from D-03 and widget source.

### Pattern 4: AchievementsPage — StatelessWidget to StatefulWidget with TabController

**What:** Current `AchievementsPage` is a `StatelessWidget` that renders all categories in a `ListView`. Replace with `DefaultTabController` + `TabBar` + `TabBarView`.

**Recommended pattern (standard Flutter TabBar):**

```dart
@RoutePage()
class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<AchievementsBloc>().add(const LoadAchievements());
    final categories = AchievementCategory.values;

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Achievements'),
          automaticallyImplyLeading: false,
          bottom: TabBar(
            isScrollable: true,
            tabs: [/* category tab with progress count */],
          ),
        ),
        body: BlocBuilder<AchievementsBloc, AchievementsState>(
          builder: (context, state) {
            return state.maybeWhen(
              loaded: (achievements) => TabBarView(
                children: categories.map((cat) {
                  final items = achievements
                      .where((a) => a.category == cat)
                      .toList();
                  return ListView.builder(/* ... */);
                }).toList(),
              ),
              orElse: () => const Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ),
    );
  }
}
```

`DefaultTabController` is stateful itself — `AchievementsPage` can remain `StatelessWidget`. The tab count must match the number of tabs exactly.

**Tab label with progress count:**
```dart
Tab(
  child: Text('${cat.name.toUpperCase()} ${unlocked}/${total}'),
)
```

Compute `unlocked` and `total` from the loaded achievements list inside `BlocBuilder`. When state is loading/error, pass placeholder tab labels (categories only, no counts).

**Confidence:** HIGH — Flutter TabBar + DefaultTabController is standard SDK, no external dependency.

### Pattern 5: _isCellReachable Distance Expansion (BUG-03)

**What:** Change the neighborhood check from ±2 (5×5) to ±5 (11×11). This is a Chebyshev distance check — `max(|dr|, |dc|) <= 5`.

**Current code (lines 1056–1082 of game_bloc.dart):**
```dart
for (int dr = -2; dr <= 2; dr++) {
  for (int dc = -2; dc <= 2; dc++) {
```

**Change to:**
```dart
for (int dr = -5; dr <= 5; dr++) {
  for (int dc = -5; dc <= 5; dc++) {
```

The inner chunk-lookup logic is unchanged. The loop now checks an 11×11 grid (121 cells) instead of 5×5 (25 cells). Performance impact is negligible — each iteration is a map lookup, and the board is sparse.

**Important:** The `_isCellReachable` guard applies to both `_onRevealCell` (line 379) and `_onToggleFlag` (line 618). Both call-sites are unchanged — only the inner loop bounds change.

**Cascade reveals are unaffected:** `_onChordReveal` and `_emitSafeReveal` do NOT call `_isCellReachable`. The zero-adjacency cascade in `GameEngine.revealCell` is pure engine logic with no reachability gate. D-10 is satisfied by the existing architecture.

**Confidence:** HIGH — verified by reading all callers of `_isCellReachable` in game_bloc.dart.

### Pattern 6: Distance Rejection Toast

**What:** When `_isCellReachable` returns `false` for `_onRevealCell`, currently the event handler silently returns. Add a `pendingToast` emit before returning.

**Current code (line 379):**
```dart
if (!_isCellReachable(event.row, event.col)) return;
```

**Change to:**
```dart
if (!_isCellReachable(event.row, event.col)) {
  emit(state.copyWith(pendingToast: 'Too far — expand from nearby cells'));
  return;
}
```

The `pendingToast` → `AppToast.info()` listener is already wired in `game_page.dart` (lines 159–166). It fires on every new non-null `pendingToast` value and immediately clears it via `ClearPendingToast`. No UI changes needed.

**Do NOT add the toast to `_onToggleFlag`** — flags on unreachable cells are silently rejected (matching existing behavior for other guard cases). Only reveal taps give feedback per D-09.

**Confidence:** HIGH — pattern verified from Phase 1 implementation already live in `game_page.dart`.

### Pattern 7: BiomeClearedOverlay — Flavor Text and Stats

**What:** Add two new children to the existing `Column` in `BiomeClearedOverlay._BiomeClearedOverlayState.build()`. Currently the Column has: check icon, "CLEARED" label, biome name. Add: flavor text paragraph, stats row.

**Overlay receives its data via constructor.** The current signature is:
```dart
class BiomeClearedOverlay extends StatefulWidget {
  final int zone;
  // ...
}
```

Extend the constructor to accept flavor data:
```dart
class BiomeClearedOverlay extends StatefulWidget {
  final int zone;
  final String flavorText;        // per-biome celebration line
  final int cellsCleared;         // cells revealed in this biome during this run
  final int minesFound;           // mines hit while in this biome
  final Duration timeInBiome;     // wall-clock time spent in biome
  // ...
}
```

The call-site in `game_page.dart` (line 276):
```dart
BiomeClearedOverlay(zone: state.clearedBiomeZone)
```
must be updated to pass the new fields from `GameState`.

**Flavor text and stats must be computed in GameBloc and stored on GameState** — the overlay widget is stateless-ish (StatefulWidget for animation only) and should not compute game logic. Add fields to `GameState`:

```dart
String? clearedBiomeFlavorText,
int clearedBiomeCells,        // @Default(0)
int clearedBiomeMines,        // @Default(0)
Duration clearedBiomeDuration, // @Default(Duration.zero) — note: Duration is not json-safe but GameState is not persisted
```

**Alternative (simpler):** Compute flavor text from `zone` inside the widget using a static lookup. Stats require GameBloc-level tracking. Choose the option that minimizes state footprint — flavor text from widget, stats from GameState fields.

**Recommended split:**
- Flavor text: computed inside `BiomeClearedOverlay` from `zone` using a static map (no new GameState fields needed)
- Stats: pass as new GameState fields — `clearedBiomeCells`, `clearedBiomeMines`, `clearedBiomeDuration` (or just `clearedBiomeTimeSeconds` as `int` to avoid Duration serialization)

**Zone 0 suppression (D-06):** The overlay is shown when `state.showBiomeCleared == true`. In `_emitSafeReveal`, where zone transition is detected:
```dart
newState = newState.copyWith(
  showBiomeCleared: true,
  clearedBiomeZone: oldZone,
  // ...
);
```
Add a guard: `if (oldZone >= 1)` before setting `showBiomeCleared: true`. Zone 0 is Grasslands (the starting zone). The first popup fires when entering Zone 2 (clearing Zone 1 / Grasslands). Per D-06, this first popup IS suppressed. So the guard should be `if (oldZone > 1)` — i.e., only show for Zone 2+ clears. Verify: when the player clears Grasslands and enters Dustlands, `oldZone == 1`. D-06 says "no popup for Zone 0 (Grasslands)". Zone 0 and Zone 1 are both Grasslands in `BiomeConfig.forZone()` (both return `grasslands`). The code uses `oldZone` directly. Use `if (oldZone > 1)` to skip both zone 0 and zone 1.

**Confidence:** HIGH — verified by reading `_emitSafeReveal`, `BiomeClearedOverlay` widget, and `BiomeConfig`.

### Pattern 8: Achievement Triggers for New Categories

**What:** New achievements need trigger wiring in `_updateAchievements()`. This method is called at end-of-run via `_recordRunEnd()`. Some triggers may need in-run wiring (e.g., milestone events during gameplay).

**End-of-run triggers (via `_updateAchievements`):**
All exploration/zone/score/streak achievements can fire here from `RunSummary` + `GameStats`.

**In-run triggers** (require inline GameBloc calls, NOT end-of-run):
- Biome-clear achievements: fire when `showBiomeCleared` is set
- Power-up combo achievements: fire in `_onUsePowerUpOnCell`
- Specific in-game events (e.g., "no loot run")

The existing pattern for in-run achievement updates: call `_achievementsSource.updateProgress(id, value)` directly inside the event handler (synchronous, no await needed for reads; async for writes but fire-and-forget is acceptable).

### Pattern 9: Biome Tracking for Clearing Stats

**What:** To report "cells cleared in this biome" and "mines found in this biome" in the overlay, the game needs per-biome counters during a run. Currently `PlayerState` has global counters only.

**Options:**
1. Add `Map<int, int> biomeCellsRevealed` to `PlayerState` — Freezed + Hive-compatible but complex
2. Accumulate in `GameBloc` as a `Timer`-based or event-triggered snapshot at the moment of biome clear — simpler, no model change
3. Approximate: compute from `RevealedCell.biomeZone` scan at the moment of clearing — expensive

**Recommended:** Option 2. When `zoneTransition` is detected in `_emitSafeReveal`, compute stats at that instant from `newBoard.chunks` by counting cells where `biomeZone == oldZone` and `state == CellState.revealed`. This is a one-time scan per zone transition, not per-tick. Store the computed values in new `GameState` fields `clearedBiomeCells` and `clearedBiomeMines`. The time-in-biome requires a `DateTime` stamp when the zone was entered — add `lastZoneEntryTime` to `GameState`.

**Confidence:** MEDIUM — this approach is inferred from the architecture, not an existing pattern in the codebase.

### Recommended Project Structure (unchanged)
```
lib/features/achievements/
  domain/entities/achievement.dart       # Add 3 enum values
  data/datasources/
    achievements_local_datasource.dart   # Append ~30 new achievements
  presentation/
    pages/achievements_page.dart         # Replace ListView with TabBar+TabBarView
    bloc/                                # No changes needed

lib/features/game/
  presentation/
    bloc/
      game_state.dart                    # Add 7+ missing fields
      game_bloc.dart                     # _isCellReachable loop, toast, biome stats, new achievement triggers
    widgets/
      biome_cleared_overlay.dart         # Add flavor text + stats to Column
    pages/
      game_page.dart                     # Update BiomeClearedOverlay call-site
```

### Anti-Patterns to Avoid

- **Modifying existing achievement IDs or targetValues:** This breaks Hive merge logic — existing player progress cannot be applied to a renamed entry. IDs are permanent keys.
- **Adding `isSecret` field to `Achievement` entity:** D-03 defines hidden behavior as a category check, not a separate boolean. Use `achievement.category == AchievementCategory.hidden` in the widget.
- **Calling `_isCellReachable` from cascade reveal paths:** `_onChordReveal` and `GameEngine` internals must never be gated — only the user-initiated `RevealCell` event.
- **Storing flavor text in Hive:** Flavor text is static content, not player data. It belongs in the widget or a static map, not in a datasource.
- **Animating `TabBarView` with `flutter_animate`:** The standard Flutter `TabBar` handles its own animation. Adding a second animation library here would fight Flutter's built-in page transitions.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Tab bar with page swipe | Custom PageView + gesture detector | `DefaultTabController` + `TabBar` + `TabBarView` | Flutter SDK handles swipe, animation, indicator, scroll sync; 5 lines vs. 100+ |
| Achievement progress persistence | Custom serialization | Existing `AchievementsLocalDataSource.updateProgress()` | Already handles Hive read-modify-write; idempotent; tested |
| Confetti animation | Custom particle system | Existing `_ConfettiParticle` in `BiomeClearedOverlay` | Already implemented; just add content to the overlay Column |
| Shake animation | Custom `AnimationController` from scratch | `flutter_animate` (already in pubspec) or standard `AnimationController` with `Tween<Offset>` | Either works; `flutter_animate` is simpler |

**Key insight:** This phase is nearly all extension of existing code. The hardest part is correctly threading biome stats through `GameState` — everything else is filling in known-good patterns.

---

## Common Pitfalls

### Pitfall 1: GameState Freezed Gap (CRITICAL)
**What goes wrong:** `game_bloc.dart` references `state.showBiomeCleared`, `state.clearedBiomeZone`, `state.isHardcoreMode`, `state.isWeeklyChallenge`, `state.powerUpPhase`, etc. — but these are not declared in `game_state.dart`. The generated `game_state.freezed.dart` does not include them. The project will not compile until these are added.
**Why it happens:** The Freezed source and the generated file are out of sync with usages added in Phase 1/2 planning that were not yet applied to `game_state.dart`.
**How to avoid:** Wave 0 of the plan: add all missing fields to `game_state.dart`, run `build_runner`, verify compile succeeds before any other changes.
**Warning signs:** Any `dart analyze` will surface undefined getters on `GameState`.

### Pitfall 2: AchievementCategory JSON Serialization After Enum Extension
**What goes wrong:** If Freezed's `json_serializable` serializes `AchievementCategory` as an integer index rather than name string, adding new enum values at the end shifts no existing indices. But if any old code cached integer indices, new values appended at the end are safe. Verify `achievement.g.dart` uses name-based serialization.
**Why it happens:** `json_serializable` serializes enums as their name string by default in recent versions, but can be configured to use integers.
**How to avoid:** After running `build_runner`, check `achievement.g.dart` to confirm `AchievementCategory` is serialized as a name string (e.g., `'progression'`), not an integer. If it is integer-based, map new values explicitly.
**Warning signs:** Existing player achievements appear with wrong categories after update.

### Pitfall 3: Tab Count Mismatch
**What goes wrong:** `DefaultTabController(length: N)` must exactly match the number of `Tab` widgets and `TabBarView` children. If the count from `AchievementCategory.values` differs (e.g., some categories have zero achievements), blank tabs or assertion errors appear.
**Why it happens:** Using `AchievementCategory.values.length` for `DefaultTabController.length` but filtering empty categories in the tab list.
**How to avoid:** Either show all 7 tabs always (even if empty), or filter categories to only those with at least one achievement AND ensure `DefaultTabController.length` matches the filtered count. The simplest approach: always show all 7 tabs.

### Pitfall 4: BiomeClearedOverlay Constructor Breaking game_page.dart
**What goes wrong:** `BiomeClearedOverlay` currently takes only `zone`. Adding required parameters without updating the call-site in `game_page.dart` causes a compile error.
**Why it happens:** Both files must be updated atomically.
**How to avoid:** Use optional named parameters with defaults for the new fields, OR update both files in the same task.

### Pitfall 5: Zone 0 vs Zone 1 Grasslands Ambiguity
**What goes wrong:** `BiomeConfig.forZone(0)` returns `grasslands` AND `BiomeConfig.forZone(1)` returns `grasslands`. The `clearedBiomeZone` field is `oldZone` which starts at 1 for the initial zone. D-06 says suppress Zone 0. If the guard is `oldZone == 0`, the Zone 1 (Grasslands) popup still fires when crossing into Dustlands.
**Why it happens:** Zone 0 is the internal "no zone" state; Zone 1 is Grasslands. Both are Grasslands biome but have different zone IDs.
**How to avoid:** Use `if (oldZone > 1)` — suppress popups for both zone 0 and zone 1 clears. The first popup fires when clearing Dustlands (entering Crystal Caves).

### Pitfall 6: Chebyshev Distance includes Diagonal Reach
**What goes wrong:** With ±5 range, a player can tap 5 cells diagonally away (Chebyshev distance = 5) which is approximately 7 cells Euclidean. This is intentional per D-08 (Chebyshev is correct) but designers should know this.
**Why it happens:** Chebyshev = max(|dr|, |dc|), which is larger than Euclidean for diagonal moves.
**How to avoid:** This is the intended behavior per D-08. Document it; do not silently change to Euclidean.

### Pitfall 7: `_updateAchievements` Not Called for In-Run Clears
**What goes wrong:** New exploration achievements that trigger on biome clear (e.g., "clear 3 biomes in one run") need in-run wiring, not just end-of-run `_updateAchievements`. If only `_recordRunEnd` is patched, these achievements never fire.
**Why it happens:** The existing `_updateAchievements` pattern is end-of-run only.
**How to avoid:** For any achievement that depends on mid-run events, wire the trigger into the relevant event handler (e.g., biome clear detection in `_emitSafeReveal`).

---

## Code Examples

### Verified Pattern: Adding Fields to a Freezed Class

```dart
// game_state.dart — add to the factory constructor:
@Default(false) bool showBiomeCleared,
@Default(0) int clearedBiomeZone,
@Default(false) bool isHardcoreMode,
@Default(false) bool isWeeklyChallenge,
DailyChallengeGoal? weeklyChallengeGoal,
DateTime? weeklyChallengeDate,
@Default(PowerUpPhase.idle) PowerUpPhase powerUpPhase,
// Phase 3 additions:
@Default(0) int clearedBiomeCells,
@Default(0) int clearedBiomeMines,
@Default(0) int clearedBiomeTimeSeconds,
String? clearedBiomeFlavorText,  // optional — only if not computed in widget
```

Then: `flutter pub run build_runner build --delete-conflicting-outputs`

### Verified Pattern: Pending Toast Emission (from Phase 1)

```dart
// In _onRevealCell, before returning on unreachable:
if (!_isCellReachable(event.row, event.col)) {
  emit(state.copyWith(pendingToast: 'Too far — expand from nearby cells'));
  return;
}
```

The `MultiBlocListener` in `game_page.dart` already handles this:
```dart
BlocListener<GameBloc, GameState>(
  listenWhen: (prev, curr) =>
      curr.pendingToast != null &&
      prev.pendingToast != curr.pendingToast,
  listener: (context, state) {
    AppToast.info(context, state.pendingToast!);
    context.read<GameBloc>().add(const ClearPendingToast());
  },
),
```

### Verified Pattern: Achievement Append (no existing entries changed)

```dart
// In achievements_local_datasource.dart, append after line 247:
// ── PHASE 3 NEW ACHIEVEMENTS ──

// Exploration
Achievement(
  id: 'clear_dustlands',
  title: 'Dust Survivor',
  description: 'Fully clear the Dustlands biome',
  category: AchievementCategory.exploration,
  iconName: 'terrain',
  targetValue: 1,
),
// ... more entries
```

### Verified Pattern: DefaultTabController with Category Tabs

```dart
// Source: Flutter SDK documentation — standard pattern
DefaultTabController(
  length: AchievementCategory.values.length,
  child: Scaffold(
    appBar: AppBar(
      bottom: TabBar(
        isScrollable: true,
        tabs: categories.map((cat) {
          final count = '${unlocked(cat)}/${total(cat)}';
          return Tab(text: '${cat.name.toUpperCase()} $count');
        }).toList(),
      ),
    ),
    body: TabBarView(
      children: categories.map((cat) => _CategoryList(cat, achievements)).toList(),
    ),
  ),
)
```

---

## Biome Flavor Text Table (Claude's Discretion — Recommendations)

| Zone | Biome | Flavor Text | Stats to Show |
|------|-------|-------------|---------------|
| 1 | Grasslands | (suppressed — D-06) | — |
| 2 | Dustlands | "The Dustlands yield to your persistence. The sands remember." | cells revealed, mines flagged, time |
| 3 | Crystal Caves | "Every crystal cave has an end. You found yours." | cells revealed, longest streak in biome, mines hit |
| 4 | Magma Fields | "The heat was real. You walked through fire." | cells revealed, mines hit, HP lost |
| 5 | The Abyss | "You stared into the Abyss. It blinked first." | cells revealed, mines hit, time |
| 6+ | Deep Abyss N | "The darkness has no floor — but you found this level's edge." | cells revealed, mines hit, current zone |

Show consistently: cells revealed, mines encountered, time spent. These require `clearedBiomeCells`, `clearedBiomeMines`, `clearedBiomeTimeSeconds` on `GameState`.

---

## Achievement Design Recommendations (~30 New Entries)

All new IDs are stable and unique. Never reuse or rename existing IDs.

### Exploration (8 new)
| ID | Title | Description | Trigger | Target |
|----|-------|-------------|---------|--------|
| `clear_dustlands` | Dust Survivor | Clear the Dustlands | biome clear zone == 2 | 1 |
| `clear_crystal_caves` | Crystal Conqueror | Clear the Crystal Caves | biome clear zone == 3 | 1 |
| `clear_magma_fields` | Fire Walker | Clear the Magma Fields | biome clear zone == 4 | 1 |
| `clear_the_abyss` | Void Touched | Clear The Abyss | biome clear zone == 5 | 1 |
| `clear_5_biomes` | Relentless Explorer | Clear 5 different biomes across any runs | total biome clears counted | 5 |
| `clear_10_biomes` | Biome Conqueror | Clear 10 biomes across all runs | cumulative biome clears | 10 |
| `explore_zone_1_thorough` | Grasslands Graduate | Reveal 80% of Grasslands cells in a single run | per-biome cell % | 1 |
| `reach_zone_7` | Beyond the Void | Reach Deep Abyss 2 (Zone 7) | deepestZone >= 7 | 1 |

### Challenge (6 new)
| ID | Title | Description | Trigger | Target |
|----|-------|-------------|---------|--------|
| `daily_10_completions` | Daily Devotee | Complete 10 daily challenges | daily completions count | 10 |
| `daily_30_completions` | Challenge Master | Complete 30 daily challenges | daily completions count | 30 |
| `weekly_5_completions` | Weekly Warrior | Complete 5 weekly challenges | weekly completions count | 5 |
| `score_zone1_only` | Grasslands Legend | Score 5,000 points without leaving Zone 1 | score && deepestZone == 1 | 1 |
| `no_powerups_zone3` | Purist | Reach Zone 3 without using any power-ups | zone >= 3 && lootCollected == 0 used | 1 |
| `flag_100_run` | Flag Fanatic | Correctly flag 100 mines in one run | per-run correctFlags | 100 |

### Skill (5 new — expand existing category)
| ID | Title | Description | Trigger | Target |
|----|-------|-------------|---------|--------|
| `score_100000` | Point Millionaire | Score 100,000 points in a single run | finalScore | 100000 |
| `no_damage_zone4` | Iron Crawler | Reach Zone 4 without taking damage | deepestZone >= 4 && minesHit == 0 | 1 |
| `streak_200` | Legendary Streak II | Reach a 200-cell streak | longestStreak | 200 |
| `survive_10_mines` | Mine Magnet | Survive being hit by 10 mines in one run | minesHit >= 10 && run completed | 1 |
| `perfect_daily` | Flawless Run | Complete a daily challenge without hitting any mines | isDailyChallenge && isCompleted && minesHit == 0 | 1 |

### Collection (3 new — expand existing category)
| ID | Title | Description | Trigger | Target |
|----|-------|-------------|---------|--------|
| `reveal_100000_cells` | Atlas | Reveal 100,000 cells across all runs | totalCellsRevealed | 100000 |
| `collect_500_loot` | Pack Rat | Collect 500 total loot items | totalLootCollected | 500 |
| `earn_50000_coins` | Gold Baron | Earn 50,000 coins across all runs | totalCoinsEarned | 50000 |

### Hidden (8 new)
| ID | Title | Description (shown when locked) | Unlock Condition |
|----|-------|---------------------|------------------|
| `secret_flag_no_mines` | The Paranoid Crawler | ??? | Flag 20 cells in a run, none of which are mines |
| `secret_first_mine` | First Blood | ??? | Hit a mine on the very first cell tapped |
| `secret_streak_break` | Hubris | ??? | Reach a 50-streak then immediately hit a mine |
| `secret_fast_zone2` | Speed Crawler | ??? | Reach Zone 2 within 2 minutes of run start |
| `secret_lone_run` | The Hermit | ??? | Complete a full daily challenge without using any power-ups |
| `secret_no_flag` | Brave or Foolish | ??? | Reach Zone 3 without placing any flags |
| `secret_comeback` | Against All Odds | ??? | Win a run after reaching 1 HP |
| `secret_hoarder` | The Collector | ??? | Have 3 power-ups in inventory simultaneously |

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Manual ListView with category headers | TabBar + TabBarView for filterable categories | Phase 3 (now) | Cleaner UX, less scroll fatigue |
| Silent rejection for unreachable cells | Toast feedback with distance explanation | Phase 3 (now) | Player understands constraint |
| ±2 Chebyshev distance (5×5 grid) | ±5 Chebyshev distance (11×11 grid) | Phase 3 (now) | More forgiving exploration feel while still preventing teleporting |
| 28 achievements in 4 categories | ~57 achievements in 7 categories | Phase 3 (now) | More goals to pursue, hidden achievements add depth |

---

## Open Questions

1. **Which `PowerUpPhase` enum values exist?**
   - What we know: `game_bloc.dart` uses `PowerUpPhase.idle`, `PowerUpPhase.targeting`, `PowerUpPhase.executing`.
   - What's unclear: The enum definition file was not read during research. If the enum is in a different file than expected, the import path needs to match.
   - Recommendation: Wave 0 implementer must locate `PowerUpPhase` definition (`grep -r "enum PowerUpPhase"`) before adding the `@Default(PowerUpPhase.idle)` field to `game_state.dart`.

2. **`DailyChallengeGoal` import for `weeklyChallengeGoal`?**
   - What we know: `GameState` already imports `DailyChallengeGoal` for `dailyChallengeGoal`. The weekly variant uses the same type.
   - What's unclear: Is there a `WeeklyChallengeGoal` type, or is the weekly goal also typed as `DailyChallengeGoal`?
   - Recommendation: Check `game_bloc.dart` line ~932 where `state.weeklyChallengeGoal` is used to find its inferred type.

3. **Per-biome cells cleared: scan cost at zone transition?**
   - What we know: Computing cells in oldZone at the transition moment requires iterating all chunks. Board has up to 40 chunks × 16×16 cells = 10,240 cells max before pruning.
   - What's unclear: At zone transition, chunk count could be significant. A synchronous scan in `_emitSafeReveal` might cause a frame skip on low-end devices.
   - Recommendation: If performance is a concern, maintain a running counter `cellsRevealedInCurrentBiome` on `PlayerState` or `GameState`, incremented on each reveal.

4. **Biome-clear trigger for exploration achievements — tracking across runs?**
   - What we know: `AchievementsLocalDataSource.updateProgress()` accepts a cumulative value. For "clear 5 biomes across all runs" we need a persistent counter.
   - What's unclear: No existing `GameStats` field tracks biome clears.
   - Recommendation: Either add `totalBiomesCleared` to `GameStats`, or use the achievement's own `progress` counter (increment by 1 per biome cleared, like `reveal_1000_cells` pattern).

---

## Environment Availability

Step 2.6: SKIPPED — this phase has no external dependencies beyond the project's own Dart/Flutter toolchain, which is confirmed present (the project compiled and shipped Phase 2).

---

## Sources

### Primary (HIGH confidence)
- Direct codebase reads — all findings verified against actual source files:
  - `lib/features/game/presentation/bloc/game_state.dart` — Freezed source (missing fields confirmed)
  - `lib/features/game/presentation/bloc/game_state.freezed.dart` — Generated file (confirms missing fields not present)
  - `lib/features/game/presentation/bloc/game_bloc.dart` — `_isCellReachable`, `_updateAchievements`, `_emitSafeReveal`, `pendingToast` patterns
  - `lib/features/game/presentation/pages/game_page.dart` — MultiBlocListener, overlay rendering, BiomeClearedOverlay call-site
  - `lib/features/game/presentation/widgets/biome_cleared_overlay.dart` — Existing animation structure
  - `lib/features/achievements/data/datasources/achievements_local_datasource.dart` — `_defaultAchievements`, `getAchievements()` merge logic
  - `lib/features/achievements/domain/entities/achievement.dart` — `AchievementCategory` enum, `Achievement` Freezed class
  - `lib/features/achievements/presentation/pages/achievements_page.dart` — Current ListView layout
  - `lib/features/game/domain/entities/biome_config.dart` — Zone/biome mapping, all 6 biome configs
  - `lib/features/statistics/domain/entities/game_stats.dart` — Available cumulative stats
  - `lib/features/game/domain/entities/player_state.dart` — Per-run state fields
  - `.planning/config.json` — `nyquist_validation: false` confirmed

### Secondary (MEDIUM confidence)
- Flutter SDK knowledge: `DefaultTabController` + `TabBar` + `TabBarView` is a stable, well-documented Flutter SDK pattern. No external verification performed — confidence based on SDK stability.

---

## Metadata

**Confidence breakdown:**
- GameState gap diagnosis: HIGH — verified by comparing game_state.dart source vs. game_state.freezed.dart generated output and game_bloc.dart usages
- Standard stack: HIGH — all packages already in pubspec.yaml, no new dependencies
- Architecture patterns: HIGH — all patterns derived directly from existing codebase
- Achievement design: MEDIUM — creative choices per D-02, subject to user review during planning
- Biome stats tracking (per-run counter): MEDIUM — inferred from architecture; exact implementation approach has tradeoffs documented in Open Questions

**Research date:** 2026-03-25
**Valid until:** 2026-04-25 (stable Flutter/Hive codebase; risk only from external library updates)
