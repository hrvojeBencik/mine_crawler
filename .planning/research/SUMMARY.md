# Project Research Summary

**Project:** MineCrawler v1.1.0
**Domain:** Mobile minesweeper-exploration puzzle game — bug-fix and polish milestone
**Researched:** 2026-03-24
**Confidence:** HIGH

## Executive Summary

MineCrawler v1.1.0 is a polish and bug-fix milestone, not a greenfield build. The existing stack (Flutter + Clean Architecture + BLoC/Cubit + Freezed + Hive + Firebase + RevenueCat + AdMob) is sound and unchanged. All four work areas — organic chunk generation, color contrast fixes, achievement expansion, and biome-cleared celebration UI — can be implemented with zero new dependencies using algorithms and APIs already available in the codebase. The recommended approach leans on pure Dart cellular automata for biome smoothing, Flutter's built-in `Color.computeLuminance()` for WCAG validation, and the established `GameBloc → AchievementsLocalDataSource.updateProgress()` pattern for new achievements.

The highest-priority work is bug remediation: four active issues (skin contrast failures, magnet visibility in red zones, boost combo error screens, and daily challenge flag exploits) must be resolved before feature additions land. Each bug has a clearly defined fix location and a known root cause from codebase analysis. The feature additions (achievement expansion to 57 across 7 categories, biome-cleared flavor text, organic chunk edges, exploration distance enforcement) are all additive and architecturally low-risk when the established patterns are followed.

The dominant risk across all work areas is inadvertent regressions: chunk generation changes that corrupt in-progress saves, achievement ID changes that wipe existing player progress, reachability fixes that break cascade reveals, and power-up guards that patch only one of the N² invalid transition pairs. Each risk has a concrete prevention strategy — the key is front-loading the correct pattern decisions before writing code, not after a regression surfaces in QA.

---

## Key Findings

### Recommended Stack

The stack is fixed. No new packages are required or recommended for this milestone. All implementation uses the existing toolkit: `GameEngine` (pure static Dart), `GameBloc` / `AchievementsBloc` (BLoC pattern), Freezed entities, Hive data sources, and `flutter_animate` (already present at ^4.5.2) for celebration UI polish.

**Core technologies:**
- **Dart / `dart:math`**: Cellular automata smoothing for chunk generation — 20-line pure Dart implementation, no library, integrates directly into `GameEngine._generateMineMap`
- **`Color.computeLuminance()` (dart:ui)**: WCAG 2.0-correct contrast ratio calculation built into every Flutter app — call once per skin at init time, never per frame
- **`flutter_animate` ^4.5.2**: Achievement unlock toast animations, biome-cleared dialog entry — already in project, use `.shimmer()`, `.scale()`, `.fadeIn()` effects
- **Hive + Freezed (existing)**: Achievement expansion is purely additive — append to `_defaultAchievements`, add `updateProgress` calls in `GameBloc`; merge-by-ID pattern handles new entries automatically

Packages explicitly ruled out: `fast_noise` (unmaintained, wrong abstraction for discrete zone grids), `open_simplex_noise` (unmaintained), `confetti` (existing `BiomeClearedOverlay` particle system already works), `games_services` (unnecessary given local Hive + Firebase leaderboard).

### Expected Features

**Must fix (P1 bugs — release blockers):**
- Skin contrast failures — all cell states must meet 3:1 ratio minimum per skin (WCAG floor)
- Magnet boost visibility in Magma Fields (red zone) — fix is in `cell_widget.dart` rendering layer, not `cell_skin.dart`
- Boost combo error screen — Scanner → Heal and all N² invalid transitions require a `PowerUpPhase` state machine, not per-handler patches
- Daily challenge flag exploit — `Set<String>` deduplication in `GameEngine.toggleFlag`; audit all five `DailyChallengeType` branches

**Must add (P1 features):**
- Achievement expansion: 27 → 57 achievements across 7 categories (progression, skill, collection, streak, challenge, exploration, hidden/secret)
- Biome-cleared popup: add per-biome flavor text; optionally defer segment stats to v1.1.x
- Organic chunk edges: density-lerp between biome thresholds first, then 2-pass cellular automata post-processing
- Exploration distance enforcement: max 5 cells from nearest opened cell, checked in `GameBloc._isCellReachable` for user-initiated reveals only

**Should add (P2 quality):**
- Hidden/secret achievements (6 target; zero current): low implementation cost, high delight and word-of-mouth value
- Behavior-based achievements (Speed Demon, Pacifist Crawler, No Flags, etc.): highest differentiation vs. grind-style milestones
- Boost combo active-state visual indicator: cancel button or overlay to prevent invalid state entry, not just guard on activation

