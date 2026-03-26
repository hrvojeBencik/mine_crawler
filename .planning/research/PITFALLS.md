# Pitfalls Research

**Domain:** Minesweeper/exploration mobile game — v1.2.0 Engagement & Game Feel milestone
**Researched:** 2026-03-26
**Confidence:** HIGH (direct codebase analysis of 800+ line GameBloc, SoundService, AdService, ShareImageService, and GameSaveDataSource; augmented with targeted web research on Flutter BLoC async emit, audioplayers 6, AdMob rewarded ads, and off-screen widget rendering)

---

## Critical Pitfalls

### Pitfall 1: Cascade Animation Deadlocks the BLoC — Async Reveal Timing vs. Synchronous State

**What goes wrong:**
The flood-fill (`GameEngine.revealCell`) already computes all revealed cells synchronously and returns a `List<Cell>`. Adding sequential reveal animation means the BLoC must display cells one at a time — but `flutter_bloc` event handlers run to completion before the next event is processed. If you attempt to `await Future.delayed` or use a `Stream`-based reveal ticker inside a single BLoC event handler, two failure modes appear:

1. Emitting multiple states inside one `async` handler causes only the last state to rebuild the widget tree when events are queued rapidly — a player who taps during a cascade only sees the final state, not the animation.
2. If an animation coroutine calls `emit()` after the handler has "completed normally" (because a downstream `add()` or `close()` was called), BLoC throws `BadStateException: emit was called after an event handler completed normally`.

**Why it happens:**
Developers treat the BLoC as an animation scheduler. The temptation is to loop over `revealedCells` with `await Future.delayed(50ms)` and emit one cell per iteration. This works in isolation but breaks when the user taps again mid-cascade, the BLoC is closed on navigation, or a timer fires (`_mineHitTimer`) mid-animation.

**How to avoid:**
Keep BLoC state changes atomic. The BLoC emits the full `List<Cell>` as `pendingRevealCells` in one synchronous emit. A dedicated widget-layer animation controller (using `AnimationController` + `TickerProviderStateMixin` in `GameBoard`) reads `pendingRevealCells` from state and drives the staggered display. The BLoC is never responsible for timing — it only provides data. Clear `pendingRevealCells` to null after the animation completes via a `ClearCascadeAnimation` event.

**Warning signs:**
- `Future.delayed` or `Stream.periodic` inside a BLoC event handler alongside `emit()`.
- `emit was called after an event handler completed normally` crashes in release builds.
- Rapid tapping during cascade reveals causes the combo counter to get stuck at an intermediate value.

**Phase to address:** Cascade combo counter + sequential reveal animation phase. Define the BLoC/widget boundary for animation ownership before writing any code.

---

### Pitfall 2: Combo Counter Double-Counts During Chord Reveals and Breaks Achievement Streak Tracking

**What goes wrong:**
The combo counter logic must count cells in the cascade, but both `_onRevealCell` and `_onChordReveal` call `_emitSafeReveal`, which already fires a single `GameSound.cascadeReveal` for any multi-cell reveal. If the combo counter is incremented by `revealedCells.length` for every call to `_emitSafeReveal`, a chord reveal that exposes 10 cells in a biome where the streak is already 30 adds 10 to the combo, but also independently increments `newPlayer.streak` by 10 in `GameEngine`. The UI shows "combo x10" AND the streak counter jumps by 10 simultaneously — they display different numbers if the UI interprets them separately.

Worse, if combo counter state is added to `GameState` but not included in the Hive save schema (`saveGame` / `loadGame` in `GameSaveDataSource`), a player who saves mid-cascade-combo loses their combo on app resume. This is minor for a combo counter but critical if combo milestones unlock achievement progress — the achievement will have been credited but the combo counter resets, producing an inconsistency.

**Why it happens:**
`PlayerState` (Freezed, persisted in save) tracks `streak` and `longestStreak`. A new `comboCount` field added to `GameState` (not `PlayerState`) will not be persisted. Developers miss that `GameState` != `PlayerState` — only `PlayerState` goes into the save file.

