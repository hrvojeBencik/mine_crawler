# Stack Research

**Domain:** Flutter mobile minesweeper-exploration game (milestone 1.1 — bug fixes + feature improvements)
**Researched:** 2026-03-24
**Confidence:** MEDIUM-HIGH (existing stack confirmed, new additions verified via pub.dev and official Flutter docs)

---

## Context

This is NOT a greenfield stack decision. The existing stack is fixed:

> Flutter (latest stable) + Dart 3.11 + Clean Architecture + BLoC/Cubit + GetIt/Injectable + Freezed + Hive + Firebase + RevenueCat + Google AdMob

This document covers **additive decisions only**: what libraries, algorithms, and techniques to adopt for the four work areas in milestone 1.1:

1. Organic chunk generation (smoother biome edges, 5-cell distance rule)
2. Color contrast / accessibility fixes (skin palettes, magnet visibility)
3. Achievement system expansion (creative new achievements)
4. Biome-cleared celebration UI (popup dialog trigger + polish)

---

## Recommended Stack

### Core Technologies (existing — do not change)

| Technology | Version | Purpose | Notes |
|------------|---------|---------|-------|
| Flutter | latest stable | UI framework | Keep; all features built on this |
| Dart | 3.11.0+ | Language | Dart 3 sealed classes, records, patterns all available |
| flutter_bloc | ^9.1.1 | State management | AchievementsBloc, GameBloc already wired |
| freezed | ^3.0.0 | Immutable entities | Achievement, Cell, Chunk entities |
| hive_flutter | ^1.1.0 | Local persistence | Achievement progress, skin unlocks, game state |
| flutter_animate | ^4.5.2 | Animation utilities | Already in project; use for celebration UI polish |

---

### Supporting Libraries — New Additions

#### Procedural Generation

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **No new library** | — | Cellular automata smoothing | Implement directly in `GameEngine` using pure Dart (`dart:math` `Random` already in use) |

**Rationale for no external noise/CA library:**

- `fast_noise` (v2.0.0, July 2023) requires Dart SDK >=2.12 — technically compatible, but the package is unmaintained since 2023 and the actual noise output (float heightmaps) is the wrong tool for this problem. The chunk system works on a discrete boolean mine grid, not a continuous heightfield.
- `open_simplex_noise` (v2.3.1, July 2021) — too old, unmaintained, and again wrong abstraction.
- `perlin` (v1.1.0+1, March 2023) — same issue.

**The correct technique for this codebase is Cellular Automata post-processing** applied to the existing mine grid. The algorithm is 20 lines of pure Dart, has no dependencies, integrates naturally into `GameEngine._generateMineMap()`, and is the industry-standard approach for organic cave/region generation. Confidence: HIGH (RogueBasin, academic sources, game dev consensus).

#### Color Contrast / Accessibility

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **No new library** | — | WCAG contrast ratio | Use `Color.computeLuminance()` from `dart:ui` (built into Flutter) |

**Rationale:** Flutter's `Color.computeLuminance()` implements the WCAG 2.0 formula exactly (W3C-referenced coefficients: 0.2126R + 0.7152G + 0.0722B with sRGB gamma correction). It is available in every Flutter app via `dart:ui` — no dependency needed. Verified against official Flutter API docs. Confidence: HIGH.

The contrast ratio formula is then: `(lighter.computeLuminance() + 0.05) / (darker.computeLuminance() + 0.05)`. Target ≥ 4.5:1 for AA compliance, ≥ 3:1 minimum for game UI elements.

**Note on `computeLuminance()` performance:** The Flutter docs flag this as computationally expensive. Call it once per skin/biome during initialization or validation, never per-frame or per-cell.

#### Achievement System

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **No new library** | — | Achievement logic | Extend existing `Achievement` entity + `AchievementsBloc` |

**Rationale:** The existing system (`Achievement` Freezed entity with `progress`/`targetValue`/`isUnlocked`, `AchievementsBloc.TrackAchievementProgress`, Hive-backed `AchievementsLocalDataSource`) is correctly architected for incremental progress achievements. The work is entirely in defining new achievement specs (IDs, thresholds, categories) and hooking new event sources into `GameBloc` → `AchievementsBloc`. No library fills this gap better than the existing pattern. Confidence: HIGH.

