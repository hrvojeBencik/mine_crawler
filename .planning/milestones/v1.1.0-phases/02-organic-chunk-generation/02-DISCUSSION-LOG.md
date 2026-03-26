# Phase 2: Organic Chunk Generation - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-25
**Phase:** 02-organic-chunk-generation
**Areas discussed:** Smoothing algorithm, Save compatibility, Visual transition, Seed determinism

---

## Smoothing Algorithm

| Option | Description | Selected |
|--------|-------------|----------|
| Subtle (Recommended) | 1-2 CA passes, majority-rule. Rounds off sharp corners, safer for game balance | ✓ |
| Heavy | 3-4 CA passes, very irregular blobs. May change mine density noticeably | |
| You decide | Claude picks based on visual quality | |

**User's choice:** Subtle (Recommended)

| Option | Description | Selected |
|--------|-------------|----------|
| Visual only (Recommended) | Smoothing changes biome COLOR display, mine placement stays distance-based | ✓ |
| Full smoothing | Both biome visual AND mine density follow smoothed boundaries | |

**User's choice:** Visual only (Recommended)

---

## Save Compatibility

| Option | Description | Selected |
|--------|-------------|----------|
| End-run dialog (Recommended) | Add generatorVersion, show dialog on mismatch, award partial score | ✓ |
| Silent migration | Keep old generation for existing saves, new for new runs | |
| Force end + coins | End run + bonus coins as compensation | |

**User's choice:** End-run dialog (Recommended)

---

## Visual Transition

| Option | Description | Selected |
|--------|-------------|----------|
| Hard edge, smooth shape | Clean color boundary, organic/curved shape instead of squared | ✓ |
| Gradient blend | 2-3 cell gradient between biome colors at boundaries | |
| You decide | Claude picks what looks best | |

**User's choice:** Hard edge, smooth shape

---

## Seed Determinism

| Option | Description | Selected |
|--------|-------------|----------|
| Deterministic CA (Recommended) | Separate deterministic RNG seeded from game seed for CA pass | ✓ |
| Skip smoothing for daily | Only smooth regular runs, daily keeps old generation | |
| You decide | Claude picks approach guaranteeing determinism | |

**User's choice:** Deterministic CA (Recommended)

---

## Claude's Discretion

- CA neighborhood rule parameters, pass count, RNG salt
- generatorVersion field naming and placement
- Dialog text and partial score calculation

## Deferred Ideas

None — discussion stayed within phase scope
