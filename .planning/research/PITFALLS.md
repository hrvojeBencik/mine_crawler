# Pitfalls Research

**Domain:** Minesweeper/exploration mobile game — bug-fix and polish milestone
**Researched:** 2026-03-24
**Confidence:** HIGH (derived from direct codebase analysis + CONCERNS.md audit)

---

## Critical Pitfalls

### Pitfall 1: Exploit Fix That Creates a New Exploit

**What goes wrong:**
Fixing the flag-counter double-count bug by tracking flagged positions with a `Set<String>` — but keying on `'$row,$col'` — still allows abuse if cell coordinates collide (e.g., negative row values producing the same string as positive ones). Worse, if the fix only guards `correctFlags` but not `flagsPlaced`, a player can still inflate `flagsPlaced`-based challenges by flagging non-mine cells rapidly.

**Why it happens:**
Developers patch the symptom (the counter increments) without auditing every challenge type that reads from `PlayerState`. The flag pool has five `DailyChallengeType` variants — `revealCells`, `reachScore`, `achieveStreak`, `reachZone`, and `correctFlags`. Fixing `correctFlags` while leaving the others unchecked means any challenge that reads a mutable accumulator is a potential exploit.

**How to avoid:**
- When implementing the `Set<String>` deduplication fix in `GameEngine.toggleFlag`, audit all five `DailyChallengeType` branches in `_challengeProgress` for similar accumulator abuse.
- Use `'${row}_${col}'` (underscore separator) instead of `'$row,$col'` to prevent negative-coordinate string collisions (e.g., `-1,2` vs `1,-2` are distinct but `'-1,2'` could not be confused; still, prefer explicit separator).
- After the fix, write one test per challenge type that exercises the exact exploit path (place/remove/place same cell, repeat 50x) and asserts the counter does not exceed legitimate values.
- Check `flagsPlaced` accumulation too — if any challenge ever uses it as a goal, it will be exploitable the same way.

**Warning signs:**
- A challenge with `DailyChallengeType.correctFlags` can be completed in under 10 seconds of play.
- Leaderboard entries appear with `correctFlags` values far exceeding the number of mines in a typical zone.
- CI passes but no test covers the toggle-toggle-toggle cycle.

**Phase to address:** Phase that fixes the flag exploit. Run a full exploit-audit sweep of all five challenge types before closing that phase.

---

### Pitfall 2: Adjacency-Distance Fix Breaks Cascade Reveal

**What goes wrong:**
Enforcing the max-5-cell opening distance (adding stricter guard logic to `_isCellReachable`) silently breaks cascade reveal. The cascade BFS in `GameEngine` calls reveal recursively on neighbors — those neighbors are not user-initiated clicks, so they bypass `_isCellReachable`. If a developer accidentally routes cascade reveals through the reachability check, every zero-mine safe cell cascade stops at the boundary of the "reachable" zone, making Zone 1 (low mine density) feel broken.

Conversely, if the reachability check is only applied to user clicks but cascade reveals are allowed to propagate into unrevealed distant chunks, the distance constraint is trivially bypassed via cascade.

**Why it happens:**
`_isCellReachable` lives in `game_bloc.dart`, not in `GameEngine`. The cascade logic lives in `GameEngine`. When tightening reachability rules, developers often enforce them only at the BLoC event handler entry point (`_onRevealCell`), forgetting that the cascade itself triggers reveals for cells the user never clicked.

**How to avoid:**
- Distinguish between user-initiated reveals (must pass `_isCellReachable`) and cascade-triggered reveals (exempt from the distance check, but should still respect zone gating).
- Add a `bool userInitiated` flag or a separate code path so the constraint is explicit and not accidentally applied to cascades.
- Write a unit test: place spawn at (0,0), open a zero-mine cell at (1,1), verify cascade propagates to (4,4) but a subsequent *user click* at (20,20) is rejected.

**Warning signs:**
- Players report "cells don't open even when adjacent."
- Cascade reveals stop prematurely — a click on an empty cell reveals only 1 cell instead of a flood-fill area.
- `_isCellReachable` is called inside a loop or BFS iteration rather than only at the top of `_onRevealCell`.

**Phase to address:** Phase enforcing the cell-opening distance constraint.

---

### Pitfall 3: Chunk Generation Seed Change Invalidates In-Progress Saves