**Defer to v1.1.x / v2+:**
- Per-biome stats in biome-cleared popup (requires session tracking refactor)
- Hidden achievement discovery UI ("???" entry in achievements list)
- Per-biome atmospheric sound on zone clear
- Achievement share cards
- Achievement streaks (meta-achievements)

### Architecture Approach

The codebase follows a clean layered architecture where `GameEngine` acts as a pure functional domain boundary (all procedural logic, no state), `GameBloc` acts as a constraint gate and orchestrator (validates inputs, calls engine, fires side effects), and data sources are accessed directly from `GameBloc` for game-loop concerns. All new work follows the same three-layer split: engine changes for generation algorithms, BLoC changes for behavioral constraints and achievement wiring, data source changes for achievement definitions.

**Major components and their milestone responsibilities:**
1. `GameEngine._generateMineMap` — add cellular automata smoothing post-pass; must not touch RNG salts; keep deterministic per seed
2. `GameBloc._isCellReachable` — tighten from ±2 to correct radius for user clicks; cascade reveals explicitly exempt
3. `GameBloc._onActivatePowerUp` — replace per-handler guards with `PowerUpPhase` enum state machine covering all transition pairs
4. `GameEngine.toggleFlag` / `PlayerState` — add `flaggedMinePositions: Set<String>` for deduplication; use `@Default({})` for save compatibility
5. `AchievementsLocalDataSource._defaultAchievements` — append-only new entries; never change existing `id` or `targetValue`
6. `GameBloc._recordRunEnd` — add `updateProgress` calls for each new achievement ID

### Critical Pitfalls

1. **Exploit fix that creates new exploits** — Patching only `correctFlags` leaves four other `DailyChallengeType` branches exploitable the same way. Fix: audit all five challenge types; write one test per type covering the place/remove/place cycle. Use `'${row}_${col}'` key format (underscore separator avoids negative-coordinate collisions).

2. **Reachability fix breaks cascade reveal** — Routing cascade BFS through `_isCellReachable` stops flood-fill at the distance boundary, making zero-mine cells feel broken. Fix: add an explicit `userInitiated` distinction; cascade reveals are exempt from distance check but still respect zone gating.

3. **Chunk generation change invalidates in-progress saves** — Any algorithm change that shifts mine positions corrupts saves. Fix: introduce `generatorVersion` field in `GameEngine` (static const); on save load, if version mismatch detected for an in-progress run, end the run gracefully. Apply smoothing as a post-pass that never changes the initial RNG placement formula.

4. **Achievement expansion drops progress for existing players** — Changing an existing achievement's `id` or `targetValue` causes silent progress reset on next merge. Fix: treat IDs as immutable database keys; only append new entries; add a `if (achievement.isUnlocked) return` guard in `unlockAchievement` to prevent repeated unlock notifications and timestamp resets.

5. **Power-up fix patches one transition, leaves N² open** — Adding `if (activePowerUp == scanner) return` in the Heal handler does not fix Magnet → Heal, Scanner → Magnet, etc. Fix: introduce `PowerUpPhase` enum (`idle`, `activating`, `targeting`) on `GameState`; every handler starts with `if (state.powerUpPhase != PowerUpPhase.idle) return`. Write one test per power-up type covering all interrupt scenarios.

---

## Implications for Roadmap

Based on combined research, the natural phase structure follows the dependency graph: fix state correctness issues first (they affect testing reliability), then add features that layer on top of correct state, then polish the experience.

### Phase 1: Critical Bug Fixes

**Rationale:** Four bugs are release blockers; they affect existing features that new work builds on top of. Fixing them first ensures a clean test baseline and prevents QA churn from regressed state later. The flag exploit fix, power-up state machine, and reachability enforcement all touch shared state — if done after achievement expansion, regression testing doubles in surface area.

**Delivers:** No new exploits in challenges; no error screens from boost combos; correct adjacency enforcement without breaking cascades; WCAG-compliant skin contrast including magnet visibility.

**Addresses:** All four P1 bug items from FEATURES.md.

**Avoids:**
- Pitfall 1 (exploit fix creates new exploit) — audit all five DailyChallengeType branches in this phase
- Pitfall 2 (cascade breaks) — explicitly distinguish user-initiated vs. cascade reveals in the reachability fix
- Pitfall 5 (power-up partial fix) — implement full `PowerUpPhase` state machine, not per-handler patches
- Skin contrast pitfall — fix `cell_widget.dart` rendering layer for magnet overlay, not just `cell_skin.dart`

