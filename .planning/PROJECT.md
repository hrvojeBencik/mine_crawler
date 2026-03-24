# MineCrawler

## What This Is

MineCrawler is a mobile minesweeper-exploration game built with Flutter. Players explore a procedurally generated map with biomes (grasslands, desert, tundra, etc.), revealing cells, avoiding mines, and progressing through increasingly difficult terrain. The game features daily/weekly challenges, achievements, skins, leaderboards, and a premium subscription model via RevenueCat.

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

### Active

- [ ] Fix skin color palette contrast — some skins have barely distinguishable cells
- [ ] Fix magnet boost visibility in red zone — magneted cells hard to see
- [ ] Fix error screen on boost combo (scan → heal without completing scan, and all invalid combos)
- [ ] Fix daily challenge flag exploit — place/remove/place on same spot counts multiple times; audit all challenge types for similar exploits
- [ ] Improve chunk generation — smoother, more organic edges instead of squared/glitchy shapes
- [ ] Enforce cell opening distance — max 5 cells from nearest opened cell, must expand outward from grasslands
- [ ] Significant achievement expansion — creative new achievements beyond current set
- [ ] Biome-cleared popup dialogs — show congratulatory dialog when player fully clears a biome

### Out of Scope

- Multiplayer — complexity too high for current milestone
- New biome types — focus on polish before content expansion
- Cross-platform (web/desktop) — mobile-first, defer to future

## Context

- Existing Flutter codebase with Clean Architecture + BLoC pattern
- Dart 3.11, Flutter latest stable, Hive for local storage, Firebase for analytics/auth
- Currently on `release/1.1.0` branch
- Codebase map available at `.planning/codebase/`
- Game has been tested and 7 issues identified (mix of bugs and feature requests)
- Chunk generation was recently improved (commit 2055e9f) but still not smooth enough

## Constraints

- **Tech stack**: Flutter + existing architecture (Clean Architecture, BLoC, Hive, Firebase)
- **Compatibility**: Must not break existing saved game data or user progress
- **Performance**: Map rendering and chunk generation must stay smooth on mid-range devices
- **Monetization**: Must not interfere with existing ad/subscription flows

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Max 5 cells opening distance | User-specified constraint for exploration progression | — Pending |
| Significant achievement expansion | User wants creative, large set of new achievements | — Pending |
| Organic chunk edges | Smoother map generation over current squared shapes | — Pending |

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
*Last updated: 2026-03-24 after initialization*