**How to avoid:**
Add `comboCount` and `comboMultiplier` to `PlayerState` (not just `GameState`), so they are automatically persisted in `saveGame`. Update the save serialization/deserialization in `GameSaveDataSource` to include `comboCount` with a `?? 0` fallback for old saves. Test: save at combo x5, force-quit, resume — combo must be x5 not x0.

**Warning signs:**
- `comboCount` field in `GameState` but absent from `saveGame` serialization map.
- Achievements tracking "max combo in run" grant progress but reset to 0 on resume.
- `_emitSafeReveal` increments combo and `GameEngine.revealCell` increments `streak` independently, with both rendering in HUD.

**Phase to address:** Cascade combo counter phase. Review `PlayerState` vs `GameState` boundary immediately before implementing — anything that should survive save/load lives in `PlayerState`.

---

### Pitfall 3: AudioPlayers 6.x Asset Loading Fails Silently — All SFX Remain Haptic-Only

**What goes wrong:**
`SoundService.play()` currently maps every `GameSound` enum value to a haptic pattern only — there are no `AudioPlayer.play(AssetSource(...))` calls for SFX. When adding audio files, developers must both (a) declare asset paths in `pubspec.yaml` under `flutter.assets` and (b) create `AudioPlayer` instances for SFX. AudioPlayers 6 uses a `pool`-style approach for short SFX — each `AudioPlayer` can only play one sound at a time. If a single `AudioPlayer` instance is reused for rapid SFX (e.g., 50-cell cascade firing `cellReveal` 50 times), earlier sounds are interrupted by later ones, producing stuttering.

Additionally, `AssetSource('audio/sfx_reveal.mp3')` will throw `PlatformException` if the file is not listed in `pubspec.yaml.flutter.assets`, but the exception is caught by the existing `try/catch (_)` in `playBiomeAmbient` and similar patterns — the failure is invisible. The app shows no error; audio simply never plays.

**Why it happens:**
The codebase has a well-structured `SoundService` with all enum values mapped, but the current implementation only triggers haptic feedback. Audio files do not exist yet (confirmed by PROJECT.md). The `try/catch (_) { }` pattern that was correct for the ambient player (graceful degradation for missing ambient tracks) becomes a trap for SFX because it swallows `MissingAssetException` during development.

**How to avoid:**
- Add all audio asset paths to `pubspec.yaml` first, even as empty placeholder files, to surface asset declaration errors at build time.
- Use a pool of 4-8 `AudioPlayer` instances for SFX (pre-initialized) and round-robin assign them for rapid playback. AudioPlayers 6 does not have a built-in pool — implement one with `List<AudioPlayer>`.
- In `DEBUG` mode, replace `catch (_) {}` with `catch (e) { debugPrint('SFX failed: $e'); }` so missing asset errors appear in the console during development. Restore silent failure only in release.
- Verify each sound type works in isolation before wiring combo escalation.

**Warning signs:**
- `flutter.assets` section in `pubspec.yaml` has no `audio/` entries after "audio added."
- All `AudioPlayer` calls are inside the ambient player's `try/catch` block — SFX errors are invisible.
- Device produces haptics but no audio during gameplay.

**Phase to address:** Complete audio system phase. Asset declaration must be the first commit in that phase; integration test each SFX before adding combo escalation.

---

### Pitfall 4: Ambient Music Crossfade Leaves Dangling AudioPlayer After Zone Transition

**What goes wrong:**
`SoundService.playBiomeAmbient` stops the current track and starts a new one but does not crossfade — it sets volume to 0, stops, then plays the new track. This creates an audible gap. If a developer adds a crossfade by creating a second `AudioPlayer` for the incoming track while the first fades out, and the zone transition fires again before the fade completes (rapid zone-to-zone movement in high-speed runs), the service accumulates multiple in-flight `AudioPlayer` instances. Each holds a platform media session on Android. After enough zone transitions, the Android MediaPlayer pool is exhausted and audio stops entirely.

