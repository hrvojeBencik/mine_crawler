import 'package:flutter/material.dart';
import 'cell.dart';

class BiomeConfig {
  final int zone;
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color cellColor;
  final Color cellRevealedColor;
  final IconData icon;
  final double mineDensity;
  final int scoreMultiplier;
  final int innerRadius;
  final int outerRadius;
  final Map<LootType, double> lootSpawnRates;
  final double hotCellChance;
  final double shadowMineChance;
  final double mineClusterChance;
  final int fogCreepSeconds;

  const BiomeConfig({
    required this.zone,
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.cellColor,
    required this.cellRevealedColor,
    required this.icon,
    required this.mineDensity,
    required this.scoreMultiplier,
    required this.innerRadius,
    required this.outerRadius,
    required this.lootSpawnRates,
    this.hotCellChance = 0.0,
    this.shadowMineChance = 0.0,
    this.mineClusterChance = 0.0,
    this.fogCreepSeconds = 45,
  });

  static List<BiomeConfig> get all => [
    grasslands,
    dustlands,
    crystalCaves,
    magmaFields,
    theAbyss,
    deepAbyss,
  ];

  /// Neutral biome for classic finite boards — no green tint.
  static const classic = BiomeConfig(
    zone: 0,
    name: 'Classic',
    primaryColor: Color(0xFF546E7A),
    secondaryColor: Color(0xFF78909C),
    cellColor: Color(0xFF455A64),
    cellRevealedColor: Color(0xFF1C2830),
    icon: Icons.grid_on,
    mineDensity: 0.0,
    scoreMultiplier: 1,
    innerRadius: 0,
    outerRadius: 0,
    lootSpawnRates: {},
  );

  static BiomeConfig forZone(int zone) {
    if (zone <= 0) return grasslands;
    if (zone == 1) return grasslands;
    if (zone == 2) return dustlands;
    if (zone == 3) return crystalCaves;
    if (zone == 4) return magmaFields;
    if (zone == 5) return theAbyss;
    return BiomeConfig(
      zone: zone,
      name: 'Deep Abyss ${zone - 5}',
      primaryColor: const Color(0xFF1A1A2E),
      secondaryColor: const Color(0xFF16213E),
      cellColor: const Color(0xFF1A1A2E),
      cellRevealedColor: const Color(0xFF0F0F1E),
      icon: Icons.whatshot,
      mineDensity: 0.35 + (zone - 5) * 0.02,
      scoreMultiplier: zone,
      innerRadius: 100 + (zone - 6) * 25,
      outerRadius: 100 + (zone - 5) * 25,
      lootSpawnRates: const {
        LootType.scanner: 0.005,
        LootType.shield: 0.02,
        LootType.medkit: 0.022,
        LootType.magnet: 0.01,
        LootType.doubleScore: 0.015,
        LootType.scoreGem: 0.008,
        LootType.coins: 0.015,
      },
      hotCellChance: 0.15,
      shadowMineChance: 0.15,
      mineClusterChance: 0.40,
      fogCreepSeconds: 15,
    );
  }

  static const grasslands = BiomeConfig(
    zone: 1,
    name: 'Grasslands',
    primaryColor: Color(0xFF4CAF50),
    secondaryColor: Color(0xFF81C784),
    cellColor: Color(0xFF388E3C),
    cellRevealedColor: Color(0xFF0E2E14),
    icon: Icons.grass,
    mineDensity: 0.20,
    scoreMultiplier: 1,
    innerRadius: 0,
    outerRadius: 15,
    lootSpawnRates: {
      LootType.scanner: 0.015,
      LootType.shield: 0.01,
      LootType.medkit: 0.01,
      LootType.magnet: 0.005,
      LootType.doubleScore: 0.005,
      LootType.scoreGem: 0.02,
      LootType.coins: 0.03,
    },
    fogCreepSeconds: 45,
  );

  static const dustlands = BiomeConfig(
    zone: 2,
    name: 'Dustlands',
    primaryColor: Color(0xFFFF9800),
    secondaryColor: Color(0xFFFFB74D),
    cellColor: Color(0xFF9E8072),
    cellRevealedColor: Color(0xFF2E1F18),
    icon: Icons.terrain,
    mineDensity: 0.24,
    scoreMultiplier: 2,
    innerRadius: 16,
    outerRadius: 30,
    lootSpawnRates: {
      LootType.scanner: 0.012,
      LootType.shield: 0.012,
      LootType.medkit: 0.012,
      LootType.magnet: 0.007,
      LootType.doubleScore: 0.007,
      LootType.scoreGem: 0.015,
      LootType.coins: 0.025,
    },
    fogCreepSeconds: 35,
  );

