import 'dart:math';

import 'package:flutter/material.dart';

enum DailyQuestType {
  revealCells,
  flagMines,
  reachZone,
  hitStreak,
  collectLoot,
  usePowerUps,
  scorePoints,
  playRuns,
}

class DailyQuest {
  final String id;
  final DailyQuestType type;
  final String title;
  final int target;
  final int rewardCoins;
  final IconData icon;
  final Color color;

  const DailyQuest({
    required this.id,
    required this.type,
    required this.title,
    required this.target,
    required this.rewardCoins,
    required this.icon,
    required this.color,
  });

  static const int bonusChestReward = 250;

  static const List<DailyQuest> pool = [
    DailyQuest(
      id: 'reveal_60',
      type: DailyQuestType.revealCells,
      title: 'Reveal 60 cells',
      target: 60,
      rewardCoins: 75,
      icon: Icons.grid_on_rounded,
      color: Color(0xFF4CAF50),
    ),
    DailyQuest(
      id: 'reveal_150',
      type: DailyQuestType.revealCells,
      title: 'Reveal 150 cells',
      target: 150,
      rewardCoins: 110,
      icon: Icons.grid_on_rounded,
      color: Color(0xFF4CAF50),
    ),
    DailyQuest(
      id: 'flag_10',
      type: DailyQuestType.flagMines,
      title: 'Flag 10 mines',
      target: 10,
      rewardCoins: 85,
      icon: Icons.flag_rounded,
      color: Color(0xFFFF5252),
    ),
    DailyQuest(
      id: 'reach_zone_2',
      type: DailyQuestType.reachZone,
      title: 'Reach Dustlands (Zone 2)',
      target: 2,
      rewardCoins: 90,
      icon: Icons.explore_rounded,
      color: Color(0xFFFF9800),
    ),
    DailyQuest(
      id: 'streak_12',
      type: DailyQuestType.hitStreak,
      title: 'Hit a 12-cell streak',
      target: 12,
      rewardCoins: 85,
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFFB74D),
    ),
    DailyQuest(
      id: 'loot_3',
      type: DailyQuestType.collectLoot,
      title: 'Collect 3 loot items',
      target: 3,
      rewardCoins: 80,
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFE040FB),
    ),
    DailyQuest(
      id: 'powerups_2',
      type: DailyQuestType.usePowerUps,
      title: 'Use 2 power-ups',
      target: 2,
      rewardCoins: 90,
      icon: Icons.bolt_rounded,
      color: Color(0xFF00E5FF),
    ),
    DailyQuest(
      id: 'score_2000',
      type: DailyQuestType.scorePoints,
      title: 'Score 2,000 points in a run',
      target: 2000,
      rewardCoins: 100,
      icon: Icons.star_rounded,
      color: Color(0xFFFFD700),
    ),
    DailyQuest(
      id: 'play_2_runs',
      type: DailyQuestType.playRuns,
      title: 'Complete 2 runs',
      target: 2,
      rewardCoins: 75,
      icon: Icons.play_circle_filled_rounded,
      color: Color(0xFF448AFF),
    ),
  ];

  /// Deterministically picks 3 distinct-type quests for a given UTC date.
  static List<DailyQuest> forDate(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final rng = Random(seed ^ 0x51A7);
    final shuffled = List<DailyQuest>.of(pool)..shuffle(rng);
    final picked = <DailyQuest>[];
    final seenTypes = <DailyQuestType>{};
    for (final q in shuffled) {
      if (seenTypes.add(q.type)) {
        picked.add(q);
        if (picked.length == 3) break;
      }
    }
    return picked;
  }
}
