# Roadmap: MineCrawler v1.1.0

## Overview

Three phases deliver the v1.1.0 polish-and-bug-fix milestone. Phase 1 establishes a correct, exploit-free game state by fixing all four active bugs. Phase 2 isolates the high-risk chunk generation change behind a save-compatibility guard. Phase 3 layers all additive feature work — achievement expansion, exploration enforcement, and biome celebration UI — on top of the corrected foundation.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Bug Fixes & Visual Correctness** - Fix all four active bugs and visual contrast failures; establish a clean, exploit-free game state (completed 2026-03-24)
- [ ] **Phase 2: Organic Chunk Generation** - Smooth biome edges with cellular automata; safeguard in-progress saves with generatorVersion guard
- [x] **Phase 3: Achievement Expansion & Exploration Polish** - Double the achievement set, add biome-cleared celebration dialogs, enforce 5-cell exploration distance, and add category tabs to the achievements page (completed 2026-03-25)

## Phase Details

### Phase 1: Bug Fixes & Visual Correctness
**Goal**: Players experience a correct, exploit-free game with no error screens, no visual ambiguity, and no exploitable challenge mechanics
**Depends on**: Nothing (first phase)
**Requirements**: VIS-01, VIS-02, BUG-01, BUG-02
**Success Criteria** (what must be TRUE):
  1. All skin color palettes produce a minimum 3:1 contrast ratio between cell states, verified for every palette at startup
  2. Magneted cells in the red zone (Magma Fields) are clearly distinguishable from non-magneted cells
  3. Activating any boost while another boost is active shows a friendly error message; no crash or error screen occurs for any of the N² invalid transition pairs
  4. Placing and removing a flag on the same cell multiple times counts only once toward daily/weekly challenge progress; all five challenge types are exploit-free
**Plans**: 3 plans
Plans:
- [x] 01-01-PLAN.md — Skin contrast enforcement + magnet glow animation (VIS-01, VIS-02)
- [x] 01-02-PLAN.md — PowerUpPhase state machine + boost error toast (BUG-01)
- [x] 01-03-PLAN.md — Flag exploit fix + challenge audit (BUG-02)

### Phase 2: Organic Chunk Generation
**Goal**: Biome boundaries look natural and organic instead of rectangular, without corrupting any in-progress saves
**Depends on**: Phase 1
**Requirements**: VIS-03
**Success Criteria** (what must be TRUE):
  1. Biome boundary edges appear curved and irregular rather than squared or grid-aligned
  2. Players with in-progress runs who update the app are not silently corrupted; a version mismatch shows a graceful end-run dialog
  3. Daily challenge seeds remain deterministic: the same seed produces the same mine placement as before (smoothing is a post-pass only)
**Plans**: 1 plan
Plans:
- [x] 02-01-PLAN.md — CA zone smoothing + generatorVersion save guard (VIS-03)

### Phase 3: Achievement Expansion & Exploration Polish
**Goal**: Players have a much richer achievement set to pursue, celebrate biome clears with flavor text, and feel the natural frontier constraint of expanding outward from grasslands
**Depends on**: Phase 2
**Requirements**: ACH-01, ACH-02, ACH-03, BUG-03
**Success Criteria** (what must be TRUE):
  1. The achievements page shows approximately 57 achievements (up from ~27) including hidden/secret achievements, browsable by category tabs
  2. Clearing a biome triggers a congratulatory popup with biome-specific flavor text; no popup appears for Zone 0 (Grasslands)
  3. Tapping a cell more than 5 cells from the nearest revealed cell is rejected with visible feedback (shake or tooltip); cascade reveals are unaffected
  4. No existing player's achievement progress is lost after the update; newly added achievements appear as locked for all existing players
**Plans**: 4 plans
**UI hint**: yes
Plans:
- [x] 03-01-PLAN.md — Fix GameState Freezed schema gap + 5-cell distance enforcement (BUG-03)
- [x] 03-02-PLAN.md — Achievement expansion to ~57 entries + category TabBar UI (ACH-01, ACH-03)
- [x] 03-03-PLAN.md — Biome popup flavor text/stats + achievement trigger wiring (ACH-02, ACH-01)
- [x] 03-04-PLAN.md — Gap closure: add 13 missing achievement definitions to reach ~57 target (ACH-01)

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Bug Fixes & Visual Correctness | 3/3 | Complete   | 2026-03-24 |
| 2. Organic Chunk Generation | 0/1 | Not started | - |
| 3. Achievement Expansion & Exploration Polish | 3/4 | Gap closure | - |
| 4. Pre-Release Stability Fixes | 3/3 | Complete   | 2026-03-26 |

### Phase 4: Pre-Release Stability Fixes

**Goal:** Fix 8 critical/high stability issues from pre-release audit to ensure crash-free, data-safe release
**Requirements**: STAB-01 through STAB-08 (await saves, achievement regression guard, daily challenge date, enum bounds, static state cleanup, Crashlytics guard, ad dispose, atomic coin writes)
**Depends on:** Phase 3
**Plans:** 3/3 plans complete

Plans:
- [x] 04-01-PLAN.md — Await saves + enum bounds validation + static state cleanup (STAB-01, STAB-04, STAB-05)
- [x] 04-02-PLAN.md — Achievement regression guard + UTC date normalization + atomic coin writes (STAB-02, STAB-03, STAB-08)
- [x] 04-03-PLAN.md — Crashlytics guard + InterstitialAd disposal (STAB-06, STAB-07)
