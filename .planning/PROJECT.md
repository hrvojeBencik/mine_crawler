# MineCrawler

## What This Is

MineCrawler is a mobile minesweeper-exploration game built with Flutter. Players explore a procedurally generated map with organic biome boundaries (grasslands, desert, tundra, magma, etc.), revealing cells, avoiding mines, and progressing through increasingly difficult terrain. The game features 58 achievements across 7 categories, daily/weekly challenges, skins with WCAG-compliant contrast, leaderboards, and a premium subscription model via RevenueCat.

## Core Value

The exploration loop — revealing cells, expanding into new biomes, and progressing through the map — must feel satisfying, visually polished, and bug-free.

## Requirements

### Validated

- ✓ Procedural map generation with biomes and chunks — existing
- ✓ Cell reveal mechanics with mine detection — existing
- ✓ Boost system (scan, heal, magnet) — existing
- ✓ Daily and weekly challenges — existing
- ✓ Achievement system — existing
- ✓ Skin system with unlockable color palettes — existing
- ✓ Leaderboard with Firebase — existing
- ✓ Premium subscription via RevenueCat — existing
- ✓ Ad monetization (banner, interstitial, rewarded) — existing
- ✓ Statistics tracking — existing
- ✓ Sound effects and audio — existing
- ✓ Local notifications for daily reminders — existing
- ✓ Anonymous Firebase auth — existing
- ✓ Hardcore mode — existing
- ✓ Feedback form — existing
- ✓ Skin color palette contrast enforcement (WCAG AA 3:1) — v1.1.0
- ✓ Magnet boost visibility in red zone (cyan pulsing glow) — v1.1.0
- ✓ Boost combo error handling (PowerUpPhase state machine) — v1.1.0
- ✓ Daily challenge flag exploit fix + full challenge audit — v1.1.0
- ✓ Organic chunk generation (CA smoothing + generatorVersion save guard) — v1.1.0
- ✓ Cell opening distance enforcement (5-cell Chebyshev limit) — v1.1.0
- ✓ Achievement expansion to 58 across 7 categories — v1.1.0
- ✓ Biome-cleared popup with per-biome flavor text and stats — v1.1.0
- ✓ Achievement category tabs for browsing — v1.1.0
- ✓ Async save operations with retry for crash safety — v1.1.0
- ✓ Enum bounds validation for save compatibility — v1.1.0
- ✓ Achievement progress regression guard — v1.1.0
- ✓ UTC date normalization for challenges — v1.1.0
- ✓ Atomic coin persistence — v1.1.0
- ✓ Crashlytics guard for Firebase init failure — v1.1.0
- ✓ InterstitialAd disposal for memory safety — v1.1.0

### Active

- [ ] Cascade combo counter with escalating visual/audio feedback
- [ ] Sequential cell reveal animation for cascades
- [ ] Complete audio system (SFX + biome ambient tracks)
- [ ] Streak rewards system (finish wiring BLoC + game integration)
- [ ] Share-your-run card generation for social sharing
- [ ] Rewarded ads for second chance (undo mine tap)
- [ ] Interactive tutorial replacing onboarding slides

### Out of Scope

- Multiplayer — complexity too high for current stage
- New biome types — focus on polish before content expansion
- Cross-platform (web/desktop) — mobile-first, defer to future
- Push notification for daily challenge reset — deferred to future
- Animated transitions between biome zones — deferred to future
- Multiplayer tournaments — complexity too high, focus on single-player feel first
- Season/battle pass — deferred until retention metrics from v1.2 are available

## Current Milestone: v1.2.0 Engagement & Game Feel

**Goal:** Make the exploration loop addictive through sensory feedback, retention mechanics, and social sharing — turning first-time players into daily players.

**Target features:**
- Cascade combo counter with escalating visual/audio feedback
- Sequential cell reveal animation for cascades
- Complete audio system (SFX + biome ambient tracks)
- Streak rewards system (finish wiring BLoC + game integration)
- Share-your-run card generation for social sharing
- Rewarded ads for second chance (undo mine tap)
- Interactive tutorial replacing onboarding slides

## Context

- Shipped v1.1.0 with 32,292 LOC Dart across 74 modified files
- Flutter latest stable, Dart 3.11, Clean Architecture + BLoC
- Hive for local storage, Firebase for analytics/auth/crashlytics
- RevenueCat for subscriptions, Google AdMob for ads
- 58 achievements across 7 categories (Progression, Skill, Collection, Streak, Exploration, Challenge, Hidden)
- All skin palettes WCAG AA compliant
- Organic biome boundaries via cellular automata smoothing
- 8 pre-release stability issues resolved

## Constraints

- **Tech stack**: Flutter + existing architecture (Clean Architecture, BLoC, Hive, Firebase)
- **Compatibility**: Must not break existing saved game data or user progress
- **Performance**: Map rendering and chunk generation must stay smooth on mid-range devices
- **Monetization**: Must not interfere with existing ad/subscription flows

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Max 5 cells opening distance (Chebyshev) | User-specified constraint for exploration progression | ✓ Good — natural frontier feel |
| Achievement expansion to 58 across 7 categories | User wanted creative, large set of new achievements | ✓ Good — rich progression |
| Organic chunk edges via cellular automata | Smoother map generation over current squared shapes | ✓ Good — natural biome boundaries |
| Forward-only achievement progress guard | Prevents regression bugs without migration complexity | ✓ Good — simple, safe |
| Compound Hive key for atomic coin writes | Single put operation prevents partial write corruption | ✓ Good — data integrity |
| SaveIncompatibleException for enum bounds | Preserves save file on corruption instead of deleting | ✓ Good — user data safety |
| UTC normalization for challenge dates | Eliminates timezone edge cases at day boundaries | ✓ Good — consistent behavior |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd:transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd:complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-03-26 after v1.2.0 milestone start*
