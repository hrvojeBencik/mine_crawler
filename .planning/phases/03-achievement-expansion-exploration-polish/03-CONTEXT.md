# Phase 3: Achievement Expansion & Exploration Polish - Context

**Gathered:** 2026-03-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Expand the achievement system from 28 to ~57 achievements across 7 categories, add biome-cleared celebration popups with per-biome flavor text and stats, enforce a 5-cell Chebyshev distance limit for cell opening, and add scrollable category tabs to the achievements page.

</domain>

<decisions>
## Implementation Decisions

### Achievement Design
- **D-01:** Expand from 4 categories (progression, skill, collection, streak) to 7 by adding: exploration, challenge, hidden. Keep existing 4 intact.
- **D-02:** Claude has full creative freedom to design all ~30 new achievements across the new and existing categories. User reviews in the plan.
- **D-03:** Hidden/secret achievements show title but replace description with '???' until unlocked. Player knows it exists but not how to earn it.
- **D-04:** New achievements are purely additive — append to `_defaultAchievements` list with stable IDs. Never modify existing achievement IDs or targetValues.

### Biome-Cleared Popup
- **D-05:** BiomeClearedOverlay shows per-biome flavor text (e.g., "The Dustlands yield to your persistence") AND run stats (cells cleared, time in biome, mines found).
- **D-06:** Zone 0 (Grasslands) popup is suppressed — first popup triggers for Zone 1+.
- **D-07:** Existing confetti and scale animations in BiomeClearedOverlay are kept. Flavor text and stats are added to the existing overlay widget.

### Distance Enforcement
- **D-08:** Use Chebyshev distance (max of |dr|, |dc|) with max 5 cells from nearest revealed cell. Changes `_isCellReachable` from ±2 (5x5 grid) to ±5 (11x11 grid).
- **D-09:** When user taps too far, cell shakes briefly and a toast says "Too far — expand from nearby cells". Matches Phase 1 boost toast pattern via `pendingToast`.
- **D-10:** Cascade reveals (auto-expanding zero-adjacency cells) are NOT affected by the distance limit — only the user-initiated tap is checked.

### Category Tabs UI
- **D-11:** Scrollable horizontal tab bar at top of achievements page with category names. Tap to filter. Shows progress count per tab (e.g., "Exploration 3/8"). Standard Flutter TabBar + TabBarView.

### Claude's Discretion
- Exact flavor text for each biome popup
- Which stats to show per biome (cells, mines, time, etc.)
- Creative achievement names, descriptions, icons, and target values
- Achievement trigger wiring in GameBloc (which events fire which achievement updates)
- Shake animation implementation details
- Tab bar visual styling (colors, text style) within existing theme

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Achievements System
- `lib/features/achievements/data/datasources/achievements_local_datasource.dart` — `_defaultAchievements` list (28 current), `getAchievements()` merge logic, `updateProgress()` method
- `lib/features/achievements/domain/entities/achievement.dart` — `Achievement` Freezed class, `AchievementCategory` enum (progression, skill, collection, streak)
- `lib/features/achievements/presentation/bloc/achievements_bloc.dart` — BLoC for achievement state
- `lib/features/achievements/presentation/pages/` — Current achievements page (needs category tabs)

### Biome Cleared Overlay
- `lib/features/game/presentation/widgets/biome_cleared_overlay.dart` — Existing overlay with confetti + scale animation (1.8s duration)
- `lib/features/game/presentation/bloc/game_bloc.dart` — Needs biome-clear detection logic and overlay trigger
- `lib/features/game/presentation/pages/game_page.dart` — Where overlay is rendered

### Cell Reachability
- `lib/features/game/presentation/bloc/game_bloc.dart` lines 1032-1070 — `_isCellReachable()` method, currently ±2 grid check. Used by `_onRevealCell` (line 379) and `_onToggleFlag` (line 618)

### Prior Phase Context
- `.planning/phases/01-bug-fixes-visual-correctness/01-CONTEXT.md` — Toast pattern via `pendingToast` + `AppToast.info()`
- `.planning/phases/02-organic-chunk-generation/02-CONTEXT.md` — `cell.biomeZone` field for per-cell biome identification

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `BiomeClearedOverlay` widget — existing confetti + scale animation, needs flavor text/stats additions
- `pendingToast` field on `GameState` — established toast pattern from Phase 1, reuse for distance rejection
- `AchievementsLocalDataSource.updateProgress(id, value)` — existing achievement trigger API
- `AchievementCategory` enum — extend with new values (exploration, challenge, hidden)
- `cell.biomeZone` field — added in Phase 2, can be used to track biome clearing

### Established Patterns
- Achievements are purely additive — `getAchievements()` merges `_defaultAchievements` with Hive-stored progress by ID
- GameBloc `_recordRunEnd` fires achievement updates — new triggers wire into same pattern
- TabBar pattern exists elsewhere in app (dashboard has bottom navigation tabs)

### Integration Points
- New achievement triggers wire into `GameBloc._recordRunEnd()` and potentially `_onRevealCell`
- Biome-clear detection needs a `clearedBiomes: Set<int>` or similar tracking on GameState/PlayerState
- Distance rejection reuses `pendingToast` → `AppToast.info()` listener from Phase 1

</code_context>

<specifics>
## Specific Ideas

- Achievement expansion should be significant and creative — not just "reveal 100 cells" → "reveal 200 cells" grind variations
- Hidden achievements should reward curiosity and unusual play patterns
- Biome flavor text should feel celebratory and unique to each biome's theme
- Distance feedback should be clear but not annoying (one toast, not spam)

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-achievement-expansion-exploration-polish*
*Context gathered: 2026-03-25*
