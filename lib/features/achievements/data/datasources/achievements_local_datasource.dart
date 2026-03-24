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

    // ── NEW ACHIEVEMENTS ──

    // Progression
    Achievement(
      id: 'reach_magma_fields',
      title: 'Playing with Fire',
      description: 'Reach the Magma Fields (Zone 4)',
      category: AchievementCategory.progression,
      iconName: 'local_fire_department',
      targetValue: 1,
    ),
    Achievement(
      id: 'reach_deep_abyss',
      title: 'Into the Void',
      description: 'Reach the Deep Abyss (Zone 6)',
      category: AchievementCategory.progression,
      iconName: 'dark_mode',
      targetValue: 1,
    ),

    // Skill
    Achievement(
      id: 'streak_100',
      title: 'Legendary Streak',
      description: 'Reach a 100-cell streak',
      category: AchievementCategory.skill,
      iconName: 'bolt',
      targetValue: 100,
    ),
    Achievement(
      id: 'score_10000',
      title: 'High Roller',
      description: 'Score 10,000 points in a single run',
      category: AchievementCategory.skill,
      iconName: 'emoji_events',
      targetValue: 10000,
    ),
    Achievement(
      id: 'score_50000',
      title: 'Score Legend',
      description: 'Score 50,000 points in a single run',
      category: AchievementCategory.skill,
      iconName: 'workspace_premium',
      targetValue: 50000,
    ),
    Achievement(
      id: 'no_damage_zone3',
      title: 'Ghost Walker',
      description: 'Reach Zone 3 without taking any damage',
      category: AchievementCategory.skill,
      iconName: 'security',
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

    // Collection
    Achievement(
      id: 'collect_200_loot',
      title: 'Treasure Hunter',
      description: 'Collect 200 total loot items across all runs',
      category: AchievementCategory.collection,
      iconName: 'backpack',
      targetValue: 200,
    ),
    Achievement(
      id: 'reveal_5000_cells',
      title: 'Land Surveyor',
      description: 'Reveal 5,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'explore',
      targetValue: 5000,
    ),
    Achievement(
      id: 'reveal_25000_cells',
      title: 'World Explorer',
      description: 'Reveal 25,000 cells across all runs',
      category: AchievementCategory.collection,
      iconName: 'public',
      targetValue: 25000,
    ),
    Achievement(
      id: 'earn_5000_coins',
      title: 'Coin Collector',
      description: 'Earn 5,000 total coins across all runs',
      category: AchievementCategory.collection,
      iconName: 'monetization_on',
      targetValue: 5000,
    ),

    // Weekly challenge streak
    Achievement(
      id: 'weekly_3_week',
      title: 'Weekly Regular',
      description: 'Complete the weekly challenge 3 weeks in a row',
      category: AchievementCategory.streak,
      iconName: 'event_repeat',
      targetValue: 3,
    ),
    Achievement(
      id: 'weekly_8_week',
      title: 'Monthly Dedication',
      description: 'Complete the weekly challenge 8 weeks in a row',
      category: AchievementCategory.streak,
      iconName: 'verified',
      targetValue: 8,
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
    achievements[index] = achievement.copyWith(
      progress: progress,
      isUnlocked: progress >= achievement.targetValue,
      unlockedAt: progress >= achievement.targetValue ? DateTime.now() : null,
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
