import 'package:flutter/material.dart';
import 'power_up.dart';

enum RunBoostType {
  scanner(
    label: 'Scanner',
    cost: 200,
    icon: Icons.radar_rounded,
    color: Color(0xFF00E5FF),
    description: 'Start with a Scanner',
  ),
  shield(
    label: 'Shield',
    cost: 400,
    icon: Icons.shield_rounded,
    color: Color(0xFF448AFF),
    description: 'Start with Shield active',
  ),
  medkit(
    label: 'Medkit',
    cost: 300,
    icon: Icons.healing_rounded,
    color: Color(0xFF4CAF50),
    description: 'Start with a Medkit',
  ),
  doubleScore(
    label: '2x Score',
    cost: 500,
    icon: Icons.double_arrow_rounded,
    color: Color(0xFFFFD700),
    description: '2x score for 60 seconds',
  );

  const RunBoostType({
    required this.label,
    required this.cost,
    required this.icon,
    required this.color,
    required this.description,
  });

  final String label;
  final int cost;
  final IconData icon;
  final Color color;
  final String description;

  PowerUpType? get asPowerUp => switch (this) {
    RunBoostType.scanner => PowerUpType.scanner,
    RunBoostType.shield => PowerUpType.shield,
    RunBoostType.medkit => PowerUpType.medkit,
    RunBoostType.doubleScore => null,
  };
}