**What goes wrong:**
Improving chunk generation (smoother organic edges, biome blending) changes the procedural output for any given seed + chunk coordinates. Players who saved a game mid-run will load a board where the visible chunks match their saved state but any newly generated chunks use the new algorithm. The boundary between old-style and new-style chunks will be visible as a jarring seam. Worse, if mine positions change, a player may be "safe" on their saved board but open a newly generated chunk that now has a mine where the old algorithm did not.

**Why it happens:**
Procedural generation changes are treated as a visual fix, not a save-format change. `GameEngine.generateChunk` is deterministic per seed, but "deterministic" only holds if the algorithm is unchanged. `_removedMines` (the first-click safety set) is persisted in saves — but if mine positions shift, the removed set no longer corresponds to real mine positions, invalidating the safety guarantee.

**How to avoid:**
- Introduce a `generatorVersion` field in `GameState` or the save file. Saved games carry the version they were generated with. On load, if the save's `generatorVersion` != current version, either migrate or offer the player a "start fresh" option.
- For in-progress saves (partial boards), any chunk that has already been revealed is safe to keep as-is (player already saw it). Only newly generated chunks use the new algorithm. This is the correct migration path: never re-generate revealed chunks.
- The simplest safe approach: bump a constant `static const int generatorVersion = 2` inside `GameEngine`. On save load, if version mismatch is detected for an in-progress run, end the run gracefully rather than silently mixing generation styles.

**Warning signs:**
- Visible "seams" at chunk boundaries after deploying a generation change.
- Players report hitting mines on cells that look safe (adjacent mine count mismatch between old-revealed and new-generated chunks).
- `_removedMines` set is non-empty after load but newly generated chunks don't honor those positions.

**Phase to address:** Phase improving chunk generation. Must be the first task in that phase, before any generation algorithm changes.

---

### Pitfall 4: Achievement Expansion Silently Drops Progress for Existing Players

**What goes wrong:**
`AchievementsLocalDataSource.getAchievements()` merges saved data by matching `id` strings from `_defaultAchievements`. When new achievements are added to `_defaultAchievements`, existing players who already have saved data load correctly — the new achievements simply start at `progress: 0`. But if an existing achievement's `id` or `targetValue` is changed as part of the expansion (e.g., renaming `'streak_50'` or bumping its `targetValue` from 25 to 50), the merge logic finds the old saved progress (e.g., progress=20, targetValue=25, isUnlocked=true) but the new `_defaultAchievements` entry has `targetValue=50`. The achievement silently shows as locked again.

**Why it happens:**
The merge in `getAchievements()` only copies `progress`, `isUnlocked`, and `unlockedAt` from save data — it uses the `_defaultAchievements` entry's `targetValue` as the source of truth. If `targetValue` changes, an already-unlocked achievement gets its unlock invalidated on next load (because `progress < new targetValue` is rechecked on every `updateProgress` call).

Also: `unlockAchievement` sets `unlockedAt: DateTime.now()` — so even calling it again on an already-unlocked achievement resets the unlock timestamp. If achievement check logic runs on every run end, this is called repeatedly.

**How to avoid:**
- Never change an existing achievement's `id` or reduce its `targetValue`. IDs are stable keys — treat them as database primary keys.
- If an achievement needs reworking, deprecate it (keep the old entry, add a new one with a new ID).
- The `updateProgress` method sets `isUnlocked: progress >= targetValue` — add a guard: if `isUnlocked` is already `true`, skip re-evaluating unlock status.
- Before adding new achievements, write a migration test: create a save with old achievements all unlocked, upgrade to new `_defaultAchievements`, load, verify old achievements remain unlocked and new ones start at zero progress.

**Warning signs:**
- QA reports "I already unlocked X but it shows locked after update."
- `unlockedAt` timestamps are always today's date even for achievements unlocked months ago.
- The achievement screen shows progress reset for long-time players after an update.

**Phase to address:** Phase expanding achievements. Data migration verification must be part of that phase's definition of done.

---

### Pitfall 5: Power-Up State Machine Fix Hardens One Transition But Leaves Others Open

**What goes wrong:**
The Scanner → Heal crash exists because the power-up state has no explicit `PowerUpState` enum — it's inferred from which power-up is "active" in the inventory. Fixing only the Scanner → Heal case (adding a guard in `_onActivatePowerUp`) leaves the other invalid transitions unguarded: Scanner → Magnet, Heal → Scanner, etc. The next bug report after release will be a different combination.

