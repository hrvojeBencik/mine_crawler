# Phase 1: Bug Fixes & Visual Correctness - Context

**Gathered:** 2026-03-24
**Status:** Ready for planning

<domain>
## Phase Boundary

Fix all four active bugs and visual contrast failures to establish a clean, exploit-free game state. This phase delivers: skin contrast auto-correction, magnet visibility in red zone, boost combo error handling with state machine, and challenge exploit prevention with full audit.

</domain>

<decisions>
## Implementation Decisions

### Skin Contrast Fix
- **D-01:** Use `Color.computeLuminance()` to auto-adjust skin palettes at runtime. Detect low-contrast pairs and auto-lighten/darken to meet WCAG AA 3:1 minimum ratio. Colors may shift slightly from original design — acceptable tradeoff for universal correctness.
- **D-02:** Add a unit test that validates all skin palettes meet 3:1 WCAG contrast ratio. This catches regressions in CI before they ship.

### Boost Error Handling
- **D-03:** When user tries an invalid boost combination (e.g., heal while scan is active), show a brief toast message explaining why (e.g., "Complete scan first") and cancel the invalid action. Non-intrusive, user learns the rule.
- **D-04:** Introduce a formal `PowerUpPhase` enum (idle, targeting, executing) as a state machine for all boost transitions. All N² transition pairs must be explicitly guarded. Prevents future boost bugs as new boosts are added.

### Flag Exploit & Challenge Audit
- **D-05:** Full audit of ALL 5 challenge types (flags placed, cells revealed, mines found, etc.) for undo-redo exploits. Not just the flag counter.
- **D-06:** Fix flag exploit by tracking flagged cell positions in a `Set<String>` (stored as List for Hive/Freezed compatibility with `@Default([])`). Only count first-time flags toward challenge progress.

### Magnet Visibility
- **D-07:** Add a pulsing glow animation to magneted cells in the red zone (Magma Fields). Must be clearly distinguishable from non-magneted cells against the red background.

### Claude's Discretion
- Exact toast message wording for invalid boost combos
- Specific auto-adjustment algorithm for contrast (lighten vs darken direction)
- Animation timing and glow color for magnet pulse effect
- Implementation details of challenge audit (which specific patterns to check per challenge type)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Game Engine (bug fixes)
- `lib/features/game/domain/engine/game_engine.dart` — Core game logic: toggleFlag (lines 756-793), chunk generation, mine placement, _removedMines static set
- `lib/features/game/presentation/bloc/game_bloc.dart` — BLoC handlers: _onActivatePowerUp, _onRevealCell, _isCellReachable (lines 969-1022), challenge completion logic (lines 1033-1060)

### Visual Rendering (contrast + magnet)
- `lib/features/game/presentation/widgets/cell_widget.dart` — Cell rendering including magnet overlay
- `lib/features/skins/` — Skin system: palette definitions, cell_skin.dart

### Challenge System (exploit fix)
- `lib/features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart` — Challenge progress tracking
- `lib/features/game/domain/entities/player_state.dart` — PlayerState entity (Freezed), correctFlags field

### Existing Bug Documentation
- `TO_DO.md` — Original bug reports with user descriptions
- `.planning/codebase/CONCERNS.md` — Detailed bug analysis with file references

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `GameEngine.toggleFlag()` — existing flag toggle logic, needs modification for Set tracking
- `_onActivatePowerUp` in GameBloc — existing boost activation handler, needs PowerUpPhase guard
- `Color.computeLuminance()` from dart:ui — built-in WCAG luminance calculation, no external dependency needed

### Established Patterns
- BLoC event/state pattern: all game actions go through events, state emits drive UI rebuilds
- Freezed entities with `@Default` annotations: used for all domain entities, supports Hive serialization
- Toast/snackbar pattern: existing toast infrastructure in the app for user messages

### Integration Points
- PowerUpPhase enum integrates into GameState (Freezed class) as a new field
- Challenge progress tracking hooks into `_challengeProgress` method in GameBloc
- Skin contrast validation integrates as a pure function operating on palette color lists

</code_context>

<specifics>
## Specific Ideas

- Magnet effect should be a glow/pulse animation, not just a static outline
- Contrast auto-adjustment should happen at runtime, not manual palette redesign
- Full audit of all 5 challenge types, not just the flag exploit

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-bug-fixes-visual-correctness*
*Context gathered: 2026-03-24*
