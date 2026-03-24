---
phase: 01-bug-fixes-visual-correctness
plan: 02
subsystem: game-powerup
tags: [bug-fix, state-machine, toast, bloc]
dependency_graph:
  requires: []
  provides: [PowerUpPhase enum, pendingToast field, boost combo crash fix]
  affects: [game_state.dart, game_bloc.dart, game_page.dart, game_event.dart]
tech_stack:
  added: []
  patterns: [PowerUpPhase state machine, BlocListener toast pattern]
key_files:
  created: []
  modified:
    - lib/features/game/presentation/bloc/game_state.dart
    - lib/features/game/presentation/bloc/game_state.freezed.dart
    - lib/features/game/presentation/bloc/game_bloc.dart
    - lib/features/game/presentation/bloc/game_event.dart
    - lib/features/game/presentation/bloc/game_event.freezed.dart
    - lib/features/game/presentation/pages/game_page.dart
decisions:
  - Single phase-level guard in _onActivatePowerUp covers all 25 power-up transition pairs (D-04)
  - ClearPendingToast event dispatched from BlocListener listener after AppToast.info call
  - MultiBlocListener used to cleanly add pendingToast listener alongside existing loot listener
metrics:
  duration: 171s
  completed: "2026-03-24"
  tasks_completed: 2
  files_modified: 6
---

# Phase 01 Plan 02: PowerUpPhase State Machine Summary

PowerUpPhase enum with single guard in GameBloc blocks all 25 invalid boost transition pairs, replacing previously missing per-handler guards with a state-machine-driven check that shows a friendly toast instead of crashing.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Add PowerUpPhase enum and pendingToast to GameState, add phase guard to GameBloc | f32e758 | game_state.dart, game_bloc.dart, game_event.dart + freezed outputs |
| 2 | Display pending toast in GamePage via BlocListener | 50a9f75 | game_page.dart |

## What Was Built

### Task 1: PowerUpPhase State Machine

Added `PowerUpPhase { idle, targeting, executing }` enum to `game_state.dart` along with two new fields on `GameState`:
- `@Default(PowerUpPhase.idle) PowerUpPhase powerUpPhase`
- `String? pendingToast`

In `game_bloc.dart`, a single guard was added immediately after the `GameStatus.playing` check in `_onActivatePowerUp`:
```dart
if (state.powerUpPhase == PowerUpPhase.targeting ||
    state.powerUpPhase == PowerUpPhase.executing) {
  emit(state.copyWith(pendingToast: 'Complete the active boost first'));
  return;
}
```

This covers all N×N (5×5=25) power-up transition pairs without per-handler patches.

Scanner/magnet activations now emit `powerUpPhase: PowerUpPhase.targeting`. All `_onUsePowerUpOnCell` emits that null out `targetingPowerUp` also reset `powerUpPhase: PowerUpPhase.idle`.

Added `ClearPendingToast` Freezed event and handler `on<ClearPendingToast>((event, emit) => emit(state.copyWith(pendingToast: null)))`.

### Task 2: Toast Display in GamePage

Replaced the single `BlocListener` in `game_page.dart` with a `MultiBlocListener` containing:
1. Existing loot listener (unchanged)
2. New `pendingToast` listener:
   - `listenWhen`: fires only when `pendingToast` becomes non-null and changes
   - `listener`: calls `AppToast.info(context, state.pendingToast!)` then dispatches `ClearPendingToast`

Imported `app_toast.dart` in `game_page.dart`.

## Deviations from Plan

None — plan executed exactly as written.

## Decisions Made

- **MultiBlocListener over nested BlocListeners**: Cleaner to convert the root listener to `MultiBlocListener` rather than nesting a second `BlocListener` inside the existing one's `child`.
- **pendingToast cleared via event**: Dispatching `ClearPendingToast` from the BlocListener callback keeps state consistent and avoids re-firing the toast on rebuilds.
- **powerUpPhase.idle not set in medkit/shield/doubleScore cases**: These instant-apply boosts don't reach the phase guard (they are blocked if in targeting phase), and they never set `powerUpPhase` to non-idle, so no reset is needed.

## Known Stubs

None.

## Self-Check: PASSED

Files verified:
- lib/features/game/presentation/bloc/game_state.dart — FOUND, contains `enum PowerUpPhase`
- lib/features/game/presentation/bloc/game_bloc.dart — FOUND, contains `PowerUpPhase.targeting` guard
- lib/features/game/presentation/pages/game_page.dart — FOUND, contains `AppToast.info`

Commits verified:
- f32e758 — feat(01-02): add PowerUpPhase state machine
- 50a9f75 — feat(01-02): display pendingToast via AppToast.info
