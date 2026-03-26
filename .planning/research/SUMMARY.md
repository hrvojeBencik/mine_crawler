# Project Research Summary

**Project:** MineCrawler v1.2.0 — Engagement & Game Feel
**Domain:** Mobile minesweeper-exploration puzzle game — engagement and retention milestone
**Researched:** 2026-03-26
**Confidence:** HIGH

## Executive Summary

MineCrawler v1.2.0 is an engagement-focused milestone adding sensory feedback, retention mechanics, and social sharing to a polished v1.1.0 base. The critical finding: **most features are 80-90% built**. ShareCard, ShareImageService, AdService rewarded ads, TutorialOverlay, StreakReward entity, and SoundService framework all exist in the codebase. The milestone is primarily an assembly and wiring job.

**Zero new pub.dev dependencies required.** Every feature is achievable with the existing stack (Flutter + BLoC + audioplayers 6.6.0 + flutter_animate 4.5.2 + share_plus + google_mobile_ads).

The single external dependency is **audio asset files** — 21 SFX + 6 biome ambient tracks. The `assets/audio/` directory is empty. All code scaffolding is done; sourcing/generating audio files is the critical path.

Sequential cell reveal animation is the only HIGH-complexity item. All others are MEDIUM or LOW, primarily wiring existing components together.

---

## Key Findings

### Recommended Stack

No changes. Zero new packages. Existing stack covers all seven features:

- **audioplayers 6.6.0** — Use `AudioPool.createFromAsset()` for SFX (eliminates first-play latency, enables overlapping cascade sounds). Dual `AudioPlayer` instances for ambient crossfade.
- **flutter_animate 4.5.2** — Cascade combo badge animations, streak reward activation.
- **share_plus 10.1.4** — Share card wiring (ShareCard + ShareImageService already complete).
- **google_mobile_ads 7.0.0** — Rewarded ad undo already fully wired.
- **Custom spotlight overlay** (~120 lines) preferred over `spotlight` package for interactive tutorial.

Packages explicitly ruled out: `spotlight` (no community traction), `confetti` (existing particle system), any new audio package.

### Expected Features

**Table Stakes (users expect these in 2026):**
- Audible SFX for core actions (MEDIUM — framework done, needs 21 audio files + wiring)
- Biome ambient music (MEDIUM — crossfade code done, needs 6 audio files)
- Combo/cascade visual feedback (MEDIUM — cascade data available, needs HUD widget)
- Share-your-run card (LOW — ShareCard + ShareImageService fully built, needs button wiring)
- Interactive first-run tutorial (MEDIUM — TutorialOverlay exists with 7 IDs, replace OnboardingPage)
- Rewarded ad for second chance (LOW — ALL pieces complete, needs UX copy polish)
- Daily streak reward payoff (MEDIUM — popup + datasource exist, needs BLoC + game integration)

**Differentiators (competitive advantage):**
- Escalating cascade combo counter (floating "+8 CASCADE" with tier-based visual escalation)
- Sequential cell reveal animation (wave-style stagger from origin, HIGH complexity)
- Biome-specific ambient audio (most minesweeper games have single track or none)
- Streak reward bonuses that visibly activate ("SHIELD ACTIVE" banner at run start)

**Anti-features (avoid):**
- Multiple rewarded ads per run — kills tension, already guarded with `canContinue: false`
- Full combo score multiplier — breaks score balance on low-density grasslands
- Animated transitions between every biome zone — frame budget risk on mid-range devices

### Architecture Approach

All features integrate within existing Clean Architecture + BLoC:

1. **Cascade combo** — Add `lastCascadeSize` to `GameState` (Freezed). Widget-layer `CascadeComboOverlay` reads via `BlocSelector`. Animation driven by local `AnimationController`, NOT by emitting one state per cell.
2. **Audio system** — Wire `AudioPool` instances into existing `SoundService.play()` switch. Zero BLoC changes.
3. **Streak rewards** — New `StreakRewardsCubit` + repository. GameBloc checks claimed rewards at run start. BlocListener triggers popup.
4. **Share card** — Wire `ShareImageService.shareWidget(ShareCard(...))` into RunOverSheet share button.
5. **Rewarded ad** — Already complete. Board snapshot (`preMineBoard`) needed for proper undo restore.
6. **Tutorial** — Delete OnboardingPage, route splash directly to dashboard, trigger TutorialOverlay on first game start.

### Critical Pitfalls

1. **BLoC cannot drive cascade animation timing** — `Future.delayed` + `emit` causes crashes under rapid input. Animation must live entirely in widget layer.
2. **`comboCount` must go in `PlayerState` for save compatibility** — Only `PlayerState` is serialized. New fields need `?? default` in `loadGame`.
3. **AudioPlayers 6 requires SFX pool** — Single `AudioPlayer` for rapid SFX (50-cell cascade) produces interrupted audio.
4. **Off-screen share card rendering needs pre-loaded fonts** — Google Fonts must load before `ShareImageService._renderWidgetToImage`.
5. **Rewarded ad has 4 outcome paths** — Only 1 grants undo. Missing error/dismiss handlers leaves BLoC in liminal state.
6. **Every new `PlayerState` field needs `?? default` in `loadGame`** — Missing it causes silent save deletion.

---

## Implications for Roadmap

### Recommended Build Order (dependency-driven):

1. **Audio System** — Zero BLoC changes, unblocks sensory feedback for all other features. Cascade counter and streak rewards feel hollow without sound.
2. **Cascade Combo Counter** — Standalone HUD widget, high visibility payoff. Depends on audio for full feel.
3. **Streak Rewards BLoC + Game Integration** — New Cubit, injection at game start. Parallel-safe with combo work.
4. **Share Card + Rewarded Ad UX Polish** — Both are minimal wiring tasks, batch them.
5. **Interactive Tutorial** — Replace OnboardingPage, independent of all other features.
6. **Sequential Cell Reveal Animation** — Highest complexity. Can defer to v1.2.x if combo counter alone feels sufficient.

### Critical Path

Audio file acquisition/generation is the only external dependency that could block a phase. All code can be written before files arrive, but testing requires them.

### Phase Research Flags

- All phases follow established patterns — no phase requires deep research
- Audio asset pipeline (JSFXR for SFX, Suno/licensed loops for ambient) is a production question, not a code question
- Streak reward 14-day skin unlock needs verification: does the "Retro" skin already exist in `SkinsLocalDataSource`?

---

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | No new dependencies; all APIs verified in existing packages |
| Features | HIGH | Direct codebase inspection of all 7 feature areas; existing code state confirmed |
| Architecture | HIGH | Integration points mapped with file-level specificity |
| Pitfalls | HIGH | All derived from direct codebase analysis + known Flutter BLoC async patterns |

**Overall confidence:** HIGH

---

*Research completed: 2026-03-26*
*Ready for roadmap: yes*