This does not require extreme play — any run that reaches Zone 3 in under 2 minutes (achievable, and there is a hidden achievement for it) will trigger 2 zone transitions in rapid succession.

**Why it happens:**
AudioPlayers 6 `AudioPlayer` instances are not free. Each allocates a platform resource. A crossfade naively creates one per transition. Without explicit cancellation of an in-progress fade when a new transition starts, they pile up.

**How to avoid:**
Maintain exactly two `AudioPlayer` instances for ambient: `_ambientA` and `_ambientB`. Alternate between them on each zone transition (ping-pong). When starting a new transition, immediately cancel any in-progress volume tween on the outgoing player and begin the new crossfade. Use a single `Timer` for fade steps — cancel it if a new transition fires before it completes. Call `dispose()` only in the service's own `dispose()` method, never mid-crossfade.

**Warning signs:**
- Zone transition sound fires 3+ times in a single run and audio stops playing.
- `_ambientPlayer` is created inside `playBiomeAmbient` instead of initialized once in the service constructor.
- Logs show `MediaPlayer error (1, -1004)` on Android (resource exhaustion).

**Phase to address:** Complete audio system phase. Test by scripting rapid zone transitions (cheat command or unit test) before releasing the crossfade implementation.

---

### Pitfall 5: Rewarded Ad Undo Logic Grants Reward Before Ad Completion and Is Not Cancellable

**What goes wrong:**
The existing `AdService.loadRewardedAd` correctly gates `onRewarded` on `onUserEarnedReward`. But integrating "undo mine tap" introduces a new pattern: the BLoC must hold the game in a liminal state (mine hit, player technically still alive, overlay shown) while the ad plays. If the ad fails to show (`onAdFailedToShowFullScreenContent`), the BLoC must clean up the liminal state. If the user dismisses the overlay before the ad loads, the BLoC must not apply the undo. There are four possible outcomes (rewarded / not rewarded / ad failed / user dismissed), and missing any path leaves the game in an inconsistent state.

Specifically: `RewardedAd` can only be shown once. If the developer caches a `RewardedAd` loaded at game start (to reduce latency), and the user triggers undo, the cached ad is shown. But if the run ends for a different reason before the ad loads (zone transition, app backgrounded, daily challenge completed), the cached ad is never shown and is never disposed — leaking memory and a platform media resource.

**Why it happens:**
`loadRewardedAd` in `AdService` loads and shows in one call (no caching). Adding pre-loading for lower latency introduces a lifecycle mismatch: the ad is loaded at `StartRun` but may outlive the run. The existing architecture does not have a "cancel pending rewarded ad" code path.

**How to avoid:**
- Pre-load the rewarded ad at run start but track it as `_pendingRewardedAd` with explicit disposal in `AdService.onRunCompleted`, `onRunAborted`, and `dispose()`.
- Model the undo flow as a BLoC event sequence with explicit states: `showingRewardedAd` → `undoApplied` or `undoDeclined`. The overlay is only dismissed after one of these states is reached.
- Add `onFailed` as a mandatory callback (already present in current `loadRewardedAd`) — wire it to `undoDeclined` so the game resumes normally on ad failure.
- Never grant the undo before `onUserEarnedReward` fires. The board state (mine hit) must not be reverted until the reward callback confirms.

**Warning signs:**
- `_pendingRewardedAd` is never disposed in `AdService.dispose()`.
- `ContinuePlaying` BLoC event is dispatched from the ad load callback instead of from `onUserEarnedReward`.
- The "undo" button is tappable during ad load delay, allowing multiple ad loads from the same mine hit.

**Phase to address:** Rewarded ads for undo phase. Model the four outcome states explicitly in a design note before writing any BLoC code.

---

### Pitfall 6: Share Card Off-Screen Render Produces Blank Image — Google Fonts and Custom Widgets Not Available

**What goes wrong:**
`ShareImageService._renderWidgetToImage` creates a detached render pipeline (not in the widget tree). This works for simple `Container`/`Text` widgets with system fonts. However:

