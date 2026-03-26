# Retrospective

Living document tracking what worked, what didn't, and lessons learned across milestones.

---

## Milestone: v1.1.0 — Polish & Stability

**Shipped:** 2026-03-26
**Phases:** 4 | **Plans:** 11 | **Tasks:** 22
**Timeline:** 14 days

### What Was Built
- WCAG AA contrast enforcement on all skin palettes + magnet glow animation
- PowerUpPhase state machine preventing invalid boost combinations
- Challenge exploit prevention via set-based flag deduplication
- Cellular automata biome boundary smoothing with save compatibility guard
- 58 achievements across 7 categories with category tabs and hidden masking
- Biome-cleared popup overlay with per-biome flavor text and stat chips
- Chebyshev-5 distance enforcement on cell reveals
- 8 stability fixes: async saves, enum bounds, achievement regression guard, UTC dates, atomic coins, Crashlytics guard, ad disposal

### What Worked
- **Parallel wave execution**: All 3 plans in Phase 4 executed in parallel (Wave 1) — no file conflicts, fast completion
- **Gap closure cycle**: Phase 3 Plan 04 closed the achievement count gap efficiently via targeted gap closure plan
- **Research → Plan → Execute pipeline**: Clean flow from research through planning to verified execution
- **Phase verification**: Catching the VIS-01 contrast wiring gap early prevented shipping orphaned code

### What Was Inefficient
- **Some SUMMARY.md one-liners were empty**: Auto-extraction missed several, requiring manual curation at milestone completion
- **Phase 01 VERIFICATION.md went stale**: The VIS-01 gap was fixed but the verification doc wasn't updated, causing confusion in the milestone audit
- **Phase 2 and 3 roadmap checkboxes weren't updated**: Progress table showed stale status for some phases

### Patterns Established
- `SaveIncompatibleException` pattern for handling corrupted saves without data loss
- Forward-only achievement progress guard via `max(old, new)`
- Compound Hive key pattern for atomic multi-field writes
- `_firebaseInitialized` flag pattern for graceful Firebase failure

### Key Lessons
- Update VERIFICATION.md when gaps are closed — stale verifications create audit confusion
- Summary one-liners should be verified immediately after plan execution, not deferred
- All 8 STAB issues were real — pre-release audit pays off

### Cost Observations
- Model mix: planner on opus, executors/verifiers/researchers on sonnet
- Parallel execution in Phase 4 saved significant wall-clock time
- Integration checker was valuable for catching the stale VIS-01 finding

---

## Cross-Milestone Trends

| Metric | v1.1.0 |
|--------|--------|
| Phases | 4 |
| Plans | 11 |
| Tasks | 22 |
| Days | 14 |
| LOC delta | +9,949 / -1,975 |
| Requirements | 9/9 satisfied |
| Verification gaps at audit | 1 (stale, not real) |
