# Roadmap: MineCrawler

## Milestones

- ✅ **v1.1.0 Polish & Stability** — Phases 1-4 (shipped 2026-03-26)
- 🚧 **v1.2.0 Engagement & Game Feel** — Phases 5-8 (in progress)

## Phases

<details>
<summary>✅ v1.1.0 Polish & Stability (Phases 1-4) — SHIPPED 2026-03-26</summary>

- [x] Phase 1: Bug Fixes & Visual Correctness (3/3 plans) — completed 2026-03-24
- [x] Phase 2: Organic Chunk Generation (1/1 plan) — completed 2026-03-25
- [x] Phase 3: Achievement Expansion & Exploration Polish (4/4 plans) — completed 2026-03-25
- [x] Phase 4: Pre-Release Stability Fixes (3/3 plans) — completed 2026-03-26

Full details: [milestones/v1.1.0-ROADMAP.md](milestones/v1.1.0-ROADMAP.md)

</details>

### 🚧 v1.2.0 Engagement & Game Feel (In Progress)

**Milestone Goal:** Make the exploration loop addictive through sensory feedback, retention mechanics, and social sharing — turning first-time players into daily players.

- [ ] **Phase 5: Audio System** — Wire SFX pool + biome ambient crossfade; acquire all audio assets
- [ ] **Phase 6: Cascade Game Feel** — Floating combo counter HUD with tier escalation + sequential cell reveal wave animation
- [ ] **Phase 7: Retention & Monetization** — Streak rewards BLoC, share card wiring, rewarded ad UX polish
- [ ] **Phase 8: Interactive Tutorial** — Replace static onboarding slides with contextual in-game tutorial overlay

## Phase Details

### Phase 5: Audio System
**Goal**: Players hear the game — core actions trigger distinct SFX and each biome has its own ambient music
**Depends on**: Phase 4 (v1.1.0 complete)
**Requirements**: FEEL-04, FEEL-05
**Success Criteria** (what must be TRUE):
  1. Revealing a cell, triggering a cascade, hitting a mine, placing a flag, and hitting a streak milestone each produce a distinct, audible sound effect
  2. Entering a new biome zone crossfades from the previous ambient track to the biome-specific track with no audio gap or hard cut
  3. Rapid cascade reveals (20+ cells) play overlapping SFX without audio interruption or silence gaps
  4. Audio respects device mute switch and plays no sound when muted
**Plans**: TBD
**UI hint**: yes

### Phase 6: Cascade Game Feel
**Goal**: Players feel the power of large cascades through escalating visual feedback and a satisfying wave-reveal animation
**Depends on**: Phase 5
**Requirements**: FEEL-01, FEEL-02, FEEL-03
**Success Criteria** (what must be TRUE):
  1. When a cascade reveals 5 or more cells, a floating badge counter appears above the board showing the cascade count
  2. The badge visually escalates by tier: plain at 5-9 cells, glowing at 10-19 cells, gold pulsing at 20+ cells
  3. Cascade cells reveal in a visible outward wave from the origin cell with ~20-30ms stagger between rings
  4. The counter disappears after the cascade completes and resets cleanly before the next tap
**Plans**: TBD

### Phase 7: Retention & Monetization
**Goal**: Players have reasons to return daily and can share and extend their runs
**Depends on**: Phase 5
**Requirements**: RET-01, RET-02, RET-03, MON-01
**Success Criteria** (what must be TRUE):
  1. A player who logs in on Day 3, 7, 14, or 30 of a consecutive daily streak sees a reward popup describing what they earned
  2. At run start, active streak bonuses (scanner, shield, skin, score multiplier) visibly activate with a banner or indicator the player can see
  3. After completing a run, the player can tap a share button to generate and send a run summary card image via their device's native share sheet
  4. After hitting a mine, the player sees a clear offer to watch a rewarded ad for a one-time continue; accepting restores the board; declining ends the run immediately
**Plans**: TBD
**UI hint**: yes

### Phase 8: Interactive Tutorial
**Goal**: First-time players learn the game by playing it, not reading slides
**Depends on**: Phase 7
**Requirements**: ONB-01, ONB-02
**Success Criteria** (what must be TRUE):
  1. A player launching the app for the first time is taken directly into a game with a contextual overlay guiding their first actions, not a static slide deck
  2. The tutorial teaches tap-to-reveal, mine flagging, and biome transitions through prompts that appear in-context at the moment each mechanic is first relevant
  3. A returning player (not first launch) sees no tutorial overlay and starts normally
**Plans**: TBD
**UI hint**: yes

## Progress

**Execution Order:** Phases execute in numeric order: 5 → 6 → 7 → 8

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 1. Bug Fixes & Visual Correctness | v1.1.0 | 3/3 | Complete | 2026-03-24 |
| 2. Organic Chunk Generation | v1.1.0 | 1/1 | Complete | 2026-03-25 |
| 3. Achievement Expansion & Exploration Polish | v1.1.0 | 4/4 | Complete | 2026-03-25 |
| 4. Pre-Release Stability Fixes | v1.1.0 | 3/3 | Complete | 2026-03-26 |
| 5. Audio System | v1.2.0 | 0/? | Not started | - |
| 6. Cascade Game Feel | v1.2.0 | 0/? | Not started | - |
| 7. Retention & Monetization | v1.2.0 | 0/? | Not started | - |
| 8. Interactive Tutorial | v1.2.0 | 0/? | Not started | - |
