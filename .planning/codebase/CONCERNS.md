# Codebase Concerns

**Analysis Date:** 2026-03-24

## Critical Bugs

**Challenge Progress Abuse — Flag Counter Not Reset:**
- Issue: In `lib/features/game/domain/engine/game_engine.dart` (`toggleFlag` method, lines 756–793), the `correctFlags` counter increments each time a flag is placed on a mine, and decrements when removed. A user can repeatedly flag/unflag the same mine cell to artificially inflate the counter, completing challenges like "Flag 22 mines" without actual progress.
- Files: `lib/features/game/domain/engine/game_engine.dart` (toggleFlag), `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` (progress tracking), `lib/features/game/presentation/bloc/game_bloc.dart` (challenge completion logic at lines 1033–1060)
- Impact: Daily/weekly challenges with correctFlags goals are trivial to complete. Leaderboard integrity compromised. Challenge reward system (100 coins per completion) can be exploited.
- Fix approach: Track flagged cell positions by ID (e.g., `'$row,$col'`) in a `Set<String>` during a run. Only increment `correctFlags` when flagging a mine cell for the first time in that run. Decrement only if unflagging a previously-counted correct flag. This prevents the same cell from contributing multiple times.

**Multi-Boost Interaction Error Overlay:**
- Issue: When user activates certain power-up combinations (e.g., activating Heal boost while Scanner is active without completing scan), an error screen appears over the entire game interface. From `TO_DO.md` line 3: "There is an error screen over whole screen when user clicks on scan boosts and then activates heal boost without completing scan, please fix this for all combinations."
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (power-up activation handlers), `lib/features/game/presentation/widgets/` (power-up UI state management)
- Impact: Game becomes unplayable during specific boost sequences. User must force quit and lose progress.
- Fix approach: Add guard clauses in `_onUsePowerUpOnCell` and `_onActivatePowerUp` handlers to validate that the current power-up state allows the requested action. Return early with appropriate error handling rather than allowing invalid state transitions.

**Cell Adjacency and Zone Gating Issues:**
- Issue: From `TO_DO.md` line 6: "User is able to open cells far from opened part of the map, this shouldn't be possible. User should always start from grasslands and proceed further by expanding explored cells in the grasslands."
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (`_isCellReachable` method, lines 969–1022)
- Impact: Players can skip zones and cheese the game by opening cells far ahead, breaking progression difficulty.
- Fix approach: The `_isCellReachable` check at line 969 has zone gating logic, but verify the distance calculation and 5x5 neighborhood check are working correctly. Add unit tests to validate that only cells adjacent to revealed cells in the current zone can be opened. Consider implementing a stricter flood-fill-based approach to track connected regions.

**Chunk Opening Appearance Issues:**
- Issue: From `TO_DO.md` line 5: "Opening of the chunks doesnt feel natural. There are a lot of squared opening and shapes and map looks glitchy like something is cut off."
- Files: `lib/features/game/presentation/widgets/game_board.dart` (rendering), `lib/features/game/domain/engine/game_engine.dart` (chunk generation/adjacency)
- Impact: Visual polish/UX issue. Players perceive the map reveal as unrefined.
- Fix approach: Ensure all chunk boundaries are seamlessly loaded and rendered. Check that cascade reveal logic in the game engine properly calculates adjacent cells across chunk boundaries (currently done at lines 73–98). Verify that the viewport rendering in `game_board.dart` includes all visible chunks and doesn't clip partially-visible chunks. Add rounded corners or fade effects to revealed area edges.

---

## Tech Debt

**Firebase SDK Pinning Issues:**
- Issue: `pubspec.yaml` (lines 39–45) uses `firebase_core: any`, `firebase_analytics: any`, etc. without version constraints. This allows breaking changes between minor versions and makes reproduction difficult.
- Files: `pubspec.yaml`
- Impact: CI/CD runs may pass locally but fail on other machines. Upgrades could silently break analytics, crash reporting, or authentication.
- Fix approach: Pin to specific Firebase SDK versions (e.g., `firebase_core: ^9.15.0`). Run `flutter pub get` to lock to `pubspec.lock`, then commit. Test thoroughly when upgrading.

**RevenueCat API Keys Not Configured:**
- Issue: `lib/core/constants/app_constants.dart` (lines 15–18) contains placeholder API keys: `'YOUR_REVENUECAT_IOS_KEY'` and `'YOUR_REVENUECAT_ANDROID_KEY'`.
- Files: `lib/core/constants/app_constants.dart`, `pubspec.yaml` (dependency: `purchases_flutter: ^9.13.1`)
- Impact: In-app purchases and subscription handling will fail silently in production. Users cannot buy premium features or skins.
- Fix approach: Add environment-based config loading. For development, inject keys via build args or CI/CD secrets. Use a config file (`.env`) loaded at runtime for staging/production. Never commit real keys; use `git-crypt` or similar for sensitive data.