**Why it happens:**
Without an explicit state machine, each handler is fixed reactively when a user finds a crash. Developers add `if (activePowerUp == scanner) return` in the Heal handler, then ship. But there are N power-up types × N power-up types = N² possible interaction pairs, and each pair needs a guard.

**How to avoid:**
- Before writing any fix code, document the complete power-up state machine: `idle → activating(type) → targeting → used → idle`. Draw it out explicitly.
- Add a `PowerUpPhase` enum to `GameState` (or the BLoC-internal state) with values `idle`, `activating`, `targeting`. Every power-up activation handler starts with: `if (state.powerUpPhase != PowerUpPhase.idle) return` — this covers ALL invalid transitions in one guard.
- Replace the per-handler guards with a single state machine assertion.
- Write one test per power-up type covering: valid sequence, and all "interrupt mid-activation" scenarios.

**Warning signs:**
- The fix PR only adds a guard in one handler file.
- No test covers "activate power-up A, then activate power-up B before completing A."
- Code review shows `if (activePowerUp == X) return` appearing in multiple handlers independently.

**Phase to address:** Phase fixing the multi-boost interaction error. The state machine documentation must be written before the code fix.

---

### Pitfall 6: Skin Contrast Fix Changes Colors for Already-Unlocked Skins Mid-Season

**What goes wrong:**
Adjusting skin color palettes in `cell_skin.dart` for better WCAG contrast changes the visual appearance of skins players have already bought or unlocked. A player who purchased "Volcanic" because they liked its specific red tones may be frustrated when the red becomes a different shade post-update. Worse, if the magnet-boost overlay color is hardcoded in `cell_widget.dart` separately from the skin definition, updating the skin definition does not fix the magnet visibility — the fix is in the wrong place.

**Why it happens:**
Skin colors live in one file (`cell_skin.dart`) but power-up overlay colors (magnet targeting highlight) may be rendered directly in `cell_widget.dart` with hardcoded values, not derived from the skin. Developers fix the skin file but miss the widget rendering logic.

**How to avoid:**
- Before making any color change, audit `cell_widget.dart` (and any other cell rendering widget) for hardcoded color values that are not read from the `CellSkin` entity. The magnet visibility fix must go in the rendering layer, not just the skin definition.
- For contrast fixes: prefer adjusting lightness/saturation rather than hue. Changing hue is a "different color" to users; changing lightness while keeping hue preserves character.
- Add a contrast-ratio validation utility (can be a Dart test) that asserts all skin color pairs meet the minimum ratio. Run it as part of CI to prevent regressions when new skins are added.
- Do not change colors for skins flagged as "premium purchased" without player opt-in communication (store changelog entry is sufficient).

**Warning signs:**
- The magnet visibility bug is still present after updating `cell_skin.dart`.
- QA confirms color changed but contrast ratio was not measured.
- No automated test catches future palette regressions.

**Phase to address:** Phase fixing skin contrast. Audit rendering code before touching skin definitions.

---

## Technical Debt Patterns

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Fixing only the known Scanner → Heal crash path | Closes one bug fast | Next power-up combo crashes; N² combinations remain | Never — fix the state machine |
| Adding new achievements by appending to `_defaultAchievements` without migration test | Fast to add | Silent progress loss on upgrade if IDs drift | Acceptable only with migration test in the same PR |
| Patching `_isCellReachable` without distinguishing user-click vs. cascade | Stops obvious exploit | Breaks cascade reveal; confusing UX regressions | Never — distinguish the two paths explicitly |
| Changing procedural generation without a `generatorVersion` guard | Cleaner map immediately | Corrupted in-progress saves on update | Never for breaking changes; OK for purely visual tweaks that don't affect mine positions |
| Hardcoding contrast color overrides per-widget | Quick visual fix | Diverges from skin definition; skin system becomes inconsistent | Only as temporary workaround with a tracked follow-up |
| Unpinned Firebase SDK versions (`any`) | Always gets latest features | Build breaks silently on CI after Firebase release | Never in production — pin before any release build |