**Pattern to follow for new achievements:**
- Each achievement needs: unique `id`, `AchievementCategory` (progression/skill/collection/streak), `targetValue` for incremental types
- Event hook: `GameBloc` emits game events → dispatches `TrackAchievementProgress` to `AchievementsBloc`
- Persist via `AchievementsLocalDataSource` (already Hive-backed)
- The `progressPercentage` computed getter on `Achievement` drives progress bar UI automatically

#### Celebration / Visual Polish

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `confetti` | ^0.8.0 | Particle confetti system | If richer confetti is needed beyond current hand-rolled overlay |
| `flutter_animate` | ^4.5.2 | Entry/exit animations, shimmer, scale | Already in project; use for achievement unlock notification |

**Recommendation on `confetti`:** The existing `BiomeClearedOverlay` already has a hand-rolled confetti particle system (30 particles, gravity, spin, color). It works. **Do not add `confetti` as a dependency** unless the product requirement calls for significantly more elaborate particles (e.g., 200+ particles, custom shapes). The current custom implementation is lighter, fully controllable, and has zero dependency risk. The `confetti` package (v0.8.0, Sept 2024) is maintained but the added weight is not justified for this scope.

**Recommendation on `flutter_animate`:** Already in the project at ^4.5.2. Use its `.shimmer()`, `.scale()`, `.fadeIn()`, `.shake()` effects for:
- Achievement unlock toast/banner animation
- Biome-cleared dialog entry (supplement the existing `Curves.elasticOut` with `flutter_animate` for cleaner declarative syntax)
- Number counter animation for achievement progress display

---

## Algorithms (No External Library)

### 1. Cellular Automata Smoothing for Organic Chunk Edges

**Problem:** Current chunk generation produces hard rectangular biome borders because zone assignment is a pure Chebyshev distance threshold with no spatial smoothing.

**Solution:** Apply 2–3 passes of cellular automata "majority rule" to the biome zone mask after initial generation. This smooths jagged corners and eliminates isolated single-cell zone anomalies without touching mine placement logic.

**Algorithm (pure Dart, add to `GameEngine`):**

```dart
// Post-process zone assignments on a generated region grid.
// Pass a 2D list of zone IDs; returns smoothed version.
// Apply 2 iterations with R1>=5 rule (standard cave-smoothing).
static List<List<int>> _smoothZoneMap(List<List<int>> zones, int passes) {
  final h = zones.length;
  final w = zones[0].length;
  var current = zones;
  for (int p = 0; p < passes; p++) {
    final next = List.generate(h, (r) => List<int>.filled(w, 0));
    for (int r = 0; r < h; r++) {
      for (int c = 0; c < w; c++) {
        // Count neighbors with same zone as center
        final centerZone = current[r][c];
        int sameCount = 0;
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            final nr = r + dr, nc = c + dc;
            if (nr < 0 || nr >= h || nc < 0 || nc >= w) {
              sameCount++; // treat out-of-bounds as "same" (border stability)
            } else if (current[nr][nc] == centerZone) {
              sameCount++;
            }
          }
        }
        // Majority rule: keep zone if >= 5 of 9 neighbors agree
        next[r][c] = sameCount >= 5 ? centerZone : _dominantNeighborZone(current, r, c, h, w);
      }
    }
    current = next;
  }
  return current;
}
```

**Parameters:** 2 passes produces smoothly organic edges. 3 passes over-smooths and loses biome variation. 1 pass is insufficient. Confidence: MEDIUM (based on RogueBasin B5/S5 rule, adapted for zone blending rather than binary walls).

**Integration point:** Apply to the zone determination step before mine placement in `_generateMineMap`. The zone grid must be pre-computed at chunk + neighbor context size (e.g., 24x24 for a 3x3 chunk region) then cropped back to 8x8 for the target chunk.

---

### 2. WCAG Contrast Ratio Validation

**Problem:** Skin palettes (e.g., `shadow`: unrevealed `0x3A3A3A` vs revealed `0x0A0A0A` = near-zero contrast; `midnight`: unrevealed `0x283593` vs number colors) cause readability failures.

**Solution:** Add a pure Dart utility function using `Color.computeLuminance()`:

