import 'package:flutter/material.dart';

class StreakReward {
  final int requiredDays;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const StreakReward({
    required this.requiredDays,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  static const List<StreakReward> all = [
    StreakReward(
      requiredDays: 3,
      title: 'Committed Crawler',
      description: 'Free Scanner power-up at run start',
      icon: Icons.radar_rounded,
      color: Color(0xFF00E5FF),
    ),
    StreakReward(
      requiredDays: 7,
      title: 'Weekly Warrior',
      description: 'Start each run with a Shield active',
      icon: Icons.shield_rounded,
      color: Color(0xFF448AFF),
    ),
    StreakReward(
      requiredDays: 14,
      title: 'Dedicated Explorer',
      description: 'Unlock the Retro cell skin',
      icon: Icons.palette_rounded,
      color: Color(0xFFFFB74D),
    ),
    StreakReward(
      requiredDays: 30,
      title: 'Iron Discipline',
      description: 'Permanent +10% score bonus',
      icon: Icons.military_tech_rounded,
      color: Color(0xFFFFD700),
    ),
  ];
}