**Minimal Test Coverage:**
- Issue: Only one test file exists: `test/widget_test.dart` (placeholder). Game engine logic, BLoC state management, and data persistence are untested.
- Files: `test/widget_test.dart` (trivial placeholder)
- Impact: Regressions in core mechanics (e.g., mine generation, challenge tracking, power-up interactions) go undetected. Difficult to refactor safely.
- Fix approach: Add unit tests for:
  - `GameEngine.generateChunk()` — verify mine placement respects zone density, shadow mines, and adjacency calculations
  - `GameEngine.toggleFlag()` — test flag placement, removal, and `correctFlags` counter (especially after bug fix)
  - Challenge progress tracking — verify goals increment correctly without double-counting
  - Power-up interactions — test all boost combinations for invalid state transitions
  - Chunk reachability — verify only connected cells can be opened
  - Target: 80% coverage for game logic, 100% for critical paths.

---

## Security Considerations

**Hardcoded Ad Credentials and API Keys:**
- Issue: `lib/core/constants/app_constants.dart` (lines 21–43) contains hardcoded AdMob IDs split between debug and production. Firebase config is auto-loaded from platform-specific files, but keys are visible in code.
- Files: `lib/core/constants/app_constants.dart`, `lib/firebase_options.dart`
- Current mitigation: AdMob IDs are in code but use `kDebugMode` check to segregate test vs. live IDs.
- Recommendations:
  - Move all ad IDs to Firebase Remote Config (already imported via `firebase_remote_config: any`) so changes don't require app updates
  - Ensure `.gitignore` blocks `firebase_options.dart` if it contains sensitive data (currently it's generated, so safe)
  - Verify no API keys are logged or exposed in error messages

**First-Click Safety Tokens Persisted Across Sessions:**
- Issue: `lib/features/game/domain/engine/game_engine.dart` (lines 20–28) stores removed mine positions in a static `Set<String>` that persists across chunks but is vulnerable to manipulation if serialization is compromised.
- Files: `lib/features/game/domain/engine/game_engine.dart`, `lib/features/game/data/datasources/game_save_datasource.dart`
- Current mitigation: Tokens are only used during chunk generation (deterministic seed-based). No network transmission.
- Recommendations:
  - Ensure `game_save_datasource.dart` persists removed mines in Hive with integrity checks
  - Never expose removed mine positions in leaderboard data or analytics

---

## Performance Bottlenecks

**Unbounded Chunk Memory Growth:**
- Issue: `lib/features/game/presentation/bloc/game_bloc.dart` (lines 653–658) prunes chunks only after 40+ are loaded. For extended play sessions or large viewport pans, memory could spike.
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (_onSetViewport, _pruneDistantChunks)
- Cause: Chunks are generated on-demand and stored in `board.chunks` map. Pruning threshold is 40 chunks; on a 42-inch display or with high zoom, this can represent significant memory.
- Improvement path:
  - Lower pruning threshold from 40 to 20–30 chunks
  - Profile memory usage with stress tests (pan far from spawn, high zoom)
  - Consider LRU eviction policy: track chunk access times and evict least recently accessed chunks first
  - Monitor frame rate during heavy panning; if FPS drops below 60, prune more aggressively

**Cascade Reveal Performance on Low-Density Zones:**
- Issue: `lib/features/game/domain/engine/game_engine.dart` (lines 73–98 and adjacent reveal logic) performs BFS for cascade reveals. Zone 1 (12% mines) can cascade and reveal 20–40 cells per click; no cell count limit.
- Files: `lib/features/game/domain/engine/game_engine.dart`
- Cause: Each revealed safe cell triggers adjacent cell checks; low mine density means long cascades.
- Improvement path:
  - Cap cascade reveals at 100 cells per action (or make configurable per zone)
  - Batch state updates to reduce BLoC emissions during large reveals
  - Use isolate (Dart background thread) for expensive cascade calculations in extreme cases
  - Monitor FPS during large cascades on low-end devices

**Widget Rebuild on Every Board State Change:**
- Issue: `lib/features/game/presentation/widgets/game_board.dart` (large StatefulWidget) rebuilds the entire grid whenever board state changes. No `RepaintBoundary` or child widget memoization observed.
- Files: `lib/features/game/presentation/widgets/game_board.dart`
- Cause: BLoC emissions trigger full widget rebuild; game board contains 100+ cells, each with custom paint logic.
- Improvement path:
  - Wrap cell rendering in `RepaintBoundary` for children that don't change
  - Cache computed cell positions and colors
  - Use `CustomPaint` with offscreen buffer to render grid in one pass
  - Profile with DevTools Frame inspector to identify jank

---

## Fragile Areas

**Challenge Goal Completion Logic:**
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (lines 1033–1060, `_isDailyChallengeComplete`, `_challengeProgress`)
- Why fragile: Challenge completion is checked during every game event (reveal, flag, etc.). If the progress type changes (e.g., from `revealCells` to `correctFlags`), callers must update their logic. No schema validation.
- Safe modification:
  - Add integration tests for each challenge type (5 types × 50 goals in pool = many combinations)
  - Use sealed classes (Dart's sealed feature via `final` + inheritance) to enforce switch exhaustiveness on `DailyChallengeType`
  - Add `assert(goal.isComplete(...))` checks in tests to catch mismatches
- Test coverage: Currently missing. Add tests in `test/` for each challenge type with mock player states

**Flag Counting and Leaderboard Persistence:**
- Files: `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` (lines 29–53, `recordAttempt`), `lib/features/game/presentation/bloc/game_bloc.dart` (lines 586–610, challenge recording)
- Why fragile: Once a challenge is marked complete, it's recorded in leaderboard and locked. Bug in flag counting (e.g., the double-count bug) creates permanent corruption in leaderboard entries.
- Safe modification:
  - Add a `version` field to leaderboard entries (JSON: `'version': 2`) so corrupted v1 entries can be migrated
  - Validate challenge goals during load; warn if player score > 2x expected max for that goal
  - Add audit logging to record all challenge events (started, progress updates, completed) in Hive for debugging
- Test coverage: Add tests to verify leaderboard entries are valid and immutable after recording

**Power-Up State Machine:**
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (lines 410–560, `_onActivatePowerUp`, `_onUsePowerUpOnCell`)
- Why fragile: No explicit state machine for power-ups. Multiple handlers can trigger sequentially without checking preconditions. Bug with Scanner → Heal interaction (line 3 of TO_DO) suggests missing state guards.
- Safe modification:
  - Document the power-up state transitions (idle → active → targeting → used → idle)
  - Add explicit guard checks at the start of each handler: `if (activePowerUp != expectedType) return`
  - Use an enum `PowerUpState` to track current activation state, not just the inventory list
- Test coverage: Add tests for invalid boost sequences (Scanner without completing, switching boosts mid-activation, etc.)

---

## Scaling Limits

**Infinite Chunk Generation and Network Load:**
- Current capacity: Chunks are generated deterministically per-seed, so re-entering the same seed re-generates (or loads cached chunks via Hive). No network calls during chunk generation.
- Limit: If the game ever adds server-side leaderboards or real-time multiplayer, chunk data could become a network bottleneck. Currently, local only.
- Scaling path:
  - Pre-compute and cache chunks on first play, store in Hive with chunk coordinates as keys
  - If multiplayer is added later, implement server-side chunk caching and CDN distribution
  - Implement chunk versioning (e.g., `chunk_v2`) so old chunks don't bloat storage

**Leaderboard Size on Device Storage:**
- Current capacity: `daily_challenge_local_datasource.dart` (line 121) keeps top 50 entries. Weekly leaderboard (similar approach) also capped.
- Limit: Hive box size grows unbounded if multiple users or long play history. 50 × ~100 bytes per entry ≈ 5KB per leaderboard; negligible unless many separate leaderboards exist.
- Scaling path:
  - Add configurable retention policy: trim entries older than 90 days
  - Implement archival: move old leaderboards to a separate Hive box (e.g., `daily_leaderboard_archive_2026_q1`)
  - Monitor Hive box size with `box.length` and log warnings if > 1000 entries

---

## Dependencies at Risk

**Freezed Code Generation Fragility:**
- Risk: `freezed_annotation: ^3.0.0`, `freezed: ^3.0.0` (dev) generate `.freezed.dart` files. Breaking changes in Freezed 4.x could require major refactoring.
- Impact: 20+ entity files depend on Freezed (e.g., `lib/features/game/domain/entities/player_state.freezed.dart`). Upgrade failure = no code generation.
- Migration plan:
  - Pin to Freezed 3.x with upper bound: `freezed: '>=3.0.0 <4.0.0'`
  - Test major upgrades in CI before merging
  - Document any custom Freezed configs (none detected currently)

**auto_route Navigation Generator:**
- Risk: `auto_route: ^11.1.0` (dev: `auto_route_generator: ^10.5.0`) generates `router.gr.dart`. Major version mismatch between main and generator packages can cause build failures.
- Impact: App navigation breaks; app won't compile.
- Migration plan:
  - Keep main and generator packages in lockstep (currently 11.1.0 and 10.5.0, close versions)
  - Test navigation routes after any router update
  - Monitor pub.dev for security advisories

**Firebase SDK Any Pinning (Addressed Above):**
- See Tech Debt section. Recommend pinning all Firebase packages to known-good versions.

---

## Missing Critical Features

**No Persistence for In-Progress Game State Across App Crashes:**
- Problem: If the app crashes during gameplay, the run is lost (though `_gameSaveSource.saveGame()` is called in `close()`, if the crash happens before timely save, data is lost).
- Blocks: Long play sessions; prevents resume across force quit scenarios.
- Recommendation: Implement periodic auto-save (every 10 seconds or after every 5 cells revealed). Track last save time; on app resume, offer to restore from checkpoint.

**No Undo/Redo for Cell Reveals or Flags:**
- Problem: Mis-clicks on cells are permanent until mine hit.
- Blocks: Accessibility for players with motor impairments; reduces frustration.
- Recommendation: Add 1–2 undo slots (low memory overhead). Limit to reveal/flag actions only, not power-up usage.

**No Offline Mode Indicator or Graceful Fallback:**
- Problem: If Firebase is unreachable (flight mode, no internet), analytics, auth, remote config may silently fail without user feedback.
- Blocks: Playing on flights or areas with poor connectivity.
- Recommendation: Wrap Firebase calls with timeout (5s) and cached fallbacks. Show "Offline" badge in HUD. Queue analytics events locally for later sync.

---

## Test Coverage Gaps

**Game Engine Logic — Zero Coverage:**
- What's not tested: Chunk generation (`generateChunk`), mine placement algorithms, biome density validation, shadow mine mechanics, adjacency calculations, cascade reveal logic, hot cell placement.
- Files: `lib/features/game/domain/engine/game_engine.dart` (800+ lines, no unit tests)
- Risk: Core gameplay mechanics may have silent bugs (e.g., mine placement not respecting spawn safety zone, shadow mines counted as adjacent mines). Regressions go unnoticed.
- Priority: High — game engine is the heart of the app.

**Challenge Tracking and Validation — Zero Coverage:**
- What's not tested: Challenge progress tracking, goal completion checks, leaderboard recording, streak updates, daily challenge date-based selection.
- Files: `lib/features/daily_challenge/` (data sources, BLoC), `lib/features/game/presentation/bloc/game_bloc.dart` (challenge completion logic)
- Risk: Challenge bugs (like the flag counter abuse) go undetected. Leaderboard corruption.
- Priority: High — monetization and player engagement depend on challenges.

**Power-Up Interactions — Zero Coverage:**
- What's not tested: All power-up types (Scanner, Shield, Medkit, Magnet, DoubleScore, Coins, ScoreGem), interactions with board state, invalid state transitions, edge cases (e.g., Scanner on mine, Magnet in red zone with low contrast).
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (power-up handlers), `lib/features/game/domain/engine/game_engine.dart` (power-up logic)
- Risk: Power-up bugs break balance and gameplay experience. Multi-boost interaction errors (TO_DO line 3) could have been caught with interaction tests.
- Priority: High.

**BLoC State Management — Zero Coverage:**
- What's not tested: GameBloc event handling, state emissions, integration with data sources, analytics logging.
- Files: `lib/features/game/presentation/bloc/game_bloc.dart` (1300+ lines), other BLoCs
- Risk: State transitions may be incorrect (e.g., game stuck in `paused` state, impossible state combinations). Hard to debug on user devices.
- Priority: Medium — secondary to game engine but important for stability.

**Data Persistence — Zero Coverage:**
- What's not tested: Hive saves/loads, game state serialization, leaderboard persistence, achievement unlock logic.
- Files: `lib/features/game/data/datasources/game_save_datasource.dart`, `lib/features/daily_challenge/data/datasources/`, `lib/features/achievements/data/datasources/`
- Risk: Data loss on app upgrade or corruption if Hive schema changes.
- Priority: Medium.

---

## UI/UX Concerns

**Skin Color Contrast Issues:**
- Issue: From `TO_DO.md` lines 1–2: "Fix color palettes for skins, for some skins there is not a lot of contrast so It is hard to see difference between cells. When user is in the red zone and uses magnet boost, magneted cells are barely visible, please fix this contrast."
- Files: `lib/features/skins/domain/entities/cell_skin.dart` (skin definitions), `lib/features/game/presentation/widgets/cell_widget.dart` (rendering)
- Impact: Accessibility issue. Players with color blindness or using certain skins (e.g., Toxic, Midnight, Volcanic) may struggle to see cells or distinguish revealed vs. unrevealed.
- Fix approach:
  - Add WCAG AAA contrast ratio validation for all skin color pairs (unrevealed + revealed, revealed + flagged, etc.). Aim for 7:1 contrast minimum.
  - Special case for magnet targeting: use a distinct border or glow (currently just dimmed color), not reliance on color alone.
  - Test with accessibility tools (Dart: `dart analyze` + custom lint rules; manual: color blind simulator)
  - Update skin definitions to use higher-contrast colors where needed.

---

*Concerns audit: 2026-03-24*
