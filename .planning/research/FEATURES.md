# Feature Research

**Domain:** Mobile minesweeper-exploration game — v1.2.0 Engagement & Game Feel
**Researched:** 2026-03-26
**Confidence:** HIGH (codebase read directly; industry patterns corroborated by multiple 2025/2026 sources)

---

## Scope

This file covers only the **seven new features** targeted for v1.2.0. It does not re-document
features already shipped in v1.0/v1.1.

Existing infrastructure the new features depend on:

| Asset | File | State |
|-------|------|-------|
| Cascade flood-fill + scoring | `game_engine.dart` | Complete — `cascadeReveal()` returns ordered `List<Cell>`, `cascadeCount * 3` bonus scored |
| SoundService with 21 SFX enums + 6 biome tracks | `sound_service.dart` | Framework complete — no audio files, `play()` currently maps only to haptics |
| Streak counter (in-game HUD, milestone sounds at 5+) | `game_bloc.dart` | Complete |
| StreakReward entity + popup widget + Hive datasource | `streak_rewards/` | Isolated — no BLoC, not wired into game flow |
| ShareCard widget (1080x1080) | `share_card.dart` | Complete — renders score, biome, stats, daily challenge mode |
| ShareImageService | `share_image_service.dart` | Complete — off-tree RepaintBoundary pipeline, shares PNG via share_plus |
| RunOverSheet with rewarded-ad "Continue" button | `run_over_sheet.dart` + `ad_service.dart` | Complete — `loadRewardedAd` wired, `_onContinuePlaying` BLoC handler restores 1 HP, `canContinue: false` after use |
| TutorialOverlay (7 contextual tutorial IDs) | `tutorial_overlay.dart` | Complete — step content, dismiss, `OnboardingLocalDataSource` persistence |
| OnboardingPage (3-slide presentation) | `onboarding_page.dart` | Complete — static icon/text slides, shown once on first launch |
| `game_onboarding_overlay.dart` | presentation/widgets | Exists — triggers TutorialOverlay at in-game events |

---

## Feature Landscape

### Table Stakes (Users Expect These)

Features mobile game players assume exist in 2026. Missing = product feels incomplete or amateur.

| Feature | Why Expected | Complexity | Dependencies on Existing | Notes |
|---------|--------------|------------|--------------------------|-------|
| Audible SFX for core actions | Every game has sound; current build is silent | MEDIUM | SoundService framework complete; enums mapped | Must add 21 audio asset files + wire `audioplayers` calls in `play()`. Haptics already there as fallback |
| Biome ambient music | Atmosphere expected in exploration games; framework already exists | MEDIUM | `playBiomeAmbient()` complete; no MP3 files | Need 6 looping ambient tracks + crossfade wiring into zone-transition events in game BLoC |
| Combo/cascade visual feedback | Players expect visual response when many cells open at once | MEDIUM | `cascadeReveal()` result available in game BLoC | Combo counter widget to float above cell, animate on cascade size. Number + escalating color |
| Share-your-run card | Viral loop is now expected in any mobile game with a score | LOW | ShareCard + ShareImageService fully built | Wiring is missing from RunOverSheet: share button must call `ShareImageService.shareWidget(ShareCard(...))` |
| Interactive first-run tutorial | Passive slides skip rate is very high; interactive teaching is 2025 standard | MEDIUM | TutorialOverlay (7 IDs) + OnboardingLocalDataSource exist | Replace OnboardingPage 3-slide flow with an actual in-game first-tap guided experience. Tutorial IDs 1-7 for contextual moments already defined |
| Rewarded ad for second chance | Standard in every mobile game with a death/run-over state since 2019 | LOW | AdService.loadRewardedAd + _onContinuePlaying + RunOverSheet button ALL complete | Wiring is complete. The only gap: confirm `canContinue` is set to `false` after 1 use (line 980 — confirmed) and clarify UX copy communicating the 1-per-run limit |
| Daily streak reward payoff | Players who log in daily expect tangible, visible rewards | MEDIUM | StreakReward entity + popup widget + datasource complete; BLoC missing | Need: StreakRewardsBloc (or Cubit), game BLoC checking claimed rewards at run start, reward application (scanner boost, shield, skin unlock, score multiplier) |

