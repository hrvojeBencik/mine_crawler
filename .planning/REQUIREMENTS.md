# Requirements: MineCrawler v1.1.0

**Defined:** 2026-03-24
**Core Value:** The exploration loop — revealing cells, expanding into new biomes, and progressing through the map — must feel satisfying, visually polished, and bug-free.

## v1 Requirements

### Visual Polish

- [x] **VIS-01**: All skin color palettes enforce WCAG AA 3:1 minimum contrast ratio between cell states
- [x] **VIS-02**: Magneted cells in red zone have sufficient contrast to be clearly visible
- [x] **VIS-03**: Chunk generation uses cellular automata smoothing for organic, natural-looking edges instead of squared shapes

### Bug Fixes

- [x] **BUG-01**: Invalid boost combinations (scan→heal, etc.) show user-friendly error message instead of error screen; introduce power-up state machine
- [x] **BUG-02**: Daily/weekly challenge progress only counts unique actions (flag on same spot doesn't count twice); all challenge types audited for similar exploits
- [x] **BUG-03**: Cell opening restricted to max 5 cells from nearest revealed cell; player must expand outward from grasslands

### Achievements

- [x] **ACH-01**: Achievement system expanded from ~27 to ~57 achievements across 7 categories (exploration, combat, challenge, progression, collection, social, hidden/secret)
- [x] **ACH-02**: Biome-cleared popup dialog with per-biome flavor text and run stats when player fully clears a biome
- [x] **ACH-03**: Achievements page has category tabs/filters for browsing achievements by type

## v2 Requirements

### Notifications

- **NOTF-01**: Push notification when daily challenge resets with preview of challenge type
- **NOTF-02**: Weekly challenge reminder 24h before expiry

### Visual Polish

- **VIS-04**: Animated transitions between biome zones during exploration
- **VIS-05**: Particle effects on achievement unlock

### Social

- **SOCL-01**: Share achievement cards to social media
- **SOCL-02**: Compare achievement progress with friends

## Out of Scope

| Feature | Reason |
|---------|--------|
| New biome types | Focus on polish before content expansion |
| Multiplayer | Complexity too high for current milestone |
| Cross-platform (web/desktop) | Mobile-first, defer to future |
| OAuth/social login | Anonymous auth sufficient for current scope |
| Real-time leaderboard updates | Current refresh-on-open is sufficient |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| VIS-01 | Phase 1 | Complete |
| VIS-02 | Phase 1 | Complete |
| BUG-01 | Phase 1 | Complete |
| BUG-02 | Phase 1 | Complete |
| VIS-03 | Phase 2 | Complete |
| ACH-01 | Phase 3 | Complete |
| ACH-02 | Phase 3 | Complete |
| ACH-03 | Phase 3 | Complete |
| BUG-03 | Phase 3 | Complete |

**Coverage:**
- v1 requirements: 9 total
- Mapped to phases: 9
- Unmapped: 0

---
*Requirements defined: 2026-03-24*
*Last updated: 2026-03-24 after roadmap creation*
