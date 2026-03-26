# Phase 4: Pre-Release Stability Fixes - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-03-25
**Phase:** 04-pre-release-stability-fixes
**Areas discussed:** Save failure behavior, Achievement regression guard, Enum corruption handling, Daily challenge date strategy

---

## Save failure behavior

### Q1: Save operation failure handling

| Option | Description | Selected |
|--------|-------------|----------|
| Silent retry + log (Recommended) | Retry the write once, log to Crashlytics if still fails. No user-visible error. | ✓ |
| Toast on failure | Show a brief toast like 'Progress may not be saved'. | |
| You decide | Claude picks the best approach per save site. | |

**User's choice:** Silent retry + log
**Notes:** None

### Q2: Coin write atomicity

| Option | Description | Selected |
|--------|-------------|----------|
| Single compound write (Recommended) | Store balance and totalEarned in one Hive key as a map. One put = atomic. | ✓ |
| Keep separate, add await | Just await both puts sequentially. Desync risk is theoretical. | |
| You decide | Claude picks based on data schema and migration impact. | |

**User's choice:** Single compound write
**Notes:** None

---

## Achievement regression guard

### Q1: Scope of max(old, new) guard

| Option | Description | Selected |
|--------|-------------|----------|
| All achievements (Recommended) | Apply max(old, new) universally in updateProgress(). | ✓ |
| Streak & cumulative only | Only guard achievements where the metric can decrease between runs. | |
| You decide | Claude analyzes each type and applies guard where needed. | |

**User's choice:** All achievements
**Notes:** None

### Q2: Recovery of previously regressed progress

| Option | Description | Selected |
|--------|-------------|----------|
| No recovery, guard forward only (Recommended) | Just prevent future regression. No audit trail exists for recovery. | ✓ |
| Reset affected achievements | Reset suspicious low-progress achievements to 0 for re-earning. | |

**User's choice:** No recovery, guard forward only
**Notes:** None

---

## Enum corruption handling

### Q1: Behavior on out-of-range enum values

| Option | Description | Selected |
|--------|-------------|----------|
| Bounds-check + graceful end (Recommended) | Validate indices, show 'Save incompatible' dialog, end run gracefully. | ✓ |
| Clamp to valid range | Clamp out-of-range values to nearest valid enum. | |
| Keep current delete behavior | Let try-catch delete the save silently. | |

**User's choice:** Bounds-check + graceful end
**Notes:** None

### Q2: Reuse generatorVersion dialog pattern

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, reuse same pattern (Recommended) | Consistent UX, reuse existing pendingToast mechanism from Phase 2. | ✓ |
| Distinct error dialog | Different message/style since this is corruption, not version mismatch. | |

**User's choice:** Yes, reuse same pattern
**Notes:** None

---

## Daily challenge date strategy

### Q1: Date normalization approach

| Option | Description | Selected |
|--------|-------------|----------|
| UTC everywhere (Recommended) | Normalize all daily/weekly dates to UTC. DateTime.now().toUtc(). | ✓ |
| Persist start date on creation | Persist original date on creation, use on resume. | |
| Both: UTC + persist start date | Belt and suspenders approach. | |

**User's choice:** UTC everywhere
**Notes:** None

### Q2: UTC migration handling

| Option | Description | Selected |
|--------|-------------|----------|
| Clean switch, no migration (Recommended) | Just switch to UTC. One-time early reset possible. | ✓ |
| Grace period | Keep old behavior for remainder of update day, then switch. | |

**User's choice:** Clean switch, no migration
**Notes:** None

---

## Claude's Discretion

- Exact retry mechanism for save failures
- Firebase init success tracking approach (boolean flag vs dynamic check)
- Specific error messages for enum corruption dialog

## Deferred Ideas

None — discussion stayed within phase scope
