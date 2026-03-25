# Phase 3: Achievement Expansion & Exploration Polish - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-25
**Phase:** 03-achievement-expansion-exploration-polish
**Areas discussed:** Achievement design, Biome popup UX, Distance enforcement, Category tabs UI

---

## Achievement Design

| Option | Description | Selected |
|--------|-------------|----------|
| 7 categories (Recommended) | Keep 4 + add exploration, challenge, hidden | ✓ |
| 6 categories | Merge streak into skill, add 3 new | |
| You decide | Claude designs category structure | |

**User's choice:** 7 categories (Recommended)

| Option | Description | Selected |
|--------|-------------|----------|
| Title + ??? description | Show title, hide description until unlocked | ✓ |
| Fully hidden | Not visible until unlocked | |
| Hint system | Cryptic hints instead of description | |

**User's choice:** Title + ??? description

| Option | Description | Selected |
|--------|-------------|----------|
| Claude designs all | Full creative freedom for ~30 new achievements | ✓ |
| Mix — some ideas | User provides some, Claude fills rest | |
| I'll list them | User specifies each achievement | |

**User's choice:** Claude designs all

---

## Biome Popup UX

| Option | Description | Selected |
|--------|-------------|----------|
| Flavor text + stats | Per-biome text AND run stats | ✓ |
| Flavor text only | Just congratulatory message | |
| Stats only | Just data, no flavor | |

**User's choice:** Flavor text + stats

| Option | Description | Selected |
|--------|-------------|----------|
| Suppress Zone 0 (Recommended) | No popup for Grasslands | ✓ |
| Show for all zones | Every biome gets a popup | |

**User's choice:** Suppress Zone 0 (Recommended)

---

## Distance Enforcement

| Option | Description | Selected |
|--------|-------------|----------|
| Chebyshev (Recommended) | Max of horizontal/vertical, 11x11 grid | ✓ |
| Manhattan | Sum of h+v, diamond shape | |
| BFS graph distance | Count steps through revealed cells | |

**User's choice:** Chebyshev (Recommended)

| Option | Description | Selected |
|--------|-------------|----------|
| Shake + toast (Recommended) | Cell shakes, toast says "Too far" | ✓ |
| Silent ignore | Nothing happens | |
| Highlight reachable area | Show reachable boundary | |

**User's choice:** Shake + toast (Recommended)

---

## Category Tabs UI

| Option | Description | Selected |
|--------|-------------|----------|
| Scrollable tab bar | Horizontal tabs with progress counts | ✓ |
| Filter chips | Multi-select chips, more flexible | |
| You decide | Claude picks best pattern | |

**User's choice:** Scrollable tab bar

---

## Claude's Discretion

- Flavor text per biome, stats selection, achievement content, trigger wiring, shake animation, tab styling

## Deferred Ideas

None — discussion stayed within phase scope
