import 'package:flutter/material.dart';
import 'biome_config.dart';

/// Hardened biome configurations for Hardcore Mode.
/// Zone 1 starts at Crystal Caves difficulty (Zone 3 normal).
/// No loot spawns, no power-ups.
class HardcoreBiome {
  HardcoreBiome._();

  static BiomeConfig forZone(int zone) {
    if (zone <= 0) return _zone1;
    if (zone == 1) return _zone1;
    if (zone == 2) return _zone2;
    if (zone == 3) return _zone3;
    if (zone == 4) return _zone4;
    if (zone == 5) return _zone5;
    // Zone 6+: deep abyss with escalating difficulty
    return BiomeConfig(
      zone: zone,
      name: 'Deep Abyss ${zone - 5}',
      primaryColor: const Color(0xFF1A1A2E),
      secondaryColor: const Color(0xFF16213E),
      cellColor: const Color(0xFF1A1A2E),
      cellRevealedColor: const Color(0xFF0F0F1E),
      icon: Icons.whatshot,
      mineDensity: (0.37 + (zone - 5) * 0.02).clamp(0.0, 0.50),
      scoreMultiplier: zone,
      innerRadius: 100 + (zone - 6) * 25,
      outerRadius: 100 + (zone - 5) * 25,
      lootSpawnRates: const {},
      hotCellChance: 0.18,
      shadowMineChance: 0.18,
      mineClusterChance: 0.45,
      fogCreepSeconds: 12,
    );
  }

  /// Zone 1 Hardcore: 28% density, clusters, no shadow/hot (fair start)
  static const _zone1 = BiomeConfig(
    zone: 1,
    name: 'Grasslands',
    primaryColor: Color(0xFF4CAF50),
    secondaryColor: Color(0xFF81C784),
    cellColor: Color(0xFF388E3C),
    cellRevealedColor: Color(0xFF0E2E14),
    icon: Icons.grass,
    mineDensity: 0.28,
    scoreMultiplier: 1,
    innerRadius: 0,
    outerRadius: 15,
    lootSpawnRates: {},
    mineClusterChance: 0.15,
    fogCreepSeconds: 25,
  );

  /// Zone 2 Hardcore: higher density + clusters, no shadow/hot yet
  static const _zone2 = BiomeConfig(
    zone: 2,
    name: 'Dustlands',
    primaryColor: Color(0xFFFF9800),
    secondaryColor: Color(0xFFFFB74D),
    cellColor: Color(0xFF9E8072),
    cellRevealedColor: Color(0xFF2E1F18),
    icon: Icons.terrain,
    mineDensity: 0.31,
    scoreMultiplier: 2,
    innerRadius: 16,
    outerRadius: 30,
    lootSpawnRates: {},
    mineClusterChance: 0.25,
    fogCreepSeconds: 20,
  );

  /// Zone 3 Hardcore: shifted +2 from normal zone 3
  static const _zone3 = BiomeConfig(
    zone: 3,
    name: 'Crystal Caves',
    primaryColor: Color(0xFF7C4DFF),
    secondaryColor: Color(0xFFB388FF),
    cellColor: Color(0xFF5E35B1),
    cellRevealedColor: Color(0xFF1A0E40),
    icon: Icons.diamond,
    mineDensity: 0.35,
    scoreMultiplier: 3,
    innerRadius: 31,
    outerRadius: 50,
    lootSpawnRates: {},
    mineClusterChance: 0.35,
    shadowMineChance: 0.12,
    hotCellChance: 0.12,
    fogCreepSeconds: 18,
  );

  /// Zone 4 Hardcore: near Abyss difficulty
  static const _zone4 = BiomeConfig(
    zone: 4,
    name: 'Magma Fields',
    primaryColor: Color(0xFFF44336),
    secondaryColor: Color(0xFFEF5350),
    cellColor: Color(0xFFD32F2F),
    cellRevealedColor: Color(0xFF3B0000),
    icon: Icons.local_fire_department,
    mineDensity: 0.37,
    scoreMultiplier: 4,
    innerRadius: 51,
    outerRadius: 75,
    lootSpawnRates: {},
    hotCellChance: 0.15,
    shadowMineChance: 0.15,
    mineClusterChance: 0.40,
    fogCreepSeconds: 15,
  );

  /// Zone 5 Hardcore: Deep Abyss territory
  static const _zone5 = BiomeConfig(
    zone: 5,
    name: 'The Abyss',
    primaryColor: Color(0xFF263238),
    secondaryColor: Color(0xFF455A64),
    cellColor: Color(0xFF37474F),
    cellRevealedColor: Color(0xFF0D1418),
    icon: Icons.visibility_off,
    mineDensity: 0.39,
    scoreMultiplier: 5,
    innerRadius: 76,
    outerRadius: 100,
    lootSpawnRates: {},
    hotCellChance: 0.18,
    shadowMineChance: 0.18,
    mineClusterChance: 0.45,
    fogCreepSeconds: 12,
  );
}