**Research flag:** None needed — all fix locations are precisely identified from codebase analysis.

### Phase 2: Chunk Generation Organic Edges

**Rationale:** Kept separate because it is the highest-risk change (potential save corruption) and requires the `generatorVersion` guard as its first task before any algorithm changes. Separating it from bug fixes keeps the risk surface contained.

**Delivers:** Visually organic biome boundaries; no hard rectangular edges; preserved determinism for daily challenge reproducibility.

**Addresses:** Organic biome edge feature (P2 from FEATURES.md).

**Implements:** `GameEngine._generateMineMap` changes (density lerp first, then 2-pass cellular automata post-pass).

**Avoids:**
- Pitfall 3 (generation change invalidates saves) — `generatorVersion` bump is the first task; post-pass runs after RNG placement, never changes seed formula
- Architecture anti-pattern 4 (changing generation salts)

**Research flag:** None — the cellular automata algorithm and integration point are fully specified in STACK.md and ARCHITECTURE.md.

### Phase 3: Achievement Expansion

**Rationale:** Achievement expansion is purely additive and has the lowest regression risk of all feature work. It belongs after bug fixes because: (a) the exploit fix changes how `correctFlags` is counted — new achievement triggers should be written against correct counting logic; (b) the power-up state machine fix ensures achievement triggers during boost usage fire on valid state.

**Delivers:** 27 → 57 achievements across 7 categories; biome-specific and behavior-based achievements; 6 hidden/secret achievements; no existing player progress lost.

**Addresses:** Achievement expansion (P1), hidden achievements (P2), behavior-based achievements (P2) from FEATURES.md.

**Avoids:**
- Pitfall 4 (achievement progress drops) — append-only additions, `if (achievement.isUnlocked) return` guard on unlock, migration test with existing save before merging
- Architecture anti-pattern 2 (routing through AchievementsBloc) — direct `_achievementsSource.updateProgress()` from GameBloc
- Architecture anti-pattern 3 (modifying by index or renaming IDs)

**Research flag:** None — pattern is established and well-documented from codebase analysis. New achievement specs (IDs, categories, triggers, thresholds) need product decisions, but the engineering pattern is clear.

### Phase 4: Celebration UI and Exploration Constraint

**Rationale:** Grouped together because both are self-contained UI/UX additions with no state machine risk. The exploration distance constraint builds on the reachability fix from Phase 1 (the guard is already in the right place; Phase 4 only tunes the radius and adds user-facing feedback). Biome-cleared flavor text is purely additive copy.

**Delivers:** Biome-cleared popup with per-biome flavor text; correct "frontier" feel via 5-cell exploration limit; shake/tooltip feedback on blocked cell taps; biome-cleared popup suppressed for Zone 0.

**Addresses:** Biome-cleared popup enhancement (P1), exploration distance enforcement (P2), boost active-state indicator (P2) from FEATURES.md.

**Avoids:**
- UX pitfall: silent rejection of blocked cells — show shake animation or tooltip
- UX pitfall: biome-cleared popup on Zone 0 (Grasslands) — suppress for starting zone

**Research flag:** None — `BiomeClearedOverlay` already implemented; trigger logic pattern specified in STACK.md.

### Phase Ordering Rationale

- **Bugs before features:** New achievement triggers, exploration enforcement, and UI polish all depend on correct state. Writing them against buggy state means double-testing.
- **Generation isolated in Phase 2:** The `generatorVersion` guard and post-pass approach are the safest path to save compatibility; isolating in its own phase limits blast radius if a regression is found.
- **Achievement expansion in Phase 3:** Purely additive, late enough that the exploit fix is in place, early enough that QA can accumulate achievement unlock validation time before release.
- **UI/exploration last:** Lowest risk, most visible polish — ideal for a final phase that can ship confidence-ready.

### Research Flags

Phases likely needing deeper research during planning:
- **Phase 1 (bug fixes):** The correct `PowerUpPhase` state machine values and the precise `_isCellReachable` radius change (currently ±2; target unclear beyond "max 5 cells") need confirmation with product owner before implementation. Not a research gap — a requirements gap.

Phases with standard patterns (skip research-phase):
- **Phase 2 (chunk generation):** Algorithm is fully specified in STACK.md. No additional research needed.
- **Phase 3 (achievement expansion):** Pattern is established and documented. Engineering is clear; content (achievement names, thresholds, flavor text) is a product decision.
- **Phase 4 (celebration UI + exploration):** Both are additive with no novel technical challenges.

