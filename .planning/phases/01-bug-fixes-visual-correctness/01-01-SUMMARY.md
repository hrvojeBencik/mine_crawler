---
phase: 01-bug-fixes-visual-correctness
plan: "01"
subsystem: visual-correctness
tags: [contrast, accessibility, animation, skins, cell-widget]
dependency_graph:
  requires: []
  provides: [VIS-01, VIS-02]
  affects: [cell_skin, cell_widget, contrast_utils]
tech_stack:
  added: [flutter_animate (pulsing animation)]
  patterns: [WCAG contrast ratio, bidirectional color enforcement, flutter_animate StatelessWidget pattern]
key_files:
  created:
    - lib/core/utils/contrast_utils.dart
    - test/contrast_test.dart
  modified:
    - lib/features/skins/domain/entities/cell_skin.dart
    - lib/features/game/presentation/widgets/cell_widget.dart
decisions:
  - "Bidirectional color enforcement (try toward black AND white) required because medium-luminance backgrounds (Classic unrevealed L≈0.33, Ember unrevealed L≈0.28) need revealedColor to go darker, not lighter"
  - "flutter_animate .boxShadow() on StatelessWidget handles pulse via internal AnimationController — no StatefulWidget conversion needed"
metrics:
  duration: "197s (~3 min)"
  completed: "2026-03-24T22:43:59Z"
  tasks_completed: 2
  files_created: 2
  files_modified: 2
---

# Phase 01 Plan 01: Skin Contrast + Magnet Visibility Summary

WCAG contrast utility with bidirectional enforcement, skin-level contrast guarantee, and pulsing cyan glow replacing gold shimmer on magneted cells.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Contrast utility and skin enforcement | f697d27 | lib/core/utils/contrast_utils.dart, lib/features/skins/domain/entities/cell_skin.dart, test/contrast_test.dart |
| 2 | Pulsing cyan glow on magneted cells | 1caab9c | lib/features/game/presentation/widgets/cell_widget.dart |

## What Was Built

**Task 1:** Created `lib/core/utils/contrast_utils.dart` with `contrastRatio()` (WCAG 2.1 formula) and `enforceMinContrast()` (bidirectional linear interpolation). Added `CellSkin.withEnforcedContrast()` and `CellSkin.allWithContrast` getter to `cell_skin.dart`. Created `test/contrast_test.dart` with 16 tests (14 skin-specific + 2 edge cases), all passing.

**Task 2:** Replaced static gold (0xFFFFD700) shimmer on magneted cells with pulsing cyan (0xFF00E5FF) glow. Updated `_cellBorder`, `_cellShadow`, and `_cellContent` to use cyan. Added `flutter_animate` `.boxShadow()` pulse animation (650ms, `easeInOut`, `repeat(reverse: true)`) in `build()`. `CellWidget` remains a `StatelessWidget`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed bidirectional contrast enforcement for medium-luminance backgrounds**
- **Found during:** Task 1 verification (`flutter test test/contrast_test.dart`)
- **Issue:** The plan's `enforceMinContrast` used `bgL < 0.5 → step toward white`. For Classic (unrevealed L≈0.33 < 0.5) and Ember (unrevealed L≈0.28 < 0.5), this stepped revealedColor toward WHITE, but these skins need revealedColor to go DARKER (toward black) to achieve 3:1 ratio. Math: Classic needs `revealedColor.luminance <= 0.077` (it was 0.083), stepping toward white made it worse.
- **Fix:** Rewrote `enforceMinContrast` to try both directions (toward black and toward white) with 50 steps each, returning whichever achieves >= 3:1 ratio (preferring darker). All 16 tests pass with this approach.
- **Files modified:** lib/core/utils/contrast_utils.dart
- **Commit:** f697d27

## Verification

- `flutter test test/contrast_test.dart` — 16/16 tests pass (14 skins + 2 edge cases)
- `flutter analyze lib/core/utils/contrast_utils.dart lib/features/skins/domain/entities/cell_skin.dart lib/features/game/presentation/widgets/cell_widget.dart` — no issues

## Known Stubs

None. All 14 skin contrast ratios enforced at runtime via `allWithContrast`. Cyan glow animation wired to live `cell.hasShimmer` state.

## Self-Check: PASSED
