import 'package:flutter/material.dart';

import '../../../../core/utils/contrast_utils.dart';

enum CellSkinId {
  classic,
  neon,
  retro,
  nature,
  crystal,
  ember,
  midnight,
  toxic,
  frozen,
  volcanic,
  golden,
  shadow,
  aurora,
  diamond,
}

enum SkinTier { free, common, rare, epic, legendary }

class CellSkin {
  final CellSkinId id;
  final String name;
  final String description;
  final int price;
  final SkinTier tier;
  final Color unrevealedColor;
  final Color revealedColor;
  final Color flagColor;
  final Color numberStyleVariant;
  final Color borderGlow;
  final bool hasParticles;

  const CellSkin({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.tier,
    required this.unrevealedColor,
    required this.revealedColor,
    required this.flagColor,
    required this.numberStyleVariant,
    required this.borderGlow,
    this.hasParticles = false,
  });

  static CellSkin get defaultSkin => all.first;

  static List<CellSkin> get all => const [
    // ── FREE ──
    CellSkin(
      id: CellSkinId.classic,
      name: 'Classic',
      description: 'The original green mine crawler theme.',
      price: 0,
      tier: SkinTier.free,
      unrevealedColor: Color(0xFF4CAF50),
      revealedColor: Color(0xFF1B5E20),
      flagColor: Color(0xFFFF5252),
      numberStyleVariant: Color(0xFFFFFFFF),
      borderGlow: Color(0xFF388E3C),
    ),

    // ── COMMON (500–750) ──
    CellSkin(
      id: CellSkinId.neon,
      name: 'Neon',
      description: 'Electric cyan glow from the digital frontier.',
      price: 500,
      tier: SkinTier.common,
      unrevealedColor: Color(0xFF00E5FF),
      revealedColor: Color(0xFF006064),
      flagColor: Color(0xFFFF4081),
      numberStyleVariant: Color(0xFF00E5FF),
      borderGlow: Color(0xFF00E5FF),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.retro,
      name: 'Retro',
      description: 'Warm amber tones with a pixelated feel.',
      price: 500,
      tier: SkinTier.common,
      unrevealedColor: Color(0xFFFFB74D),
      revealedColor: Color(0xFF3E2723),
      flagColor: Color(0xFFFF6F00),
      numberStyleVariant: Color(0xFFFFE0B2),
      borderGlow: Color(0xFFF57C00),
    ),
    CellSkin(
      id: CellSkinId.nature,
      name: 'Nature',
      description: 'Deep forest greens and earthy browns.',
      price: 750,
      tier: SkinTier.common,
      unrevealedColor: Color(0xFF2E7D32),
      revealedColor: Color(0xFF3E2723),
      flagColor: Color(0xFFAED581),
      numberStyleVariant: Color(0xFFA5D6A7),
      borderGlow: Color(0xFF66BB6A),
    ),

    // ── RARE (1,500–2,500) ──
    CellSkin(
      id: CellSkinId.crystal,
      name: 'Crystal',
      description: 'Mystical purple shards that shimmer and sparkle.',
      price: 1500,
      tier: SkinTier.rare,
      unrevealedColor: Color(0xFFB388FF),
      revealedColor: Color(0xFF1A237E),
      flagColor: Color(0xFFE040FB),
      numberStyleVariant: Color(0xFFD1C4E9),
      borderGlow: Color(0xFF7C4DFF),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.ember,
      name: 'Ember',
      description: 'Smoldering orange-red with a fiery glow.',
      price: 1500,
      tier: SkinTier.rare,
      unrevealedColor: Color(0xFFFF5722),
      revealedColor: Color(0xFFB71C1C),
      flagColor: Color(0xFFFFD600),
      numberStyleVariant: Color(0xFFFFAB91),
      borderGlow: Color(0xFFFF3D00),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.midnight,
      name: 'Midnight',
      description: 'Deep navy and silver under a moonlit sky.',
      price: 2000,
      tier: SkinTier.rare,
      unrevealedColor: Color(0xFF283593),
      revealedColor: Color(0xFF0D1B2A),
      flagColor: Color(0xFFD0D0D0),
      numberStyleVariant: Color(0xFFC5CCD3),
      borderGlow: Color(0xFF3949AB),
    ),
    CellSkin(
      id: CellSkinId.toxic,
      name: 'Toxic',
      description: 'Acid green ooze on a pitch-black surface.',
      price: 2500,
      tier: SkinTier.rare,
      unrevealedColor: Color(0xFF76FF03),
      revealedColor: Color(0xFF1B1B1B),
      flagColor: Color(0xFFFF1744),
      numberStyleVariant: Color(0xFFB2FF59),
      borderGlow: Color(0xFF64DD17),
      hasParticles: true,
    ),

    // ── EPIC (3,500–7,500) ──
    CellSkin(
      id: CellSkinId.frozen,
      name: 'Frozen',
      description: 'Ice crystals and frosted glass in arctic blue.',
      price: 3500,
      tier: SkinTier.epic,
      unrevealedColor: Color(0xFF4FC3F7),
      revealedColor: Color(0xFF0D2137),
      flagColor: Color(0xFFE1F5FE),
      numberStyleVariant: Color(0xFFB3E5FC),
      borderGlow: Color(0xFF039BE5),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.volcanic,
      name: 'Volcanic',
      description: 'Magma cracks through obsidian stone.',
      price: 5000,
      tier: SkinTier.epic,
      unrevealedColor: Color(0xFF4E5A62),
      revealedColor: Color(0xFF1A0000),
      flagColor: Color(0xFFFF8F00),
      numberStyleVariant: Color(0xFFFFAB91),
      borderGlow: Color(0xFFDD2C00),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.golden,
      name: 'Golden',
      description: 'Polished gold with a regal amber glow.',
      price: 7500,
      tier: SkinTier.epic,
      unrevealedColor: Color(0xFFFFD700),
      revealedColor: Color(0xFF3E2723),
      flagColor: Color(0xFFFF6F00),
      numberStyleVariant: Color(0xFFFFF8E1),
      borderGlow: Color(0xFFFFA000),
      hasParticles: true,
    ),

    // ── LEGENDARY (10,000–15,000) ──
    CellSkin(
      id: CellSkinId.shadow,
      name: 'Shadow',
      description: 'Pure darkness with an eerie subtle pulse.',
      price: 10000,
      tier: SkinTier.legendary,
      unrevealedColor: Color(0xFF3A3A3A),
      revealedColor: Color(0xFF0A0A0A),
      flagColor: Color(0xFFB0B0B0),
      numberStyleVariant: Color(0xFFAAAAAA),
      borderGlow: Color(0xFF555555),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.aurora,
      name: 'Aurora',
      description: 'Northern lights dancing in teal and magenta.',
      price: 12500,
      tier: SkinTier.legendary,
      unrevealedColor: Color(0xFF00BFA5),
      revealedColor: Color(0xFF0D1F2D),
      flagColor: Color(0xFFFF4081),
      numberStyleVariant: Color(0xFFA7FFEB),
      borderGlow: Color(0xFF1DE9B6),
      hasParticles: true,
    ),
    CellSkin(
      id: CellSkinId.diamond,
      name: 'Diamond',
      description: 'Prismatic brilliance that catches every light.',
      price: 15000,
      tier: SkinTier.legendary,
      unrevealedColor: Color(0xFFE0E0E0),
      revealedColor: Color(0xFF1A1A2E),
      flagColor: Color(0xFFE040FB),
      numberStyleVariant: Color(0xFFF5F5F5),
      borderGlow: Color(0xFFB0BEC5),
      hasParticles: true,
    ),
  ];

