import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AnalyticsService {
  FirebaseAnalytics? _analytics;

  Future<void> initialize() async {
    try {
      _analytics = FirebaseAnalytics.instance;
      await _analytics!.setAnalyticsCollectionEnabled(!kDebugMode);
    } catch (e) {
      debugPrint('Analytics init failed: $e');
    }
  }

  FirebaseAnalyticsObserver? get observer {
    if (_analytics == null) return null;
    return FirebaseAnalyticsObserver(analytics: _analytics!);
  }

  // --- Navigation ---

  Future<void> logScreenView(String screenName) async {
    await _analytics?.logScreenView(screenName: screenName);
  }

  // --- Run Events ---

  Future<void> logRunStarted({required String mode, int? seed}) async {
    await _analytics?.logEvent(
      name: 'run_started',
      parameters: {'mode': mode, if (seed != null) 'seed': seed as Object},
    );
  }

  Future<void> logRunEnded({
    required int score,
    required int cellsRevealed,
    required int deepestZone,
    required int duration,
    required String mode,
  }) async {
    await _analytics?.logEvent(
      name: 'run_ended',
      parameters: {
        'score': score,
        'cells_revealed': cellsRevealed,
        'deepest_zone': deepestZone,
        'duration': duration,
        'mode': mode,
      },
    );
  }

  // --- Gameplay Events ---

  Future<void> logMineHit({
    required int zone,
    required int remainingHp,
    required int streak,
  }) async {
    await _analytics?.logEvent(
      name: 'mine_hit',
      parameters: {'zone': zone, 'remaining_hp': remainingHp, 'streak': streak},
    );
  }

  Future<void> logZoneEntered({
    required int zone,
    required int hp,
    required int score,
  }) async {
    await _analytics?.logEvent(
      name: 'zone_entered',
      parameters: {'zone': zone, 'hp': hp, 'score': score},
    );
  }

  Future<void> logStreakMilestone({required int streak}) async {
    await _analytics?.logEvent(
      name: 'streak_milestone',
      parameters: {'streak': streak},
    );
  }

  // --- Loot & Power-ups ---

  Future<void> logLootCollected({
    required String lootType,
    required int zone,
  }) async {
    await _analytics?.logEvent(
      name: 'loot_collected',
      parameters: {'loot_type': lootType, 'zone': zone},
    );
  }

  Future<void> logPowerUpUsed({required String type, required int zone}) async {
    await _analytics?.logEvent(
      name: 'power_up_used',
      parameters: {'type': type, 'zone': zone},
    );
  }

  // --- Daily Challenge ---

  Future<void> logDailyChallengeStarted({required String date}) async {
    await _analytics?.logEvent(
      name: 'daily_started',
      parameters: {'date': date},
    );
  }

  Future<void> logDailyChallengeCompleted({
    required String date,
    required int score,
  }) async {
    await _analytics?.logEvent(
      name: 'daily_completed',
      parameters: {'date': date, 'score': score},
    );
  }

  // --- Features ---

  Future<void> logAchievementUnlocked({required String achievementId}) async {
    await _analytics?.logUnlockAchievement(id: achievementId);
  }

  // --- Monetization ---

  Future<void> logAdWatched({
    required String adType,
    required String placement,
  }) async {
    await _analytics?.logEvent(
      name: 'ad_watched',
      parameters: {'ad_type': adType, 'placement': placement},
    );
  }

  Future<void> logPaywallOpened() async {
    await _analytics?.logEvent(name: 'paywall_opened');
  }

  Future<void> logPremiumPurchased() async {
    await _analytics?.logEvent(name: 'premium_purchased');
  }

  Future<void> logRewardedAdCompleted({required String reward}) async {
    await _analytics?.logEvent(
      name: 'rewarded_ad_completed',
      parameters: {'reward': reward},
    );
  }

  // --- Engagement ---

  Future<void> logAppOpened() async {
    await _analytics?.logAppOpen();
  }
}