---

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | No new dependencies; existing stack confirmed via pub.dev and Flutter API docs; all algorithms verified against canonical sources (RogueBasin, WCAG W3C, Flutter official docs) |
| Features | HIGH | Feature set derived from direct codebase audit + competitor analysis + Google Play Games requirements; bug list from CONCERNS.md (direct observation) |
| Architecture | HIGH | Direct codebase analysis of all affected files; component boundaries, data flow, and integration points explicitly verified |
| Pitfalls | HIGH | All pitfalls derived from direct codebase observation of actual patterns (static `_removedMines`, merge-by-ID logic, cascade path through BLoC); not speculative |

**Overall confidence:** HIGH

### Gaps to Address

- **Exploration distance radius:** The correct maximum distance value ("max 5 cells") needs product confirmation before implementation. The current `±2` neighborhood in `_isCellReachable` and the target "5 cells from nearest opened cell" may not map to a simple loop range change — BFS from nearest opened cell is architecturally different from Chebyshev distance from spawn. Resolve this ambiguity before Phase 4 planning.

- **Biome-cleared Zone 0 suppression:** Confirm with product whether Zone 0 (Grasslands) clearing should show no popup, a simplified popup, or a first-run tutorial popup instead. Architecture handles any of these; the decision affects Phase 4 implementation.

- **Achievement content (IDs, thresholds, flavor text):** The engineering patterns are clear; the 30 new achievement definitions (IDs, `targetValue`s, descriptions, trigger conditions) need product sign-off. This should be resolved during Phase 3 planning, not during research.

- **`generatorVersion` migration UX:** Research recommends gracefully ending in-progress runs on version mismatch. Confirm whether players receive coins compensation or a simpler "start fresh" dialog. Affects Phase 2 implementation detail.

---

## Sources

### Primary (HIGH confidence)
- Direct codebase analysis — `game_engine.dart`, `game_bloc.dart`, `achievements_local_datasource.dart`, `biome_config.dart`, `biome_cleared_overlay.dart`, `daily_challenge_pool.dart`, `player_state.dart`
- `.planning/codebase/CONCERNS.md` and `.planning/PROJECT.md` — active requirements and fragile areas
- [Color.computeLuminance() — Flutter API docs](https://api.flutter.dev/flutter/dart-ui/Color/computeLuminance.html) — WCAG 2.0-correct implementation
- [Cellular Automata Cave Generation — RogueBasin](https://www.roguebasin.com/index.php/Cellular_Automata_Method_for_Generating_Random_Cave-Like_Levels) — B5/S5 smoothing rule
- [Google Play Games Achievement Guidelines](https://developer.android.com/games/pgs/achievements) — quantity and early-achievability requirements
- [Game Developer: Achievement Design 101](https://www.gamedeveloper.com/design/achievement-design-101) — Greg McClanahan's framework
- [Game Developer: Robust Achievement Systems](https://www.gamedeveloper.com/design/designing-and-building-a-robust-comprehensive-achievement-system) — 6-category taxonomy
- [WCAG Color Contrast Guidelines](https://webaim.org/articles/contrast/) — 4.5:1 text, 3:1 graphical elements

### Secondary (MEDIUM confidence)
- [flutter_animate on pub.dev](https://pub.dev/packages/flutter_animate) — version 4.5.2, actively maintained
- [confetti on pub.dev](https://pub.dev/packages/confetti) — version 0.8.0, evaluated and ruled out
- [fast_noise on pub.dev](https://pub.dev/packages/fast_noise) — evaluated and ruled out (unmaintained, wrong abstraction)
- [NoisePosti.ng: Fast Biome Blending](https://noiseposti.ng/posts/2021-03-13-Fast-Biome-Blending-Without-Squareness.html) — Voronoi-noise alternative considered
- [Homa Games: Engaging Puzzle Games](https://www.homagames.com/blog/the-art-and-science-of-crafting-engaging-puzzle-games) — mobile puzzle player behavior
- [Building WCAG-Compliant Flutter Components — DEV Community](https://dev.to/zoegilbert/building-wcag-compliant-flutter-components-automating-contrast-calculations-56h2) — `computeLuminance()` cross-validated

### Tertiary (LOW confidence)
- [LottieFiles confetti animations](https://lottiefiles.com/30112-level-complete-confetti-effect) — Flutter Lottie vs `confetti` tradeoffs; evaluated as unnecessary for this milestone

---

*Research completed: 2026-03-24*
*Ready for roadmap: yes*