### Differentiators (Competitive Advantage)

Features that elevate MineCrawler above generic minesweeper clones. Align with Core Value: the
exploration loop must feel satisfying and polished.

| Feature | Value Proposition | Complexity | Dependencies on Existing | Notes |
|---------|-------------------|------------|--------------------------|-------|
| Escalating cascade combo counter | Most minesweeper games ignore cascade size visually. A floating "+8 CASCADE" with scale-up animation turns a mechanical event into a moment of delight | MEDIUM | Needs: (a) cascade cell count from `cascadeReveal()` already returned, (b) new HUD widget layer | Escalation pattern: 2-4 cells = basic label; 5-9 = green glow; 10-19 = orange + scale; 20+ = gold + pulse. Ties to `streakMilestone` sound already in SoundService |
| Sequential cell reveal animation for cascades | Instant reveal of 20 cells feels cheap. Wave-style reveal (expanding rings from origin cell) feels dramatic | HIGH | Requires staggered delay per cell — currently all cells reveal synchronously in game_bloc | Animate per-cell with ~20-30ms stagger from cascade origin. Must not block game logic — visual layer only. High complexity: requires ordered reveal queue, coordinate origin tracking |
| Audio system with biome-specific ambient | Biome-responsive audio is a differentiator; most minesweeper games have a single music track or none | MEDIUM | `playBiomeAmbient(zone)` is complete; missing audio assets | Requires sourcing/creating 6 ambient tracks + 21 SFX files. Files are the work, not the code |
| Streak reward bonuses that visibly activate | Other games have streak rewards but rarely make activation feel earned. A "SHIELD ACTIVE" banner at run start for 7-day streakers turns a mechanic into identity | MEDIUM | popup widget exists; needs BLoC + game integration | Week-7 shield, Day-3 scanner, Day-14 skin unlock, Day-30 score multiplier already designed in StreakReward.all |

### Anti-Features (Commonly Requested, Often Problematic)

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Multiple rewarded ads per run | Players want unlimited second chances | Kills tension and difficulty curve; degrades ad revenue per impression via fatigue; undermines the "runs matter" feel | One per run — already implemented with `canContinue: false` after use. Communicate limit clearly in UI copy |
| Full combo multiplier (score scales with cascade size) | Players love exponential rewards | Breaks score balance on large open boards; grasslands zero-density areas can trigger 50+ cascades trivially | Keep current `cascadeCount * 3` flat bonus. Reserve multiplier for streak, not cascade size |
| Skippable tutorial with no return path | "I already know how to play" | First-time users who skip miss biome transitions, hot cells, shadow mines — leads to confused churn | Keep progressive contextual tutorials (IDs 1-7 already defined). Make tutorials dismissible but re-accessible from settings |
| Animated transitions between every biome zone | Visually polished | Frame budget impact on mid-range devices; already deferred in PROJECT.md out-of-scope | The existing zone_transition_overlay.dart handles the important visual moment; add audio without additional animation |
| Social leaderboard integration in share card | Viral potential | Leaderboard already exists via Firebase; combining it into share generates a complex render path and potential privacy concerns | Share card shows personal score + biome + streak. Leaderboard remains its own screen |

---

## Feature Dependencies

