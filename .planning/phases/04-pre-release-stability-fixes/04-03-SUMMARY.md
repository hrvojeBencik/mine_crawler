---
phase: 04-pre-release-stability-fixes
plan: "03"
subsystem: infrastructure
tags: [firebase, crashlytics, ads, stability, crash-prevention]
dependency_graph:
  requires: []
  provides: [firebase-init-guard, interstitial-ad-lifecycle]
  affects: [lib/main.dart, lib/core/services/ad_service.dart]
tech_stack:
  added: []
  patterns: [static-bool-init-flag, fullScreenContentCallback-dispose-pattern]
key_files:
  created: []
  modified:
    - lib/main.dart
    - lib/core/services/ad_service.dart
decisions:
  - "Use static bool _firebaseInitialized flag (Option A from D-12) — minimal, surgical, no structural change"
  - "InterstitialAd disposal mirrors existing RewardedAd pattern in same file for consistency"
metrics:
  duration_seconds: 87
  completed_date: "2026-03-26"
  tasks_completed: 2
  files_modified: 2
requirements: [STAB-06, STAB-07]
---

# Phase 04 Plan 03: Firebase Init Guard and Ad Disposal Summary

Guard app infrastructure against Firebase init failures and InterstitialAd memory leaks.

## What Was Built

Two surgical fixes to prevent crash-loop scenarios and ad memory leaks:

1. **Firebase init guard in main.dart** — A module-level `_firebaseInitialized = false` flag is set to `true` only after `Firebase.initializeApp()` succeeds. Both Crashlytics callbacks (`FlutterError.onError` and the `runZonedGuarded` error handler) now check this flag before calling into `FirebaseCrashlytics.instance`. If Firebase fails to initialize, error display still works (`FlutterError.presentError` is unconditional) but Crashlytics calls are safely skipped, preventing crash-on-crash loops.

2. **InterstitialAd disposal in ad_service.dart** — `showInterstitial()` now sets a `fullScreenContentCallback` before calling `.show()`, disposing the ad object in both `onAdDismissedFullScreenContent` and `onAdFailedToShowFullScreenContent`. This matches the existing `RewardedAd` callback pattern in the same file. A null guard at the top of `showInterstitial()` prevents a null dereference when no ad is loaded.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Crashlytics guard with Firebase init flag | 421e585 | lib/main.dart |
| 2 | InterstitialAd disposal via fullScreenContentCallback | 41ec017 | lib/core/services/ad_service.dart |

## Decisions Made

- **_firebaseInitialized flag approach (D-12 Option A):** Static bool at module scope is the simplest, most readable guard. No service wrappers or dependency injection needed. Keeps the fix co-located with the initialization code.
- **InterstitialAd mirrors RewardedAd pattern:** The existing `RewardedAd` in the same file already uses `fullScreenContentCallback` with dispose in both callbacks. Replicating that exact pattern ensures consistency and makes the fix obvious to future readers.

## Verification Results

- `dart analyze lib/main.dart lib/core/services/ad_service.dart` — No issues found
- `grep -c "_firebaseInitialized" lib/main.dart` — 4 (declaration + assignment + 2 guard checks)
- `grep -c "if (_firebaseInitialized)" lib/main.dart` — 2 (exactly one per error handler)
- `grep -c "fullScreenContentCallback" lib/core/services/ad_service.dart` — 2 (InterstitialAd + RewardedAd)
- `grep -c "ad.dispose()" lib/core/services/ad_service.dart` — 5 (2 new for Interstitial, 2 for Rewarded, 1 for BannerAd failure)

## Deviations from Plan

None — plan executed exactly as written.

## Known Stubs

None.

## Self-Check: PASSED

- lib/main.dart exists and contains `bool _firebaseInitialized = false;` at module level
- lib/core/services/ad_service.dart exists and contains `fullScreenContentCallback` for InterstitialAd
- Commit 421e585 exists (Task 1)
- Commit 41ec017 exists (Task 2)
