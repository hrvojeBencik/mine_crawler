import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/achievement.dart';

@lazySingleton
class AchievementsLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const String _achievementsKey = 'achievements_progress';

  /// Mine Crawler achievements from game spec
  static const List<Achievement> _defaultAchievements = [
    // Progression
    Achievement(
      id: 'first_crawl',
      title: 'First Steps',
      description: 'Complete your first run',
      category: AchievementCategory.progression,
      iconName: 'footprint',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_dustlands',
      title: 'Dust Devil',
      description: 'Reach the Dustlands (Zone 2)',
      category: AchievementCategory.progression,
      iconName: 'terrain',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_crystal_caves',
      title: 'Crystal Clear',
      description: 'Reach the Crystal Caves (Zone 3)',
      category: AchievementCategory.progression,
      iconName: 'diamond',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_the_abyss',
      title: 'Stare Into the Abyss',
      description: 'Reach The Abyss (Zone 5)',
      category: AchievementCategory.progression,
      iconName: 'visibility_off',
      targetValue: 1,
    ),

    // Skill
    Achievement(
      id: 'streak_10',
      title: 'On a Roll',
      description: 'Reach a 10-cell streak',
      category: AchievementCategory.skill,
      iconName: 'local_fire_department',
      targetValue: 10,
    ),
    Achievement(
      id: 'streak_25',
      title: 'Unstoppable',
      description: 'Reach a 25-cell streak',
      category: AchievementCategory.skill,
      iconName: 'whatshot',
      targetValue: 25,
    ),
    Achievement(
      id: 'streak_50',
      title: 'Mine Whisperer',
      description: 'Reach a 50-cell streak',
      category: AchievementCategory.skill,
      iconName: 'auto_awesome',
      targetValue: 50,
    ),
    Achievement(
      id: 'no_damage_zone2',
      title: 'Untouchable',
      description: 'Reach Zone 2 without taking any damage',
      category: AchievementCategory.skill,
      iconName: 'shield',
      targetValue: 1,
    ),

    // Collection
    Achievement(
      id: 'collect_50_loot',
      title: 'Hoarder',
      description: 'Collect 50 total loot items across all runs',
      category: AchievementCategory.collection,
      iconName: 'inventory_2',
      targetValue: 50,
    ),
    Achievement(
      id: 'use_all_powerups',
      title: 'Full Arsenal',
      description: 'Use every type of power-up at least once',
      category: AchievementCategory.collection,
      iconName: 'stars',
      targetValue: 5,
    ),
    Achievement(
      id: 'reveal_1000_cells',
      title: 'Cartographer',
      description: 'Reveal 1,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'map',
      targetValue: 1000,
    ),

    // Streak
    Achievement(
      id: 'daily_3_day',
      title: 'Committed Crawler',
      description: 'Play the daily challenge 3 days in a row',
      category: AchievementCategory.streak,
      iconName: 'calendar_today',
      targetValue: 3,
    ),
    Achievement(
      id: 'daily_7_day',
      title: 'Weekly Warrior',
      description: 'Play the daily challenge 7 days in a row',
      category: AchievementCategory.streak,
      iconName: 'date_range',
      targetValue: 7,
    ),
    Achievement(
      id: 'daily_30_day',
      title: 'Iron Discipline',
      description: 'Play the daily challenge 30 days in a row',
      category: AchievementCategory.streak,
      iconName: 'military_tech',
      targetValue: 30,
    ),

    // ── PHASE 3: EXPLORATION ──
    Achievement(
      id: 'clear_dustlands',
      title: 'Dust Survivor',
      description: 'Fully clear the Dustlands biome',
      category: AchievementCategory.exploration,
      iconName: 'terrain',
      targetValue: 1,
    ),
    Achievement(
      id: 'clear_crystal_caves',
      title: 'Crystal Conqueror',
      description: 'Clear the Crystal Caves biome',
      category: AchievementCategory.exploration,
      iconName: 'diamond',
      targetValue: 1,
    ),
    Achievement(
      id: 'clear_magma_fields',
      title: 'Fire Walker',
      description: 'Clear the Magma Fields biome',
      category: AchievementCategory.exploration,
      iconName: 'local_fire_department',
      targetValue: 1,
    ),
    Achievement(
      id: 'clear_the_abyss',
      title: 'Void Touched',
      description: 'Clear The Abyss biome',
      category: AchievementCategory.exploration,
      iconName: 'visibility_off',
      targetValue: 1,
    ),
    Achievement(
      id: 'clear_5_biomes',
      title: 'Relentless Explorer',
      description: 'Clear 5 different biomes across any runs',
      category: AchievementCategory.exploration,
      iconName: 'explore',
      targetValue: 5,
    ),
    Achievement(
      id: 'clear_10_biomes',
      title: 'Biome Conqueror',
      description: 'Clear 10 biomes across all runs',
      category: AchievementCategory.exploration,
      iconName: 'public',
      targetValue: 10,
    ),
    Achievement(
      id: 'explore_zone_1_thorough',
      title: 'Grasslands Graduate',
      description: 'Reveal 80% of Grasslands cells in a single run',
      category: AchievementCategory.exploration,
      iconName: 'grass',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_zone_7',
      title: 'Beyond the Void',
      description: 'Reach Deep Abyss 2 (Zone 7)',
      category: AchievementCategory.exploration,
      iconName: 'rocket_launch',
      targetValue: 1,
    ),

    // ── PHASE 3: CHALLENGE ──
    Achievement(
      id: 'daily_10_completions',
      title: 'Daily Devotee',
      description: 'Complete 10 daily challenges',
      category: AchievementCategory.challenge,
      iconName: 'today',
      targetValue: 10,
    ),
    Achievement(
      id: 'daily_30_completions',
      title: 'Challenge Master',
      description: 'Complete 30 daily challenges',
      category: AchievementCategory.challenge,
      iconName: 'event_available',
      targetValue: 30,
    ),
    Achievement(
      id: 'weekly_5_completions',
      title: 'Weekly Warrior',
      description: 'Complete 5 weekly challenges',
      category: AchievementCategory.challenge,
      iconName: 'date_range',
      targetValue: 5,
    ),
    Achievement(
      id: 'score_zone1_only',
      title: 'Grasslands Legend',
      description: 'Score 5,000 points without leaving Zone 1',
      category: AchievementCategory.challenge,
      iconName: 'emoji_events',
      targetValue: 1,
    ),
    Achievement(
      id: 'no_powerups_zone3',
      title: 'Purist',
      description: 'Reach Zone 3 without using any power-ups',
      category: AchievementCategory.challenge,
      iconName: 'block',
      targetValue: 1,
    ),
    Achievement(
      id: 'flag_100_run',
      title: 'Flag Fanatic',
      description: 'Correctly flag 100 mines in one run',
      category: AchievementCategory.challenge,
      iconName: 'flag',
      targetValue: 1,
    ),

    // ── PHASE 3: SKILL (expand existing category) ──
    Achievement(
      id: 'score_100000',
      title: 'Point Millionaire',
      description: 'Score 100,000 points in a single run',
      category: AchievementCategory.skill,
      iconName: 'stars',
      targetValue: 1,
    ),
    Achievement(
      id: 'no_damage_zone4',
      title: 'Iron Crawler',
      description: 'Reach Zone 4 without taking any damage',
      category: AchievementCategory.skill,
      iconName: 'shield',
      targetValue: 1,
    ),
    Achievement(
      id: 'streak_200',
      title: 'Legendary Streak II',
      description: 'Reach a 200-cell reveal streak',
      category: AchievementCategory.skill,
      iconName: 'bolt',
      targetValue: 1,
    ),
    Achievement(
      id: 'survive_10_mines',
      title: 'Mine Magnet',
      description: 'Survive 10 mine hits in one run',
      category: AchievementCategory.skill,
      iconName: 'healing',
      targetValue: 1,
    ),
    Achievement(
      id: 'perfect_daily',
      title: 'Flawless Run',
      description: 'Complete a daily challenge without hitting any mines',
      category: AchievementCategory.skill,
      iconName: 'verified',
      targetValue: 1,
    ),

    // ── PHASE 3: COLLECTION (expand existing category) ──
    Achievement(
      id: 'reveal_100000_cells',
      title: 'Atlas',
      description: 'Reveal 100,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'map',
      targetValue: 100000,
    ),
    Achievement(
      id: 'collect_500_loot',
      title: 'Pack Rat',
      description: 'Collect 500 total loot items',
      category: AchievementCategory.collection,
      iconName: 'inventory_2',
      targetValue: 500,
    ),
    Achievement(
      id: 'earn_50000_coins',
      title: 'Gold Baron',
      description: 'Earn 50,000 coins across all runs',
      category: AchievementCategory.collection,
      iconName: 'paid',
      targetValue: 50000,
    ),

    // ── PHASE 3: HIDDEN (title shown, description shows '???' until unlocked) ──
    Achievement(
      id: 'secret_flag_no_mines',
      title: 'The Paranoid Crawler',
      description: 'Flag 20 cells in a run where none are mines',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_first_mine',
      title: 'First Blood',
      description: 'Hit a mine on the very first cell tapped',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_streak_break',
      title: 'Hubris',
      description: 'Reach a 50-streak then immediately hit a mine',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_fast_zone2',
      title: 'Speed Crawler',
      description: 'Reach Zone 2 within 2 minutes of run start',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_lone_run',
      title: 'The Hermit',
      description: 'Complete a daily challenge without using any power-ups',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_no_flag',
      title: 'Brave or Foolish',
      description: 'Reach Zone 3 without placing any flags',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_comeback',
      title: 'Against All Odds',
      description: 'Win a run after reaching 1 HP',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),
    Achievement(
      id: 'secret_hoarder',
      title: 'The Collector',
      description: 'Have 3 power-ups in inventory simultaneously',
      category: AchievementCategory.hidden,
      iconName: 'help_outline',
      targetValue: 1,
    ),

    // ── PHASE 3 GAP CLOSURE: 13 new achievements to reach 57 total ──

    // Progression (2 new, total becomes 7)
    Achievement(
      id: 'reach_magma_fields',
      title: 'Into the Fire',
      description: 'Reach the Magma Fields (Zone 4)',
      category: AchievementCategory.progression,
      iconName: 'whatshot',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_deep_abyss',
      title: 'Abyss Walker',
      description: 'Reach the Deep Abyss (Zone 6)',
      category: AchievementCategory.progression,
      iconName: 'nightlight',
      targetValue: 1,
    ),
    Achievement(
      id: 'complete_10_runs',
      title: 'Veteran Crawler',
      description: 'Complete 10 runs',
      category: AchievementCategory.progression,
      iconName: 'military_tech',
      targetValue: 10,
    ),

    // Skill (3 new, total becomes 12)
    Achievement(
      id: 'streak_100',
      title: 'Century Streak',
      description: 'Achieve a 100-cell reveal streak in a single run',
      category: AchievementCategory.skill,
      iconName: 'bolt',
      targetValue: 100,
    ),
    Achievement(
      id: 'no_damage_zone3',
      title: 'Crystal Perfection',
      description: 'Reach Zone 3 without hitting any mines',
      category: AchievementCategory.skill,
      iconName: 'shield',
      targetValue: 1,
    ),
    Achievement(
      id: 'flag_master',
      title: 'Flag Master',
      description: 'Correctly flag 50 mines in a single run',
      category: AchievementCategory.skill,
      iconName: 'flag',
      targetValue: 50,
    ),

    // Collection (4 new, total becomes 10)
    Achievement(
      id: 'collect_200_loot',
      title: 'Treasure Trove',
      description: 'Collect 200 loot items across all runs',
      category: AchievementCategory.collection,
      iconName: 'inventory_2',
      targetValue: 200,
    ),
    Achievement(
      id: 'reveal_5000_cells',
      title: 'Senior Cartographer',
      description: 'Reveal 5,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'map',
      targetValue: 5000,
    ),
    Achievement(
      id: 'reveal_25000_cells',
      title: 'Master Cartographer',
      description: 'Reveal 25,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'public',
      targetValue: 25000,
    ),
    Achievement(
      id: 'earn_5000_coins',
      title: 'Coin Hoarder',
      description: 'Earn 5,000 coins across all runs',
      category: AchievementCategory.collection,
      iconName: 'savings',
      targetValue: 5000,
    ),

    // Streak (2 new, total becomes 5)
    Achievement(
      id: 'weekly_3_week',
      title: 'Weekend Warrior',
      description: 'Complete weekly challenges 3 weeks in a row',
      category: AchievementCategory.streak,
      iconName: 'date_range',
      targetValue: 3,
    ),
    Achievement(
      id: 'weekly_8_week',
      title: 'Weekly Devotee',
      description: 'Complete weekly challenges 8 weeks in a row',
      category: AchievementCategory.streak,
      iconName: 'event_repeat',
      targetValue: 8,
    ),

    // Challenge (2 new, total becomes 8)
    Achievement(
      id: 'score_10000',
      title: 'Score Chaser',
      description: 'Score 10,000 points in a single run',
      category: AchievementCategory.challenge,
      iconName: 'trending_up',
      targetValue: 10000,
    ),
    Achievement(
      id: 'score_50000',
      title: 'High Roller',
      description: 'Score 50,000 points in a single run',
      category: AchievementCategory.challenge,
      iconName: 'leaderboard',
      targetValue: 50000,
    ),
  ];

  List<Achievement> getAchievements() {
    final data = _box.get(_achievementsKey);
    if (data == null) return List.from(_defaultAchievements);

    try {
      final saved = (jsonDecode(data as String) as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();

      return _defaultAchievements.map((achievement) {
        final savedData = saved.firstWhere(
          (s) => s['id'] == achievement.id,
          orElse: () => {},
        );
        if (savedData.isEmpty) return achievement;

        return achievement.copyWith(
          progress:
              (savedData['progress'] as num?)?.toDouble() ??
              achievement.progress,
          isUnlocked:
              (savedData['isUnlocked'] as bool?) ?? achievement.isUnlocked,
          unlockedAt: savedData['unlockedAt'] != null
              ? DateTime.parse(savedData['unlockedAt'] as String)
              : null,
        );
      }).toList();
    } catch (_) {
      return List.from(_defaultAchievements);
    }
  }

  Future<void> _save(List<Achievement> achievements) async {
    final data = achievements.map((a) => a.toJson()).toList();
    await _box.put(_achievementsKey, jsonEncode(data));
  }

  Future<void> updateProgress(String achievementId, double progress) async {
    final achievements = getAchievements();
    final index = achievements.indexWhere((a) => a.id == achievementId);
    if (index == -1) return;

    final achievement = achievements[index];
    final newProgress =
        progress > achievement.progress ? progress : achievement.progress;
    final wasUnlocked = achievement.isUnlocked;
    final nowUnlocked = newProgress >= achievement.targetValue;
    achievements[index] = achievement.copyWith(
      progress: newProgress,
      isUnlocked: nowUnlocked,
      unlockedAt: wasUnlocked
          ? achievement.unlockedAt // preserve original unlock timestamp
          : nowUnlocked
              ? DateTime.now()
              : null,
    );
    await _save(achievements);
  }

  Future<void> unlockAchievement(String achievementId) async {
    final achievements = getAchievements();
    final index = achievements.indexWhere((a) => a.id == achievementId);
    if (index == -1) return;

    achievements[index] = achievements[index].copyWith(
      isUnlocked: true,
      progress: achievements[index].targetValue,
      unlockedAt: DateTime.now(),
    );
    await _save(achievements);
  }
}