1. `google_fonts` fonts must be loaded — they are fetched from the network or cache on first use. In a detached render tree, the font loading future has not completed, so text renders with the fallback font or renders as boxes.
2. Any widget that uses `Theme.of(context)` or `MediaQuery.of(context)` will throw `No MediaQuery widget found` because the detached tree is not wrapped in a full `MaterialApp`.
3. `RepaintBoundary.toImage()` can return a blank image if the paint pipeline is not flushed in the correct order — `flushLayout()` must precede `flushCompositingBits()` must precede `flushPaint()`. Skipping steps or running them out of order produces an all-white PNG.

The `ShareImageService` wraps in `Directionality` and `MediaQuery` — which is correct for basic cases. But if the share card widget uses `Theme`, `DefaultTextStyle`, or any inherited widget not in that chain, it will silently fall back to defaults, producing a visually broken card that shares successfully (the file is valid PNG, just wrong).

**Why it happens:**
Developers test the share card by looking at the PNG file and seeing it "worked" — dimensions are correct, some elements render. They miss that fonts are wrong, icons are missing glyphs, or colors are from the wrong theme. The test is visual, not automated.

**How to avoid:**
- Pre-load all `google_fonts` before the share action: call `GoogleFonts.pendingFonts()` or use `google_fonts` with local asset bundling (`pubspec.yaml` assets) rather than network loading.
- Wrap the share card widget in the full theme stack: `Theme(data: AppTheme.dark, child: DefaultTextStyle(..., child: shareCard))` inside `shareWidget`.
- After `flushPaint()`, verify `repaintBoundary.debugNeedsPaint == false` before calling `toImage()`.
- Write an integration test that renders the share card and checks the PNG byte size is above a threshold (a blank white image is ~200 bytes; a real card is tens of KB).

**Warning signs:**
- Share card shows correct layout but system font (not game font) in screenshots.
- Material icons appear as `?` glyphs on iOS simulator.
- The PNG file size is under 1 KB for a 1080x1080 card.

**Phase to address:** Share-your-run card phase. Run the render test on both Android and iOS simulator before wiring up the share sheet.

---

### Pitfall 7: Interactive Tutorial Accepts Game Input During Guided Steps — Player Bypasses Tutorial by Tapping the Board

