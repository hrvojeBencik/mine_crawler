import 'package:flutter/material.dart';

enum CellSkinId { classic, neon, retro, nature, crystal, ember }

class CellSkin {
  final CellSkinId id;
  final String name;
  final String description;
  final String unlockCondition;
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
    required this.unlockCondition,
    required this.unrevealedColor,
    required this.revealedColor,
    required this.flagColor,
    required this.numberStyleVariant,
    required this.borderGlow,
    this.hasParticles = false,
  });

  static CellSkin get defaultSkin => all.first;

  static List<CellSkin> get all => const [
    CellSkin(
      id: CellSkinId.classic,
      name: 'Classic',
      description: 'The original green mine crawler theme.',
      unlockCondition: 'Default — always unlocked',
      unrevealedColor: Color(0xFF4CAF50),
      revealedColor: Color(0xFF1B5E20),
      flagColor: Color(0xFFFF5252),
      numberStyleVariant: Color(0xFFFFFFFF),
      borderGlow: Color(0xFF388E3C),
    ),
    CellSkin(
      id: CellSkinId.neon,
      name: 'Neon',
      description: 'Electric cyan glow from the digital frontier.',
      unlockCondition: 'Reach Zone 3',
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
      unlockCondition: '25-cell reveal streak',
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
      unlockCondition: 'Collect 50 loot',
      unrevealedColor: Color(0xFF2E7D32),
      revealedColor: Color(0xFF3E2723),
      flagColor: Color(0xFFAED581),
      numberStyleVariant: Color(0xFFA5D6A7),
      borderGlow: Color(0xFF66BB6A),
    ),
    CellSkin(
      id: CellSkinId.crystal,
      name: 'Crystal',
      description: 'Mystical purple shards that shimmer and sparkle.',
      unlockCondition: 'Reach Zone 5',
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
      unlockCondition: 'Reveal 1000 cells',
      unrevealedColor: Color(0xFFFF5722),
      revealedColor: Color(0xFFB71C1C),
      flagColor: Color(0xFFFFD600),
      numberStyleVariant: Color(0xFFFFAB91),
      borderGlow: Color(0xFFFF3D00),
      hasParticles: true,
    ),
  ];

  static CellSkin fromId(CellSkinId id) {
    return all.firstWhere((skin) => skin.id == id, orElse: () => defaultSkin);
  }
}
