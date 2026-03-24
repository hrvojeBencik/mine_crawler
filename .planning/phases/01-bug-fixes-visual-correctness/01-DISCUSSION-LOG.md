# Phase 1: Bug Fixes & Visual Correctness - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-24
**Phase:** 01-bug-fixes-visual-correctness
**Areas discussed:** Contrast fix approach, Boost error handling, Flag exploit scope, Magnet red zone fix

---

## Contrast Fix Approach

| Option | Description | Selected |
|--------|-------------|----------|
| Auto-adjust at runtime | Use Color.computeLuminance() to detect low-contrast pairs and auto-lighten/darken | ✓ |
| Manual palette redesign | Review each skin's palette and manually adjust colors | |
| You decide | Claude picks the best approach | |

**User's choice:** Auto-adjust at runtime
**Notes:** None

| Option | Description | Selected |
|--------|-------------|----------|
| Unit test (Recommended) | Test that validates all skin palettes meet 3:1 WCAG ratio | ✓ |
| Debug-mode warning | Print a warning in debug mode when a palette has low contrast | |
| No validation | Just fix it and move on | |

**User's choice:** Unit test (Recommended)
**Notes:** None

---

## Boost Error Handling

| Option | Description | Selected |
|--------|-------------|----------|
| Toast + cancel (Recommended) | Show brief toast explaining why, cancel the invalid action | ✓ |
| Disable buttons | Grey out boost buttons that can't be used | |
| Toast + disable combo | Both toast and disable invalid buttons | |

**User's choice:** Toast + cancel (Recommended)
**Notes:** None

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, enum-based (Recommended) | Add PowerUpPhase enum (idle, targeting, executing) | ✓ |
| Guard clauses only | Add if-checks in each handler | |
| You decide | Claude picks based on codebase complexity | |

**User's choice:** Yes, enum-based (Recommended)
**Notes:** None

---

## Flag Exploit Scope

| Option | Description | Selected |
|--------|-------------|----------|
| Full audit (Recommended) | Fix flag exploit AND audit all 5 challenge types | ✓ |
| Flag fix only | Just fix the flag counter with Set<String> | |
| Flag fix + spot check | Fix flags, then quickly check other types | |

**User's choice:** Full audit (Recommended)
**Notes:** None

---

## Magnet Red Zone Fix

| Option | Description | Selected |
|--------|-------------|----------|
| Contrasting outline | Add bright outline/border around magneted cells | |
| Glow/pulse effect | Add pulsing glow animation to magneted cells | ✓ |
| Icon overlay | Show small magnet icon on affected cells | |

**User's choice:** Glow/pulse effect
**Notes:** None

---

## Claude's Discretion

- Exact toast message wording for invalid boost combos
- Specific auto-adjustment algorithm for contrast direction
- Animation timing and glow color for magnet pulse effect
- Implementation details of challenge audit per challenge type

## Deferred Ideas

None — discussion stayed within phase scope