**What goes wrong:**
`GameOnboardingOverlay` is a `Positioned` widget rendered in the `GamePage` stack. It overlays the board visually but does not consume touch events for the cells beneath it (only the overlay's own `AnimatedButton` is interactive). A player can tap the board through the overlay at any time, revealing cells and even triggering cascades while the tutorial is showing. This undermines a scenario-guided tutorial that says "tap the highlighted cell" — the player can tap anywhere, skip the scenario, and the tutorial state machine gets out of sync.

For the v1.2.0 interactive tutorial (replacing onboarding slides), if the tutorial scripted state involves showing a pre-generated tutorial board, and the player reveals the wrong cell, the tutorial scenario breaks.

**Why it happens:**
The current `GameOnboardingOverlay` is passive — it shows slides over the running game without blocking input. This is intentional for the existing static-slide tutorial. An interactive tutorial that requires specific cell taps must block all non-guided taps. Developers extending the overlay often forget to add an `AbsorbPointer` or `IgnorePointer` wrapper to the board area when the tutorial is active.

**How to avoid:**
- Add a `tutorialActive` boolean to `GameState` (or to the overlay's own state).
- When `tutorialActive == true`, wrap `GameBoard` in `AbsorbPointer(absorbing: true, child: GameBoard())` — this blocks all board input.
- Route cell tap events through a tutorial controller that validates the tap position before forwarding to the BLoC.
- If using a pre-generated tutorial board, do not connect tutorial state to the live `GameBloc` — use a separate `TutorialBloc` or a mock state so the main game save is not affected.

**Warning signs:**
- Tutorial overlay visible but cells light up on tap beneath it.
- `GameBloc` receives `RevealCell` events while `tutorialActive == true`.
- Tutorial completion is stored in `OnboardingLocalDataSource` but the tutorial board state is stored in `GameState` — session crash mid-tutorial leaves a partial game save.

**Phase to address:** Interactive tutorial phase. Define input routing architecture (absorb vs. pass-through) before building tutorial scenarios.

---

### Pitfall 8: New GameState Fields for v1.2 Features Break Save Compatibility for In-Progress Runs

**What goes wrong:**
`GameSaveDataSource.saveGame` serializes a manually constructed JSON map. Adding `comboCount`, `currentStreakRewardTier`, `tutorialStep`, or any other v1.2.0 field to `PlayerState` (Freezed) requires updating both the serialization map in `saveGame` and the deserialization in `loadGame`. If the deserialization does not include `?? defaultValue` fallbacks for every new field, any player who has a v1.1.0 save file (pre-update) will get a `Null check operator used on a null value` crash on load — because the old JSON does not have the new key.

This is distinct from the `SaveIncompatibleException` path, which handles enum-index corruption. A missing-key crash is a plain `TypeError` that falls through to the catch-all `catch (_) { _box.delete(_saveKey); return null; }` — silently deleting the player's in-progress run.

**Why it happens:**
The project already has 30+ fields in the player state serialization map. When adding 2-3 new fields for combo tracking and streak rewards, developers add them to `PlayerState` (Freezed) and update the widget, but forget the save datasource. The CI tests do not simulate loading a v1.1.0 save file against the v1.2.0 deserialization code.

**How to avoid:**
- For every new field in `PlayerState`, add the corresponding deserialization line to `loadGame` with an explicit `?? defaultValue` — never rely on Dart null safety to catch this at compile time (the JSON is `dynamic`).
- Add a save compatibility test: serialize a `PlayerState` with only v1.1.0 fields (omit v1.2.0 fields from the JSON map), call `loadGame`, assert it returns a valid `GameSaveState` with defaults for new fields.
- This test should run in CI before any PR that adds new `PlayerState` fields.

**Warning signs:**
- New `PlayerState` field added in a Freezed class without a corresponding `?? default` in `GameSaveDataSource.loadGame`.
- No test exists that loads a JSON blob missing the new key.
- The `catch (_) { _box.delete(_saveKey); }` handler fires during local testing.

**Phase to address:** Every phase that adds fields to `PlayerState`. Treat save compatibility as a first-class requirement, not a post-implementation concern.

---

### Pitfall 9: Achievement Counters Fire Multiple Times for Combo-Based Achievements

**What goes wrong:**
The existing achievement system uses a forward-only `updateProgress` call: `await _achievementsSource.updateProgress('streak_50', newProgress)`. For cumulative achievements (`reveal_1000_cells`), this works because the number only goes up. For combo-specific achievements like "achieve a 10-cell cascade combo" or "earn a combo multiplier of x5," the check is: `if (state.player.comboCount >= threshold) updateProgress(...)`. If this check runs inside `_emitSafeReveal` (called for every reveal), and a single cascade reveals 50 cells, `updateProgress` will be called 50 times for the same combo event. The achievement progress is forward-only so it does not double-count the unlock — but the Hive write (`_save`) runs 50 times in tight succession, causing contention on the same box key and noticeable jank during large cascades on mid-range devices.

**Why it happens:**
`_emitSafeReveal` is the correct hook for detecting cascade events, but it processes the whole cascade as one batch — it should not call achievement updates inside the cascade's cell loop. The pattern `for (cell in revealedCells) { checkAchievements(cell); }` calls Hive writes in a tight loop.

**How to avoid:**
- Call combo-related achievement updates exactly once per cascade event, not per cell. The correct location is after the cascade completes: `if (revealedCells.length >= threshold) await _achievementsSource.updateProgress(...)`.
- For achievements based on a run-end snapshot (max combo in run), record the max combo in `PlayerState.longestCombo` and evaluate at `_recordRunEnd` — not during gameplay.
- The existing `_achievementsSource.updateProgress` already does a Hive `get` + `put` on every call. Batch multiple achievement updates using a `List<(String id, double progress)>` parameter and a single `_save()` call at the end.

**Warning signs:**
- Achievement update calls inside a `for (final cell in revealedCells)` loop.
- Noticeable frame drop during large cascades on Android (Hive contention in tight loop).
- Crashlytics shows `HiveError: Box is already being accessed` during cascade events.

**Phase to address:** Cascade combo counter phase. Audit all achievement update call sites in `_emitSafeReveal` before adding combo achievements.

---

## Technical Debt Patterns

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Driving sequential cell reveal from BLoC via `await Future.delayed` + `emit` | Quick animation prototype | BLoC becomes an animation scheduler; breaks under rapid input and close() calls | Never — keep animation in the widget layer |
| Single `AudioPlayer` instance for all SFX | Simple code | Rapid SFX calls interrupt each other; cascades produce no audio | Never — use a pool of 4-8 players |
| `comboCount` in `GameState` only, not `PlayerState` | Avoids save schema changes | Combo resets on app resume; achievements based on combo are inconsistent | Never if combo achievements exist |
| Rendering share card without pre-loading Google Fonts | Works on developer device (fonts cached) | Blank or system-font share cards in production for first-time shares | Never — pre-load fonts or bundle them |
| `AbsorbPointer` only on the tutorial card, not the game board | Tutorial tappable | Board input bypasses tutorial validation | Never for interactive (scenario) tutorials |
| Adding `PlayerState` fields without `?? default` in deserialization | Saves pass linter | Silent save deletion for existing users on app update | Never — always add null fallbacks |
| Calling `_achievementsSource.updateProgress` per-cell inside cascade loop | Correct data | 50+ Hive writes per cascade; jank on mid-range devices | Never — call once per cascade event |

---

## Integration Gotchas

| Integration | Common Mistake | Correct Approach |
|-------------|----------------|------------------|
| AudioPlayers 6 + rapid SFX | Calling `play()` on a single `AudioPlayer` for every cell in a cascade | Pre-initialize 4-8 `AudioPlayer` instances; round-robin assign for overlapping SFX |
| AudioPlayers 6 + ambient crossfade | Creating a new `AudioPlayer` per zone transition | Use two pre-allocated players (ping-pong); cancel in-progress fade before starting new one |
| AdMob RewardedAd + undo flow | Calling `loadRewardedAd` at mine hit (high latency) | Pre-load at `StartRun`; dispose in `onRunCompleted`, `QuitRun`, and `AdService.dispose()` |
| AdMob RewardedAd lifecycle | Showing `canContinue: true` state but ad fails to load | Wire `onFailed` callback to a `UndoDeclined` event that resumes normal game-over flow |
| ShareImageService + Google Fonts | Detached render tree does not wait for font loading | Pre-load fonts via `GoogleFonts.pendingFonts()` or bundle fonts as local assets |
| ShareImageService + MaterialApp widgets | Share card uses `Theme.of(context)` in detached tree | Wrap share card in explicit `Theme(data: ...)` and `DefaultTextStyle` before passing to `shareWidget` |
| Hive + new PlayerState fields | Deserializing old save JSON without fallback for new keys | Always add `playerData['fieldName'] as Type? ?? defaultValue` for every new field |
| BLoC + tutorial overlay | Tutorial overlay visible but `RevealCell` events still dispatched | Wrap `GameBoard` in `AbsorbPointer(absorbing: state.tutorialActive)` |

---

## Performance Traps

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| Hive writes in cascade cell loop (achievement updates) | Frame drop on Zone 1 large-area reveals; Hive contention errors | Call achievement updates once per cascade event, not per cell | Cascades of 20+ cells on mid-range Android (2GB RAM) |
| Animating each cell with its own `AnimationController` | Memory spike; controller leak if widget rebuilt mid-cascade | Drive all cell animations from a single parent `AnimationController` with staggered intervals | Cascades of 50+ cells |
| AudioPlayer pool not pre-warmed | First SFX has 100-300ms latency on Android (MediaPlayer init) | Call `audioPlayer.setSource(AssetSource(...))` at app start for common SFX | First cell reveal of every session |
| Share card render at 2x pixel ratio on high-DPI devices | Render takes 500ms+ on older devices; blocks UI thread | Render off main isolate or cap pixel ratio at 1.5x for sharing | iPhone 14 Pro and newer (3x pixel ratio) |
| Tutorial overlay redraws on every `GameState` emission | Tutorial card rebuilds 60fps during active gameplay even when static | Wrap tutorial overlay in `BlocSelector` that only rebuilds on `tutorialActive` changes | Permanent jank during any tutorial step |

---

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Combo counter resets on mine hit during cascade in progress | Player sees combo x12 then x0 simultaneously — confusing | Only show combo if cascade completed without a mine; clear combo on detonation with a "COMBO BROKEN" flash |
| Audio SFX plays during tutorial overlay (reveals happen off-screen) | Disorienting — sound without visible cause | Mute SFX when `tutorialActive == true`; only play tutorial-specific sounds |
| Rewarded ad shown for "undo" but mine was in hardcore mode (1 HP = instant death) | Player watches full 30s ad and then gets told undo is unavailable in hardcore | Hide undo button entirely in hardcore mode; check `isHardcoreMode` before showing undo option |
| Share card generates while ad interstitial is showing | Share sheet and ad overlay compete for full-screen | Gate share action behind ad completion or show share only from run summary screen (after ads) |
| Interactive tutorial locks the game indefinitely if BLoC emits unexpected state mid-tutorial | Tutorial stuck on "tap this cell" — cell already revealed by cascade | Add a timeout (5s) or a "skip" escape hatch to every tutorial step that expects specific player input |
| Streak reward notification fires but reward (coins) not credited before save | Player sees "+50 coins!" toast, closes app, reopens — coins not there | Await coin credit (`_coinsSource.addCoins(...)`) before emitting the toast state |

---

## "Looks Done But Isn't" Checklist

- [ ] **Cascade animation:** BLoC emits `pendingRevealCells` but does NOT drive timing — verify `Future.delayed` is absent from all BLoC event handlers.
- [ ] **Combo counter persistence:** Confirm `comboCount` is in `PlayerState` and appears in `GameSaveDataSource.saveGame` serialization map with `?? 0` in `loadGame`.
- [ ] **Audio SFX:** Verify `pubspec.yaml` lists all `audio/sfx_*.mp3` paths under `flutter.assets` — build fails (not runtime fails) on missing declarations.
- [ ] **Ambient crossfade:** Trigger 3 rapid zone transitions (via dev mode) — confirm audio continues playing and no `MediaPlayer error` appears in logcat.
- [ ] **Rewarded ad undo:** Simulate ad load failure (`onAdFailedToLoad`) — game must resume normally without the undo being applied.
- [ ] **Rewarded ad undo in hardcore mode:** Confirm undo button is not visible in `isHardcoreMode == true` runs.
- [ ] **Share card fonts:** Share a card on a fresh device (no font cache) — confirm game font (not system fallback) appears in the PNG.
- [ ] **Share card icons:** Confirm Material icons render correctly on iOS (glyph lookup requires explicit font in detached tree).
- [ ] **Tutorial input blocking:** While tutorial overlay is visible, tap board cells directly — confirm `RevealCell` events are NOT dispatched.
- [ ] **Tutorial save isolation:** Confirm tutorial does not write a game save (no `saveGame` call during tutorial flow) — tutorial session must not overwrite an in-progress run.
- [ ] **Achievement combo updates:** Confirm `_achievementsSource.updateProgress` for combo achievements is called once per cascade, not once per cell.
- [ ] **Save compatibility:** Load a v1.1.0 save JSON (omit all v1.2.0 fields) — confirm `loadGame` returns a valid state without throwing.
- [ ] **Streak rewards:** Confirm `_coinsSource.addCoins` is `await`ed before the reward toast state is emitted.

---

## Recovery Strategies

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| BLoC animation deadlock (emit after close) | MEDIUM | Add `if (isClosed) return` guard before every post-delay emit; move all timing to widget layer going forward |
| Save deleted by missing-field deserialization crash | HIGH | Cannot recover deleted save; ship hotfix with `?? default` for all new fields; display "Your saved run could not be loaded" instead of silent deletion |
| Audio player pool exhausted (ambient) | LOW | Call `SoundService.dispose()` + reinitialize on next game start; auto-detected via `MediaPlayer error` in Crashlytics |
| Share card produces wrong font | LOW | Fix font pre-loading; existing shares already sent are unrecoverable — no user impact unless shared publicly |
| Tutorial infinite lock | LOW | Add a "Skip tutorial" button accessible at all times; ensure `tutorialActive` is cleared on `QuitRun` and `RetryRun` |
| Rewarded ad double-loaded from multiple mine hits | LOW | Track a `_rewardedAdPending` boolean in `AdService`; reject `loadRewardedAd` if already pending |
| Achievement updates fire 50x per cascade on slow device | MEDIUM | Batch achievement writes into a single `_save()` call; add debounce to Hive writes for achievement box |

---

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| BLoC driving animation timing | Cascade combo + reveal animation phase | Code review: no `Future.delayed` in BLoC event handlers |
| Combo counter not persisted in PlayerState | Cascade combo phase | Save at combo x5, force-quit, resume — combo is x5 |
| Audio assets missing from pubspec.yaml | Audio system phase (first commit) | `flutter build apk` fails if asset path is wrong |
| Ambient player pool exhaustion on rapid zone transitions | Audio system phase | Dev cheat triggers 5 zone transitions in 10s; audio continues |
| Rewarded ad lifecycle leak | Rewarded ad undo phase | Run profiler during ad show/dismiss cycle; `_pendingRewardedAd` disposed |
| Share card font blank on fresh device | Share card phase | Test on device with cleared cache; PNG byte size check |
| Tutorial board input not blocked | Interactive tutorial phase | Manual test: tap board while tutorial slide is shown |
| New PlayerState fields break old saves | Every phase that adds PlayerState fields | Load v1.1.0 save JSON in deserialization unit test |
| Achievement updates in cell loop | Cascade combo phase | Profile on mid-range Android; no frame drops on 50-cell cascade |
| Streak reward coins not awaited before toast | Streak rewards wiring phase | Force-quit immediately after reward toast; reopen — coins are credited |

---

## Sources

- Direct codebase analysis: `lib/features/game/presentation/bloc/game_bloc.dart` (lines 38-617), `lib/core/services/sound_service.dart`, `lib/core/services/ad_service.dart`, `lib/core/services/share_image_service.dart`, `lib/features/game/data/datasources/game_save_datasource.dart`, `lib/features/achievements/data/datasources/achievements_local_datasource.dart`, `lib/features/game/domain/entities/player_state.dart`
- `.planning/PROJECT.md` — v1.2.0 milestone requirements and constraints (2026-03-26)
- AudioPlayers 6 lifecycle: [Flutter AudioPlayers Error Guide](https://copyprogramming.com/howto/my-app-lost-connection-when-i-try-play-a-sound-using-audioplayers)
- BLoC async emit: [emit after handler completes (felangel/bloc #2961)](https://github.com/felangel/bloc/issues/2961)
- AdMob rewarded ad lifecycle: [Rewarded ads Flutter official docs](https://developers.google.com/admob/flutter/rewarded)
- Off-screen widget rendering: [Capture Flutter Widgets Off Screen](https://gist.github.com/slightfoot/8eeadd8028c373df87f3a47bd4a35e36), [Flutter issue #40064](https://github.com/flutter/flutter/issues/40064)
- Hive schema migration: [Hive migration issue #487](https://github.com/isar/hive/issues/487)

---
*Pitfalls research for: MineCrawler v1.2.0 — cascade combo, audio, rewarded ad undo, share card, interactive tutorial*
*Researched: 2026-03-26*
