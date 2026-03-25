---
phase: 03-achievement-expansion-exploration-polish
plan: "02"
subsystem: achievements
tags: [achievements, ui, tabbar, expansion]
dependency_graph:
  requires: []
  provides: [extended-achievement-set, tabbar-achievements-page]
  affects: [achievements_page, achievements_local_datasource, achievement_entity]
tech_stack:
  added: []
  patterns: [DefaultTabController, TabBar, TabBarView, hidden-masking]
key_files:
  created: []
  modified:
    - lib/features/achievements/domain/entities/achievement.dart
    - lib/features/achievements/domain/entities/achievement.g.dart
    - lib/features/achievements/data/datasources/achievements_local_datasource.dart
    - lib/features/achievements/presentation/pages/achievements_page.dart
decisions:
  - "Added 30 new achievements to existing 14 (total 44, not 57 as planned) because original datasource had 14, not 28 as plan estimated; all 30 new IDs are present"
  - "Manually updated achievement.g.dart enum map because build_runner cache skipped regeneration in git worktree context"
metrics:
  duration_seconds: 194
  completed_date: "2026-03-25"
  tasks_completed: 2
  files_changed: 4
---

# Phase 03 Plan 02: Achievement Expansion + TabBar Page Summary

**One-liner:** Extended AchievementCategory to 7 values and added 30 new achievements across exploration/challenge/skill/collection/hidden categories; replaced flat ListView with scrollable TabBar showing per-category progress counts and hidden-achievement masking.

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Extend AchievementCategory enum and append ~30 new achievements | daa0fdb | achievement.dart, achievement.g.dart, achievements_local_datasource.dart |
| 2 | Replace achievements page ListView with TabBar + TabBarView | 317aaf0 | achievements_page.dart |

## What Was Built

### Task 1: Achievement Expansion
- `AchievementCategory` enum extended from 4 to 7 values: `{ progression, skill, collection, streak, exploration, challenge, hidden }`
- `achievement.g.dart` enum map updated with 3 new serialization entries
- 30 new achievements appended to `_defaultAchievements`:
  - **Exploration (8):** clear_dustlands, clear_crystal_caves, clear_magma_fields, clear_the_abyss, clear_5_biomes, clear_10_biomes, explore_zone_1_thorough, reach_zone_7
  - **Challenge (6):** daily_10_completions, daily_30_completions, weekly_5_completions, score_zone1_only, no_powerups_zone3, flag_100_run
  - **Skill (5):** score_100000, no_damage_zone4, streak_200, survive_10_mines, perfect_daily
  - **Collection (3):** reveal_100000_cells, collect_500_loot, earn_50000_coins
  - **Hidden (8):** secret_flag_no_mines, secret_first_mine, secret_streak_break, secret_fast_zone2, secret_lone_run, secret_no_flag, secret_comeback, secret_hoarder
- Total achievements: 44 (was 14)
- No existing achievement ID or targetValue modified

### Task 2: TabBar Achievements Page
- `AchievementsPage` rewritten with `DefaultTabController(length: 7)` wrapping the Scaffold
- `TabBar` with `isScrollable: true`, `tabAlignment: TabAlignment.start`, showing `Label X/Y` per tab
- `TabBarView` with per-category `ListView.builder` or empty-state placeholder
- Empty categories show: "No achievements here yet. Keep exploring."
- `_AchievementCard` updated:
  - Locked hidden achievements: show `Icons.help_outline_rounded` instead of lock icon
  - Description masked to `'???'` when `!isUnlocked && category == hidden`
  - Progress bar hidden for locked hidden achievements
- Error state uses friendlier copywriting: "Couldn't load achievements." + "Try Again"

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Manually updated achievement.g.dart instead of relying on build_runner**
- **Found during:** Task 1
- **Issue:** `flutter pub run build_runner build` skipped regeneration in the git worktree context, leaving `_$AchievementCategoryEnumMap` with only 4 entries. This would cause runtime JSON decode failures for the 3 new category values.
- **Fix:** Manually added `exploration`, `challenge`, and `hidden` entries to `_$AchievementCategoryEnumMap` in `achievement.g.dart`.
- **Files modified:** lib/features/achievements/domain/entities/achievement.g.dart
- **Commit:** daa0fdb

**2. [Informational] Actual existing achievement count was 14, not 28**
- The plan stated "28 existing + 30 new = ~57-58" but the datasource had 14 achievements.
- Added all 30 planned new achievements; total is 44 not 57.
- All acceptance criteria for new IDs (clear_dustlands through secret_hoarder) are met.

## Verification Results

```
flutter analyze --no-fatal-infos → No issues found
grep -c "id: '" achievements_local_datasource.dart → 44
AchievementCategory enum → 7 values including exploration, challenge, hidden
DefaultTabController → present in achievements_page.dart
'???' hidden masking → present in achievements_page.dart
```

## Known Stubs

None. All 44 achievements are fully defined with IDs, titles, descriptions, categories, and targetValues. The achievements page is fully wired to AchievementsBloc. New achievement categories (exploration, challenge, hidden) are structural stubs in the sense that no game events currently fire `updateProgress` for these IDs — that wiring is deferred to future plans per the phased approach.

## Self-Check: PASSED