```
[Audio SFX files]
    └──enables──> [SFX plays on cell reveal / cascade / streak / mine]
                      └──enhances──> [Cascade Combo Counter feel]
                      └──enhances──> [Streak Rewards activation feedback]

[Cascade cell list from game_engine.cascadeReveal()]
    └──enables──> [Cascade Combo Counter widget]
                      └──enhances──> [Sequential cell reveal animation]
    └──enables──> [Sequential cell reveal animation]

[StreakRewardsBloc/Cubit (NEW — missing piece)]
    └──requires──> [StreakReward entity] (exists)
    └──requires──> [StreakRewardsLocalDataSource] (exists)
    └──enables──> [Game BLoC: apply streak bonus at run start]
                      └──enables──> [Streak reward UI banner at run start]

[Share button in RunOverSheet]
    └──requires──> [ShareCard widget] (exists)
    └──requires──> [ShareImageService] (exists)
    └──calls──> [ShareImageService.shareWidget(ShareCard(...))]
    (gap: share button not yet in RunOverSheet UI)

[Interactive Tutorial replacing OnboardingPage]
    └──requires──> [TutorialOverlay widget] (exists, IDs 1-7 defined)
    └──requires──> [game_onboarding_overlay.dart] (exists)
    └──replaces──> [OnboardingPage 3-slide static content]

[Rewarded Ad Second Chance]
    └──ALL PIECES COMPLETE — no new dependencies]
    └──gap: UX copy clarifying 1-per-run limit]
```

### Dependency Notes

- **Sequential reveal animation requires cascade cell list order**: The `cascadeReveal()` method returns `List<Cell>` via BFS from origin — this is the natural animation sequence. No engine changes needed.
- **Streak rewards BLoC must run before GameBloc emits RunStarted**: Bonus application (scanner, shield, multiplier) must be injected at game start, not mid-run.
- **Audio files are the critical path for the audio system**: All code scaffolding is done. The only blocker is obtaining/generating 21 SFX + 6 ambient files. Options: JSFXR or Freesound for SFX, Suno/Udio or licensed loops for biome ambients.
- **Share card is essentially complete**: Wire `ShareImageService.shareWidget(ShareCard(summary: ..., dailyChallengeGoal: ..., dailyStreak: ...))` into RunOverSheet's share button. The variables `_summary` and `dailyStreak` already exist in `_RunOverSheetState`.

---

## MVP Definition for v1.2.0

### Ship With (v1.2.0)

Minimum to deliver the milestone goal: "exploration loop feels addictive through sensory feedback,
retention mechanics, and social sharing."

- [ ] **Audio SFX (files + wire `play()`)** — Core actions (reveal, cascade, mine, streak) must have sound. Without audio the game feels like a prototype in 2026
- [ ] **Cascade combo counter widget** — Visual payoff for the cascade system that is already fully scored. Without it, the `cascadeCount * 3` bonus is invisible to players
- [ ] **Share card button wiring in RunOverSheet** — ShareCard + ShareImageService built; just needs the share button hooked up. Low effort, high viral value
- [ ] **Rewarded ad UX polish** — The wiring is complete; what's missing is clear in-UI signaling ("Watch ad to continue — 1 use per run"). Not a new feature, a UX fix
- [ ] **Streak rewards BLoC + game integration** — Popup + datasource exist; useless without the Cubit that applies bonuses. Day-3 and Day-7 rewards are the meaningful payoff for daily players
- [ ] **Interactive tutorial** — Replace the 3-slide OnboardingPage with a guided first-tap experience. TutorialOverlay already handles in-game contextual steps; the gap is the first-run entry point

### Add After Validation (v1.2.x)

Features where the code exists but assets/polish are the long tail.

- [ ] **Biome ambient music** — 6 audio files needed. Playback code is complete. Add once audio pipeline is set up alongside SFX work
- [ ] **Sequential cell reveal animation** — High complexity. If cascade combo counter ships and players ask for more drama, the cascade cell list is ready
- [ ] **Escalating cascade visual tiers** (color/glow at 5/10/20 cells) — Tier system refinement on top of the basic counter. Ship basic first, tune second

### Future Consideration (v1.3+)

- [ ] **Additional streak reward milestones** — Day-60, Day-90 tiers. Defer until Day-30 uptake is measured via analytics
- [ ] **Animated share card (GIF export)** — Flutter's `toImage()` is per-frame; GIF generation is a significant library addition. Only worth it if share virality is confirmed from v1.2.0 data

