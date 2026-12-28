import 'package:flutter/material.dart';

enum UpgradeType {
  coinMagnet(
    id: 'coin_magnet',
    name: 'Gold Rush',
    description: 'Earn more coins from every run and loot pickup.',
    icon: Icons.monetization_on_rounded,
    color: Color(0xFFFFD700),
    maxLevel: 5,
    baseCost: 300,
    costStep: 350,
  ),
  luckyFinder(
    id: 'lucky_finder',
    name: 'Lucky Finder',
    description: 'Increases hidden loot & power-up spawn rate.',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFE040FB),
    maxLevel: 5,
    baseCost: 350,
    costStep: 400,
  ),
  extraArmor(
    id: 'extra_armor',
    name: 'Reinforced Heart',
    description: 'Start Endless runs with +1 max HP at Lv3 and Lv5.',
    icon: Icons.favorite_rounded,
    color: Color(0xFFFF5252),
    maxLevel: 5,
    baseCost: 500,
    costStep: 500,
  ),
  scannerBoost(
    id: 'scanner_boost',
    name: 'Wide Scanner',
    description: 'Bonus score per scanned cell; expands to 5×5 at Lv3+.',
    icon: Icons.radar_rounded,
    color: Color(0xFF00E5FF),
    maxLevel: 5,
    baseCost: 400,
    costStep: 450,
  ),
  doubleScoreMastery(
    id: 'double_score_mastery',
    name: 'Score Surge',
    description: 'Adds +3 extra moves to every Double Score power-up.',
    icon: Icons.double_arrow_rounded,
    color: Color(0xFF69F0AE),
    maxLevel: 5,
    baseCost: 300,
    costStep: 350,
  );

  const UpgradeType({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.maxLevel,
    required this.baseCost,
    required this.costStep,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final int maxLevel;
  final int baseCost;
  final int costStep;

  /// Cost to upgrade from [currentLevel] to [currentLevel + 1].
  int costForNextLevel(int currentLevel) {
    if (currentLevel >= maxLevel) return 0;
    return baseCost + currentLevel * costStep;
  }

  /// Human-readable effect summary at [level].
  String effectLabel(int level) {
    return switch (this) {
      UpgradeType.coinMagnet => '+${level * 10}% coins',
      UpgradeType.luckyFinder => '+${level * 12}% loot rate',
      UpgradeType.extraArmor =>
        level >= 5 ? '+2 max HP' : (level >= 3 ? '+1 max HP' : '+0 max HP (Lv3: +1)'),
      UpgradeType.scannerBoost =>
        level >= 3 ? '5×5 sweep · +${level * 5} pts' : '3×3 sweep · +${level * 5} pts',
      UpgradeType.doubleScoreMastery => '${15 + level * 3} moves (×2)',
    };
  }
}