---

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| Hive + Freezed achievement saves | Changing a Freezed field name or type causes silent deserialization failure — `fromJson` returns `null`, `catch (_)` falls through to `_defaultAchievements`, wiping user progress | Always test deserialization of old JSON against new schema before merging a Freezed model change |
| Hive + daily challenge keys | Using `_todayKey` (a date string) as a key means Hive box grows one entry per day indefinitely — no pruning | Add a cleanup method that removes keys older than 90 days; run it on app start |
| RevenueCat + challenge reward coins | If RevenueCat keys remain placeholder (`YOUR_REVENUECAT_IOS_KEY`), purchase flows fail silently; challenge coin rewards (100 coins on completion) still trigger but cannot be spent on premium skins | Configure real keys in CI before any release; add an assertion in debug mode that keys are not placeholder values |
| Firebase Crashlytics + power-up crash | The multi-boost crash produces an error overlay but may not reach Crashlytics if the error is caught at the BLoC level and only emitted as a `GameStatus.error` state | Ensure unhandled errors in power-up handlers call `FirebaseCrashlytics.instance.recordError` before emitting error state |
| Static `_removedMines` set in `GameEngine` | Static state persists for the app lifetime; if two game instances were ever created (e.g., in tests), they share the same removed mines set, causing test interference | Always call `GameEngine.setRemovedMinePositions([])` in test `setUp`; never rely on static state in tests |

---

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Cascade reveal with no cell cap in Zone 1 (12% mine density) | Frame drops, ANR on low-end devices during large open-area reveals | Cap cascade at 150 cells per action; batch BLoC emissions; consider Dart isolate for >100-cell cascades | Any Zone 1 area with 4+ contiguous empty chunks (~256+ cells) |
| 40-chunk memory threshold for pruning | Extended play sessions (30+ min) can hold 40 chunks × 64 cells × overhead in memory; noticeable on 2GB RAM devices | Lower threshold to 20–25; implement LRU eviction based on chunk access time | After ~15 minutes of continuous exploration, especially on mid-range Android |
| Full board widget rebuild on every BLoC emission | Jank during rapid reveals or flag toggles; `game_board.dart` rebuilds 100+ cells | Add `RepaintBoundary` around cell clusters; use `BlocSelector` to rebuild only changed cells | Noticeable when >5 cells are revealed per event (cascade) |
| Achievement progress check running on every run-end for all achievements | O(N) achievement scan per run; acceptable at 15 achievements, noticeable at 50+ | Use an event-driven approach: only evaluate achievements whose trigger conditions changed in that run | At ~50+ achievements with complex conditions |

---

## Security Mistakes

| Mistake | Risk | Prevention |
|---------|------|------------|
| Flag counter exploit creates inflated leaderboard entries that cannot be identified retroactively | Leaderboard credibility permanently damaged before fix; no way to audit v1 entries | Add a `version: 2` field to leaderboard entry JSON now; v1 entries can be flagged as suspect if `correctFlags > minesInZone` |
| Static `_removedMines` in `GameEngine` exposed via `removedMinePositions` getter | Mine positions could theoretically be read from memory during active session | Never expose `_removedMines` to analytics, leaderboard, or any serialized output visible in logs |
| RevenueCat placeholder API keys committed to repo | App Store rejection; inability to process subscriptions; if real keys are later added without rotating, they may be leaked via git history | Use `dart-define` or CI secrets injection; add a pre-commit hook that rejects commits containing `YOUR_REVENUECAT` strings |
| Challenge completion validated only client-side | Any player with root access or memory editor can set `player.correctFlags` directly | For leaderboard submissions, add a server-side sanity check via Firebase Function: reject entries where `correctFlags > max_mines_possible_for_zone` |

---

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Cell opening silently rejected (no feedback) when player taps unreachable cell | Player thinks the game is frozen or unresponsive | Show a brief shake animation or tooltip: "Expand from your current area" when a cell is blocked by the reachability check |
| Biome-cleared popup appears for Zone 0 (Grasslands) on the first zone transition | Anticlimactic; grasslands are the starting point, not an achievement | Only show the biome-cleared popup for zones 2+ (Dustlands onward); grassland clearing is implicit |
| Scanner power-up auto-flags mines — those flags increment `correctFlags` | After the exploit fix, Scanner-placed flags should count toward `correctFlags` challenges; if the deduplication set doesn't include Scanner-flagged cells, Scanner becomes free challenge progress | Treat Scanner-flagged cells the same as manually-flagged cells in the deduplication set |
| Skin contrast fix changes colors without changelogs | Players who preferred the old look feel surprised; premium purchasers may feel cheated | Add a "What's New" note in the update changelog: "Improved color contrast on X, Y, Z skins for better visibility" |
| Achievement unlock notifications fire for achievements that were already unlocked before the expansion | Players get "Achievement unlocked" toasts for achievements they completed weeks ago | Guard `unlockAchievement` with `if (achievement.isUnlocked) return` before emitting any notification |

