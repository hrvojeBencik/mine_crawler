import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../constants/app_constants.dart';

/// Game-specific sound effects from the game spec
enum GameSound {
  // Core actions
  cellReveal,
  cascadeReveal,
  flagPlace,
  flagRemove,

  // Mine events
  mineExplosion,
  shieldAbsorb,
  hotCellWarning,
  hotCellDetonate,

  // Streak
  streakTick,
  streakMilestone,
  streakBreak,

  // Loot & power-ups
  lootPickup,
  powerUpActivate,
  scannerSweep,
  medkitHeal,
  magnetPulse,

  // Zone transitions
  zoneEnter,
  fogCreep,

  // UI
  buttonTap,
  runOver,
  achievement,
  dailyComplete,
}

/// Biome ambient track identifiers
enum BiomeTrack {
  grasslands,
  dustlands,
  crystalCaves,
  magmaFields,
  theAbyss,
  deepAbyss,
}

@lazySingleton
class SoundService {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const _soundEnabledKey = 'sound_enabled';

  // Ambient music player
  final AudioPlayer _ambientPlayer = AudioPlayer();
  BiomeTrack? _currentTrack;
  bool _ambientInitialized = false;

  bool get isSoundEnabled =>
      _box.get(_soundEnabledKey, defaultValue: true) as bool;

  Future<void> setSoundEnabled(bool enabled) async {
    await _box.put(_soundEnabledKey, enabled);
    if (!enabled) {
      await stopAmbient();
    }
  }

  void play(GameSound sound) {
    if (!isSoundEnabled) return;

    // Map sounds to appropriate haptic feedback patterns
    // Audio files can be added to assets/audio/ and played here
    switch (sound) {
      case GameSound.cellReveal:
        HapticService.instance.light();
      case GameSound.cascadeReveal:
        HapticService.instance.cascadeReveal();
      case GameSound.flagPlace:
      case GameSound.flagRemove:
        HapticService.instance.medium();
      case GameSound.mineExplosion:
        HapticService.instance.mineExplosion();
      case GameSound.shieldAbsorb:
        HapticService.instance.medium();
      case GameSound.hotCellWarning:
        HapticService.instance.selection();
      case GameSound.hotCellDetonate:
        HapticService.instance.heavy();
      case GameSound.streakTick:
        HapticService.instance.selection();
      case GameSound.streakMilestone:
        HapticService.instance.streakMilestone();
      case GameSound.streakBreak:
        HapticService.instance.heavy();
      case GameSound.lootPickup:
        HapticService.instance.lootCollect();
      case GameSound.powerUpActivate:
        HapticService.instance.medium();
      case GameSound.scannerSweep:
        HapticService.instance.cascadeReveal();
      case GameSound.medkitHeal:
        HapticService.instance.medium();
      case GameSound.magnetPulse:
        HapticService.instance.medium();
      case GameSound.zoneEnter:
        HapticService.instance.zoneTransition();
      case GameSound.fogCreep:
        HapticService.instance.selection();
      case GameSound.buttonTap:
        HapticService.instance.light();
      case GameSound.runOver:
        HapticService.instance.mineExplosion();
      case GameSound.achievement:
        HapticService.instance.streakMilestone();
      case GameSound.dailyComplete:
        HapticService.instance.streakMilestone();
    }
  }

  /// Start or crossfade to a biome's ambient track
  Future<void> playBiomeAmbient(int zone) async {
    if (!isSoundEnabled) return;

    final track = _zoneToTrack(zone);
    if (track == _currentTrack) return;

    _currentTrack = track;
    final assetPath = _trackAssetPath(track);

    try {
      if (_ambientInitialized) {
        await _ambientPlayer.setVolume(0.0);
        await _ambientPlayer.stop();
      }

      await _ambientPlayer.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer.setVolume(0.3);
      await _ambientPlayer.play(AssetSource(assetPath));
      _ambientInitialized = true;
    } catch (_) {
      // Audio asset not available — silently skip
    }
  }

  Future<void> stopAmbient() async {
    _currentTrack = null;
    _ambientInitialized = false;
    try {
      await _ambientPlayer.stop();
    } catch (_) {}
  }

  BiomeTrack _zoneToTrack(int zone) {
    return switch (zone) {
      1 => BiomeTrack.grasslands,
      2 => BiomeTrack.dustlands,
      3 => BiomeTrack.crystalCaves,
      4 => BiomeTrack.magmaFields,
      5 => BiomeTrack.theAbyss,
      _ => BiomeTrack.deepAbyss,
    };
  }

  String _trackAssetPath(BiomeTrack track) {
    return switch (track) {
      BiomeTrack.grasslands => 'audio/ambient_grasslands.mp3',
      BiomeTrack.dustlands => 'audio/ambient_dustlands.mp3',
      BiomeTrack.crystalCaves => 'audio/ambient_crystal.mp3',
      BiomeTrack.magmaFields => 'audio/ambient_magma.mp3',
      BiomeTrack.theAbyss => 'audio/ambient_abyss.mp3',
      BiomeTrack.deepAbyss => 'audio/ambient_deep_abyss.mp3',
    };
  }

  void dispose() {
    _ambientPlayer.dispose();
  }
}

class HapticService {
  HapticService._();
  static final instance = HapticService._();

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const _hapticEnabledKey = 'haptic_enabled';

  bool get isEnabled => _box.get(_hapticEnabledKey, defaultValue: true) as bool;

  Future<void> setEnabled(bool enabled) async {
    await _box.put(_hapticEnabledKey, enabled);
  }

  void light() {
    if (!isEnabled) return;
    HapticFeedback.lightImpact();
  }

  void medium() {
    if (!isEnabled) return;
    HapticFeedback.mediumImpact();
  }

  void heavy() {
    if (!isEnabled) return;
    HapticFeedback.heavyImpact();
  }

  void selection() {
    if (!isEnabled) return;
    HapticFeedback.selectionClick();
  }

  /// Cascading haptic pattern for cascade reveals — rapid light taps
  void cascadeReveal() {
    if (!isEnabled) return;
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 50), () {
      HapticFeedback.lightImpact();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.selectionClick();
    });
  }

  /// Mine explosion — heavy double-tap pattern
  void mineExplosion() {
    if (!isEnabled) return;
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.heavyImpact();
    });
  }

  /// Streak milestone celebration — ascending haptic pattern
  void streakMilestone() {
    if (!isEnabled) return;
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 80), () {
      HapticFeedback.mediumImpact();
    });
    Future.delayed(const Duration(milliseconds: 160), () {
      HapticFeedback.heavyImpact();
    });
  }

  /// Loot collection — satisfying medium + light tap
  void lootCollect() {
    if (!isEnabled) return;
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 60), () {
      HapticFeedback.lightImpact();
    });
  }

  /// Zone transition — dramatic heavy + pause + medium
  void zoneTransition() {
    if (!isEnabled) return;
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.mediumImpact();
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      HapticFeedback.lightImpact();
    });
  }
}