  static const crystalCaves = BiomeConfig(
    zone: 3,
    name: 'Crystal Caves',
    primaryColor: Color(0xFF7C4DFF),
    secondaryColor: Color(0xFFB388FF),
    cellColor: Color(0xFF5E35B1),
    cellRevealedColor: Color(0xFF1A0E40),
    icon: Icons.diamond,
    mineDensity: 0.28,
    scoreMultiplier: 3,
    innerRadius: 31,
    outerRadius: 50,
    lootSpawnRates: {
      LootType.scanner: 0.01,
      LootType.shield: 0.015,
      LootType.medkit: 0.015,
      LootType.magnet: 0.01,
      LootType.doubleScore: 0.01,
      LootType.scoreGem: 0.015,
      LootType.coins: 0.025,
    },
    mineClusterChance: 0.15,
    fogCreepSeconds: 30,
  );

  static const magmaFields = BiomeConfig(
    zone: 4,
    name: 'Magma Fields',
    primaryColor: Color(0xFFF44336),
    secondaryColor: Color(0xFFEF5350),
    cellColor: Color(0xFFD32F2F),
    cellRevealedColor: Color(0xFF3B0000),
    icon: Icons.local_fire_department,
    mineDensity: 0.31,
    scoreMultiplier: 4,
    innerRadius: 51,
    outerRadius: 75,
    lootSpawnRates: {
      LootType.scanner: 0.01,
      LootType.shield: 0.018,
      LootType.medkit: 0.018,
      LootType.magnet: 0.01,
      LootType.doubleScore: 0.012,
      LootType.scoreGem: 0.01,
      LootType.coins: 0.02,
    },
    hotCellChance: 0.08,
    mineClusterChance: 0.25,
    fogCreepSeconds: 25,
  );

  static const theAbyss = BiomeConfig(
    zone: 5,
    name: 'The Abyss',
    primaryColor: Color(0xFF263238),
    secondaryColor: Color(0xFF455A64),
    cellColor: Color(0xFF37474F),
    cellRevealedColor: Color(0xFF0D1418),
    icon: Icons.visibility_off,
    mineDensity: 0.35,
    scoreMultiplier: 5,
    innerRadius: 76,
    outerRadius: 100,
    lootSpawnRates: {
      LootType.scanner: 0.008,
      LootType.shield: 0.02,
      LootType.medkit: 0.02,
      LootType.magnet: 0.012,
      LootType.doubleScore: 0.015,
      LootType.scoreGem: 0.01,
      LootType.coins: 0.02,
    },
    hotCellChance: 0.12,
    shadowMineChance: 0.10,
    mineClusterChance: 0.35,
    fogCreepSeconds: 20,
  );

  static const deepAbyss = BiomeConfig(
    zone: 6,
    name: 'Deep Abyss',
    primaryColor: Color(0xFF1A1A2E),
    secondaryColor: Color(0xFF16213E),
    cellColor: Color(0xFF1A1A2E),
    cellRevealedColor: Color(0xFF0F0F1E),
    icon: Icons.whatshot,
    mineDensity: 0.37,
    scoreMultiplier: 6,
    innerRadius: 101,
    outerRadius: 125,
    lootSpawnRates: {
      LootType.scanner: 0.005,
      LootType.shield: 0.02,
      LootType.medkit: 0.022,
      LootType.magnet: 0.01,
      LootType.doubleScore: 0.015,
      LootType.scoreGem: 0.008,
      LootType.coins: 0.015,
    },
    hotCellChance: 0.15,
    shadowMineChance: 0.15,
    mineClusterChance: 0.40,
    fogCreepSeconds: 15,
  );

  /// Coin value per pickup scales with zone difficulty.
  static int coinValueForZone(int zone) {
    return switch (zone) {
      1 => 10,
      2 => 20,
      3 => 35,
      4 => 50,
      5 => 75,
      _ => 100,
    };
  }
}