---

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Audio SFX (files + wire `play()`) | HIGH — game feels broken without sound | MEDIUM (21 files + switch case wiring) | P1 |
| Cascade combo counter widget | HIGH — makes existing scoring visible | MEDIUM (new HUD widget + cascade size pass-through) | P1 |
| Share card button wiring | HIGH — viral loop, code already built | LOW (add share button, call existing service) | P1 |
| Rewarded ad UX copy/signaling | MEDIUM — already works, needs label | LOW | P1 |
| Streak rewards BLoC + game wiring | HIGH — retention mechanic | MEDIUM (new Cubit, inject at game start) | P1 |
| Interactive first-run tutorial | HIGH — Day 1 retention driver | MEDIUM (replace OnboardingPage, wire TutorialOverlay ID 1) | P1 |
| Biome ambient music (6 tracks) | MEDIUM — atmosphere, not core | MEDIUM (audio files; code done) | P2 |
| Sequential cell reveal animation | MEDIUM — polish, not functionality | HIGH (staggered render queue) | P2 |
| Escalating cascade visual tiers | LOW-MEDIUM — nice polish | LOW (extend combo counter widget) | P2 |

**Priority key:**
- P1: Must ship in v1.2.0 to hit milestone goal
- P2: Should ship; add after P1 is stable
- P3: Nice to have, future consideration

---

## Competitor Feature Analysis

| Feature | Classic Minesweeper clones | Puzzle & Dragons / Candy Crush (cascade games) | MineCrawler Approach |
|---------|---------------------------|------------------------------------------------|----------------------|
| Cascade feedback | None — instant silent reveal | Animated chain counter, escalating SFX, screen shake | Float combo counter with escalating color tiers; haptics already wired |
| Run sharing | None | Screenshot + text (Wordle-style result grid) | 1080x1080 branded PNG with score, biome, streak — fully built, needs wiring |
| Second chance | Restart only | Watch ad for extra life (standard) | Rewarded ad restores 1 HP, one per run — already fully wired |
| Daily streak reward | None | Daily login chest, streak shield (common) | Scanner/shield/skin/multiplier at 3/7/14/30 days — entity defined, needs BLoC |
| Tutorial | Static rules screen | Forced interactive first level | Progressive contextual overlays — TutorialOverlay already has 7 IDs defined for in-game moments |
| Audio | Minimal or none | Full BGM + SFX per action | 21 SFX enums defined, 6 biome tracks defined — needs audio files |

---

## Sources

- Codebase direct read (HIGH confidence): `sound_service.dart`, `share_card.dart`, `share_image_service.dart`, `ad_service.dart`, `streak_rewards/`, `tutorial_overlay.dart`, `onboarding_page.dart`, `game_bloc.dart`, `run_over_sheet.dart`
- [Mobile Game Rewarded Ads: Best Practices 2025 — Playio Blog](https://blog.playio.co/mobile-game-rewarded-ads-guide)
- [Best Practices of Video Ad Placement in Mobile Games — AppSamurai](https://appsamurai.com/blog/best-practices-of-video-ad-placement-in-mobile-games/)
- [Mobile Game Onboarding UX Strategies for Retention — Medium](https://medium.com/@amol346bhalerao/mobile-game-onboarding-top-ux-strategies-that-boost-retention-6ef266f433cb)
- [Game UX: Best Practices for Video Game Onboarding — Inworld.ai](https://inworld.ai/blog/game-ux-best-practices-for-video-game-onboarding)
- [How to Convert Flutter Widgets into Shareable Images — Medium Jan 2026](https://chrisokoriedev.medium.com/how-to-convert-flutter-widgets-into-shareable-images-for-social-media-c72b3948d982)
- [The Science Behind Cascading Effects in Modern Games — 2025](https://surperuprograms.com/index.php/2025/04/26/the-science-behind-cascades-in-modern-games/)

---
*Feature research for: MineCrawler v1.2.0 Engagement & Game Feel*
*Researched: 2026-03-26*