```dart
// Returns WCAG contrast ratio between two colors. Target >= 4.5 for AA.
static double contrastRatio(Color fg, Color bg) {
  final l1 = fg.computeLuminance();
  final l2 = bg.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker  = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

// Returns a text color (white or black) that maximizes contrast on [bg].
static Color accessibleTextColor(Color bg) {
  final onWhite = contrastRatio(Colors.white, bg);
  final onBlack = contrastRatio(Colors.black, bg);
  return onWhite >= onBlack ? Colors.white : Colors.black;
}
```

Place in `lib/core/utils/color_utils.dart`. Use at skin definition time (static analysis in tests) and in `CellWidget._numberColor` to validate number colors against `cellRevealedColor`. Confidence: HIGH.

**Specific problem skins to audit:**
- `shadow`: unrevealed `0x3A3A3A` → number `0xAAAAAA` on revealed `0x0A0A0A` — estimated ratio ~2.5:1 (FAILS AA)
- `midnight`: unrevealed `0x283593` → number color on dark blue background needs validation
- `volcanic`: unrevealed `0x4E5A62` vs revealed `0x1A0000` — low saturation dark-on-dark
- Magnet targeting color `0x00BCD4` over `magmaFields.cellColor` `0xD32F2F` — validate cyan on red

---

### 3. Biome-Cleared Dialog Trigger

**Problem:** The `BiomeClearedOverlay` widget exists and is fully implemented. The gap is trigger logic: detecting when a biome's entire cell count has been revealed, and preventing duplicate triggers.

**Solution:** No new library. Add a `biomeClearedZones` tracking set to `GameState` (or `Board` entity) and a detection method in `GameEngine` or `GameBloc`. Pattern:

```dart
// In GameBloc, after each revealCell success:
final justCleared = _checkBiomeCleared(state.board, event.zone);
if (justCleared && !state.clearedBiomes.contains(event.zone)) {
  emit(state.copyWith(
    clearedBiomes: {...state.clearedBiomes, event.zone},
    showBiomeClearedZone: event.zone,
  ));
}
```

Trigger `BiomeClearedOverlay` from `GamePage` via a `BlocListener` on `showBiomeClearedZone`. Auto-dismiss after the 1800ms animation (already handled by `_mainController.forward()`). Confidence: HIGH.

---

## Alternatives Considered

| Area | Recommended | Alternative | Why Not |
|------|-------------|-------------|---------|
| Chunk smoothing | Pure Dart cellular automata | `fast_noise` Perlin noise | Noise heightmaps are wrong abstraction for discrete zone grids; unmaintained (2023) |
| Chunk smoothing | Cellular automata (2-3 passes) | Voronoi relaxation | Much higher complexity, no benefit for 8x8 chunk grids |
| Color contrast | `Color.computeLuminance()` (built-in) | Custom ITU-R formula | Built-in is already WCAG-correct and avoids redundant code |
| Color contrast | Dart utility function | External accessibility package | No pub.dev package offers more than the built-in formula |
| Celebration UI | Extend existing overlay | `confetti` ^0.8.0 | Existing custom particles already work; `confetti` adds ~40KB, 0 gain |
| Achievement storage | Existing Hive + Freezed | New schema/library | Current architecture handles incremental progress correctly; scope is data, not code |

---

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| `fast_noise` | Unmaintained (last update July 2023), float heightmap output wrong for discrete grid biome assignment | Pure Dart cellular automata post-processing |
| `open_simplex_noise` | Unmaintained (last update July 2021), same abstraction mismatch | See above |
| `confetti` package | Existing `BiomeClearedOverlay` already has working confetti; adding a dependency for no behavioral gain | Extend existing custom particle system |
| `games_services` (Google Play Games / Game Center) | Requires platform configuration, new accounts, introduces store dependency; existing Hive-backed system is sufficient for local achievements | Keep local achievement system; Firebase leaderboard handles competitive layer |
| Per-frame contrast checks | `computeLuminance()` is expensive per Flutter docs | Validate at skin definition time (unit tests or once on app init) |
| Changing `flutter_bloc` or `freezed` versions | Current versions ^9.1.1 / ^3.0.0 are latest stable; bumping introduces regeneration churn | Stay on current versions |

