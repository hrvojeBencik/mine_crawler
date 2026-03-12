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