  static CellSkin fromId(CellSkinId id) {
    final skin = all.firstWhere((skin) => skin.id == id, orElse: () => defaultSkin);
    return withEnforcedContrast(skin);
  }

  /// Returns a copy with revealedColor adjusted to meet WCAG AA 3:1 contrast
  /// against unrevealedColor. Returns unchanged skin if already compliant.
  static CellSkin withEnforcedContrast(CellSkin skin) {
    final adjusted = enforceMinContrast(skin.revealedColor, skin.unrevealedColor);
    if (adjusted == skin.revealedColor) return skin;
    return CellSkin(
      id: skin.id,
      name: skin.name,
      description: skin.description,
      price: skin.price,
      tier: skin.tier,
      unrevealedColor: skin.unrevealedColor,
      revealedColor: adjusted,
      flagColor: skin.flagColor,
      numberStyleVariant: skin.numberStyleVariant,
      borderGlow: skin.borderGlow,
      hasParticles: skin.hasParticles,
    );
  }

  /// All skins with contrast enforcement applied.
  static List<CellSkin> get allWithContrast =>
      all.map(withEnforcedContrast).toList();

  String get tierLabel => switch (tier) {
    SkinTier.free => 'FREE',
    SkinTier.common => 'COMMON',
    SkinTier.rare => 'RARE',
    SkinTier.epic => 'EPIC',
    SkinTier.legendary => 'LEGENDARY',
  };

  Color get tierColor => switch (tier) {
    SkinTier.free => const Color(0xFF9E9E9E),
    SkinTier.common => const Color(0xFF4CAF50),
    SkinTier.rare => const Color(0xFF2196F3),
    SkinTier.epic => const Color(0xFFAB47BC),
    SkinTier.legendary => const Color(0xFFFFD700),
  };
}