---

## "Looks Done But Isn't" Checklist

- [ ] **Flag exploit fix:** Verify the `Set<String>` deduplication also covers Scanner-auto-flagged cells, not just manual flags — test the Scanner power-up path.
- [ ] **Reachability enforcement:** Verify cascade reveals are *exempt* from `_isCellReachable` — open an empty Zone 1 cell and confirm flood-fill still propagates beyond 5 cells from spawn.
- [ ] **Chunk generation improvement:** Verify that in-progress saves loaded after the algorithm change do not produce mine-count mismatches at chunk boundaries — run the game, save mid-Zone-2, update the app, reload, open adjacent unexplored cells.
- [ ] **Achievement expansion:** Verify existing unlocked achievements remain unlocked after adding 15+ new achievements — simulate an existing player save in test.
- [ ] **Power-up state machine fix:** Verify all 7 power-up types × 7 interrupt scenarios are covered — not just Scanner → Heal.
- [ ] **Skin contrast fix:** Verify the magnet-boost overlay color in `cell_widget.dart` is updated, not just the `cell_skin.dart` palette — the rendering layer is where the magnet visibility bug actually lives.
- [ ] **Biome-cleared popup:** Verify the popup does not fire mid-game for already-cleared zones on app resume (state is not reset on save load).

---

## Recovery Strategies

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Corrupted leaderboard from flag exploit | MEDIUM | Add `version` field to new entries; filter display of v1 entries with suspicious scores; no retroactive fix possible for old data |
| In-progress saves broken by generation change | LOW | Detect version mismatch on load; show "Your saved run used an older map version and cannot be continued" dialog; offer fresh start with coins compensation |
| Achievement progress wiped by ID/targetValue change | HIGH | Cannot recover progress for shipped builds; must ship a hotfix that re-reads `isUnlocked` from save before applying new `targetValue`; user communication required |
| Power-up error overlay makes game unplayable | MEDIUM | Users can force-quit and lose run progress; fix must ship as hotfix; add state recovery: on next launch after crash, if save is in `activating` power-up phase, reset phase to `idle` |
| Skin color change user backlash | LOW | Changelogs + opt-in "classic palette" option in settings (long-term); short-term: revert the hue changes, keep only the lightness/contrast adjustments |

---

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Exploit fix creates new exploit (all 5 challenge types) | Flag exploit fix phase | Run exploit test for each `DailyChallengeType`; leaderboard smoke test |
| Cascade breaks when reachability is enforced | Cell opening distance phase | Manual test: tap empty cell near spawn, verify cascade propagates beyond 5-cell radius |
| Generation change breaks in-progress saves | Chunk generation improvement phase | Save mid-run, apply generation change, reload — no mine-count mismatches |
| Achievement expansion drops progress for existing players | Achievement expansion phase | Migration test with full save of all unlocked achievements before adding new ones |
| Power-up fix only patches one transition | Multi-boost fix phase | Full state machine test coverage before PR merge |
| Skin fix misses the rendering layer | Skin contrast fix phase | Visual QA: activate magnet in red zone with each affected skin — confirm visibility |
| Achievement unlock fires for already-unlocked achievements | Achievement expansion phase | Simulate upgrade: load existing save, verify no spurious unlock toasts |

---

## Sources

- Direct codebase audit: `lib/features/game/domain/engine/game_engine.dart`, `lib/features/game/presentation/bloc/game_bloc.dart`, `lib/features/achievements/data/datasources/achievements_local_datasource.dart`, `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart`
- `.planning/codebase/CONCERNS.md` — Fragile areas, critical bugs, and test coverage gaps (2026-03-24)
- `.planning/PROJECT.md` — Active requirements and constraints (2026-03-24)
- Known issue: `_defaultAchievements` merge logic in `getAchievements()` (observed pattern in source, not external reference)
- Known issue: static `GameEngine._removedMines` shared state (observed in source)

---
*Pitfalls research for: MineCrawler — minesweeper/exploration mobile game, bug-fix and polish milestone*
*Researched: 2026-03-24*
