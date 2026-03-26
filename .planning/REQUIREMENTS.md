# Requirements: MineCrawler

**Defined:** 2026-03-26
**Core Value:** The exploration loop — revealing cells, expanding into new biomes, and progressing through the map — must feel satisfying, visually polished, and bug-free.

## v1.2.0 Requirements

Requirements for v1.2.0 Engagement & Game Feel. Each maps to roadmap phases.

### Game Feel

- [ ] **FEEL-01**: Player sees a floating cascade counter badge when revealing 5+ cells in a single cascade
- [ ] **FEEL-02**: Cascade counter escalates visually by tier (5-9 basic, 10-19 glow, 20+ gold pulse)
- [ ] **FEEL-03**: Cascade cells reveal sequentially in a wave pattern from the origin cell (~20-30ms stagger)
- [ ] **FEEL-04**: Player hears distinct SFX for core game actions (cell reveal, cascade, mine, flag, streak milestone)
- [ ] **FEEL-05**: Player hears biome-specific ambient music that crossfades on zone transitions

### Retention

- [ ] **RET-01**: Player receives escalating daily streak rewards at Day 3, 7, 14, and 30 milestones
- [ ] **RET-02**: Streak reward bonuses visibly activate at run start (scanner, shield, skin unlock, score multiplier)
- [ ] **RET-03**: Player can share a generated run summary card image via native share sheet after a run

### Monetization

- [ ] **MON-01**: Player can watch a rewarded ad to continue after hitting a mine (1 per run, clearly communicated)

### Onboarding

- [ ] **ONB-01**: First-time player experiences an interactive guided tutorial during their first game instead of static slides
- [ ] **ONB-02**: Tutorial teaches core mechanics (tap to reveal, flag mines, biome transitions) through contextual in-game prompts

## Future Requirements

Deferred to v1.2.x or later. Tracked but not in current roadmap.

### Game Feel

- **FEEL-F01**: Screen shake on mine detonation
- **FEEL-F02**: Particle effects on large cascades (20+ cells)

### Social

- **SOCL-F01**: Weekly tournament mode with shared seed
- **SOCL-F02**: Friend challenge with shareable seed code
- **SOCL-F03**: Achievement share cards

### Monetization

- **MON-F01**: Season/battle pass with free + premium tiers
- **MON-F02**: Cosmetic shop with coin economy

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Multiple rewarded ads per run | Kills tension and difficulty curve; degrades ad revenue via fatigue |
| Full combo score multiplier | Breaks score balance on low-density grasslands (50+ cell cascades) |
| Animated transitions between every biome zone | Frame budget risk on mid-range devices; existing overlay is sufficient |
| Multiplayer / real-time co-op | Complexity too high for current stage |
| Push notifications for daily challenge reset | Low-priority UX improvement, defer to future |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| FEEL-01 | Phase 6 | Pending |
| FEEL-02 | Phase 6 | Pending |
| FEEL-03 | Phase 6 | Pending |
| FEEL-04 | Phase 5 | Pending |
| FEEL-05 | Phase 5 | Pending |
| RET-01 | Phase 7 | Pending |
| RET-02 | Phase 7 | Pending |
| RET-03 | Phase 7 | Pending |
| MON-01 | Phase 7 | Pending |
| ONB-01 | Phase 8 | Pending |
| ONB-02 | Phase 8 | Pending |

**Coverage:**
- v1.2.0 requirements: 11 total
- Mapped to phases: 11
- Unmapped: 0

---
*Requirements defined: 2026-03-26*
*Last updated: 2026-03-26 after roadmap creation*