---

## Stack Patterns by Variant

**For organic chunk borders (zone transition smoothing):**
- Use 2-pass cellular automata on a 3x3 chunk context window (24x24 cells) to compute smooth zone assignments
- Feed results into existing per-cell biome resolution in `_generateMineMap`
- Keep deterministic seeding: pre-compute smoothed zones before RNG-based mine placement to preserve save compatibility

**For the 5-cell max opening distance rule:**
- Implement in `GameBloc` as a validation step before calling `GameEngine.revealCell()`
- Use BFS from any revealed cell to check if target cell is within 5 steps of nearest opened cell
- No new library; `dart:collection` Queue (already imported) handles BFS

**For new achievement categories:**
- Keep within existing 4 categories: `progression`, `skill`, `collection`, `streak`
- Add a `secret` category for hidden achievements (add to `AchievementCategory` enum, handle in UI)
- Achievements triggered by `GameBloc` events: track in `AchievementsBloc` via `TrackAchievementProgress`

**For magnet boost visibility fix (red zone):**
- The `isTargeting` border in `CellWidget` uses hardcoded `0x00BCD4` (cyan)
- In Magma Fields (`cellColor: 0xD32F2F`), cyan-on-red passes AA contrast (~4.6:1 estimated)
- Problem is likely that the border is only 2px wide on a small cell — increase to 3px for red zone cells, or add an inner fill tint for magnetted cells

---

## Version Compatibility

| Package | Compatible With | Notes |
|---------|-----------------|-------|
| `flutter_animate` ^4.5.2 | Dart >=3.0, Flutter >=3.10 | Already in project; no change |
| `confetti` ^0.8.0 | Flutter SDK, vector_math ^2.1.4 | Not recommended for this milestone |
| `Color.computeLuminance()` | All Flutter versions | Part of `dart:ui` since Flutter 1.x |
| Dart `dart:math` Random | Dart 3.11+ | Already used in `GameEngine` |

---

## Installation

No new packages to install for the recommended approach.

If `confetti` is later required for richer celebration effects:

```yaml
# pubspec.yaml
dependencies:
  confetti: ^0.8.0
```

```bash
flutter pub get
```

---

## Sources

- [fast_noise on pub.dev](https://pub.dev/packages/fast_noise) — version 2.0.0, Dart SDK >=2.12, last updated July 2023. MEDIUM confidence (pub.dev verified, Dart 3 compatibility unconfirmed).
- [open_simplex_noise on pub.dev](https://pub.dev/packages/open_simplex_noise) — version 2.3.1, last updated July 2021. LOW confidence for active use (unmaintained).
- [confetti on pub.dev](https://pub.dev/packages/confetti) — version 0.8.0, published Sept 2024. HIGH confidence (actively maintained, pub.dev verified).
- [flutter_animate on pub.dev](https://pub.dev/packages/flutter_animate) — version 4.5.2, last published Nov 2024. HIGH confidence (actively maintained, already in project).
- [Color.computeLuminance() — Flutter API docs](https://api.flutter.dev/flutter/dart-ui/Color/computeLuminance.html) — WCAG 2.0-correct implementation, part of `dart:ui`. HIGH confidence (official Flutter documentation).
- [Cellular Automata Method for Cave Generation — RogueBasin](https://www.roguebasin.com/index.php/Cellular_Automata_Method_for_Generating_Random_Cave-Like_Levels) — B5/S5 smoothing rule, 2-4 pass recommendation. HIGH confidence (canonical procedural generation reference).
- [Building WCAG-Compliant Flutter Components — DEV Community](https://dev.to/zoegilbert/building-wcag-compliant-flutter-components-automating-contrast-calculations-56h2) — confirms manual ITU-R formula approach; `computeLuminance()` cross-validated. MEDIUM confidence (community article, formula verified against W3C spec).
- [Add achievements and leaderboards — Flutter docs](https://docs.flutter.dev/cookbook/games/achievements-leaderboard) — confirms incremental achievement pattern and Hive/BLoC storage approach. HIGH confidence (official Flutter documentation).

---

*Stack research for: MineCrawler 1.1 milestone — organic generation, contrast, achievements, celebration UI*
*Researched: 2026-03-24*
