import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'analytics_events.dart';

@lazySingleton
class AnalyticsService {
  FirebaseAnalytics? _analytics;
  FirebaseCrashlytics? _crashlytics;

  // ─── Initialisation ─────────────────────────────────────────

  Future<void> initialize() async {
    try {
      _analytics = FirebaseAnalytics.instance;
      await _analytics!.setAnalyticsCollectionEnabled(!kDebugMode);
    } catch (e) {
      debugPrint('Analytics init failed: $e');
    }

    try {
      _crashlytics = FirebaseCrashlytics.instance;
      await _crashlytics!.setCrashlyticsCollectionEnabled(!kDebugMode);
    } catch (e) {
      debugPrint('Crashlytics init failed: $e');
    }
  }

  FirebaseAnalyticsObserver? get observer {
    if (_analytics == null) return null;
    return FirebaseAnalyticsObserver(analytics: _analytics!);
  }

  // ─── Crashlytics helpers ────────────────────────────────────

  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics?.recordError(
      exception,
      stack,
      reason: reason ?? '',
      fatal: fatal,
    );
  }

  Future<void> setUserId(String uid) async {
    await _analytics?.setUserId(id: uid);
    await _crashlytics?.setUserIdentifier(uid);
  }

  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    await _analytics?.setUserProperty(name: name, value: value);
    if (value != null) {
      await _crashlytics?.setCustomKey(name, value);
    }
  }

  // ─── Private helper ─────────────────────────────────────────

  Future<void> _log(String name, [Map<String, Object>? parameters]) async {
    await _analytics?.logEvent(name: name, parameters: parameters);
  }

  // ═══════════════════════════════════════════════════════════════
  //  LIFECYCLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> logAppOpened() async {
    await _analytics?.logAppOpen();
  }

  Future<void> logOnboardingCompleted() async {
    await _log(AnalyticsEvents.onboardingCompleted);
  }

  // ═══════════════════════════════════════════════════════════════
  //  NAVIGATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> logScreenView(String screenName) async {
    await _analytics?.logScreenView(screenName: screenName);
  }

  Future<void> logTabSwitched({required String tab}) async {
    await _log(AnalyticsEvents.tabSwitched, {AnalyticsParams.tab: tab});
  }

  // ═══════════════════════════════════════════════════════════════
  //  RUN LIFECYCLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> logRunStarted({
    required String mode,
    int? seed,
    String? classicSize,
  }) async {
    await _log(AnalyticsEvents.runStarted, {
      AnalyticsParams.mode: mode,
      AnalyticsParams.seed: ?seed,
      AnalyticsParams.classicSize: ?classicSize,
    });
  }

  Future<void> logRunEnded({
    required int score,
    required int cellsRevealed,
    required int deepestZone,
    required int duration,
    required String mode,
    required int longestStreak,
    required int minesHit,
    required int lootCollected,
    required int coinsEarned,
    required bool isNewBest,
    required bool isCompleted,
    String? classicSize,
    bool isDailyChallenge = false,
  }) async {
    await _log(AnalyticsEvents.runEnded, {
      AnalyticsParams.score: score,
      AnalyticsParams.cellsRevealed: cellsRevealed,
      AnalyticsParams.deepestZone: deepestZone,
      AnalyticsParams.duration: duration,
      AnalyticsParams.mode: mode,
      AnalyticsParams.longestStreak: longestStreak,
      AnalyticsParams.minesHit: minesHit,
      AnalyticsParams.lootCollected: lootCollected,
      AnalyticsParams.coinsEarned: coinsEarned,
      AnalyticsParams.isNewBest: isNewBest ? 1 : 0,
      AnalyticsParams.isCompleted: isCompleted ? 1 : 0,
      AnalyticsParams.classicSize: ?classicSize,
      AnalyticsParams.isDailyChallenge: isDailyChallenge ? 1 : 0,
    });
  }

  Future<void> logRunResumed() async {
    await _log(AnalyticsEvents.runResumed);
  }

  Future<void> logRunRetried({required String mode}) async {
    await _log(AnalyticsEvents.runRetried, {AnalyticsParams.mode: mode});
  }

  Future<void> logRunQuit({
    required String mode,
    required int score,
    required int duration,
  }) async {
    await _log(AnalyticsEvents.runQuit, {
      AnalyticsParams.mode: mode,
      AnalyticsParams.score: score,
      AnalyticsParams.duration: duration,
    });
  }

  Future<void> logRunPaused({required int score, required int zone}) async {
    await _log(AnalyticsEvents.runPaused, {
      AnalyticsParams.score: score,
      AnalyticsParams.zone: zone,
    });
  }

  Future<void> logRunContinued({required String method}) async {
    await _log(AnalyticsEvents.runContinued, {
      AnalyticsParams.type: method, // 'rewarded_ad' or 'premium_free'
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  GAMEPLAY
  // ═══════════════════════════════════════════════════════════════

  Future<void> logMineHit({
    required int zone,
    required int remainingHp,
    required int streak,
  }) async {
    await _log(AnalyticsEvents.mineHit, {
      AnalyticsParams.zone: zone,
      AnalyticsParams.remainingHp: remainingHp,
      AnalyticsParams.streak: streak,
    });
  }

  Future<void> logZoneEntered({
    required int zone,
    required int hp,
    required int score,
  }) async {
    await _log(AnalyticsEvents.zoneEntered, {
      AnalyticsParams.zone: zone,
      AnalyticsParams.hp: hp,
      AnalyticsParams.score: score,
    });
  }

  Future<void> logStreakMilestone({required int streak}) async {
    await _log(AnalyticsEvents.streakMilestone, {
      AnalyticsParams.streak: streak,
    });
  }

  Future<void> logClassicBoardCleared({
    required String classicSize,
    required int score,
    required int duration,
  }) async {
    await _log(AnalyticsEvents.classicBoardCleared, {
      AnalyticsParams.classicSize: classicSize,
      AnalyticsParams.score: score,
      AnalyticsParams.duration: duration,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  LOOT & POWER-UPS
  // ═══════════════════════════════════════════════════════════════

  Future<void> logLootCollected({
    required String lootType,
    required int zone,
  }) async {
    await _log(AnalyticsEvents.lootCollected, {
      AnalyticsParams.lootType: lootType,
      AnalyticsParams.zone: zone,
    });
  }

  Future<void> logPowerUpActivated({
    required String type,
    required int zone,
  }) async {
    await _log(AnalyticsEvents.powerUpActivated, {
      AnalyticsParams.powerUpType: type,
      AnalyticsParams.zone: zone,
    });
  }

  Future<void> logPowerUpUsedOnCell({
    required String type,
    required int zone,
  }) async {
    await _log(AnalyticsEvents.powerUpUsedOnCell, {
      AnalyticsParams.powerUpType: type,
      AnalyticsParams.zone: zone,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  DAILY CHALLENGE
  // ═══════════════════════════════════════════════════════════════

  Future<void> logDailyStarted({
    required String date,
    required String goalType,
    required int goalTarget,
  }) async {
    await _log(AnalyticsEvents.dailyStarted, {
      AnalyticsParams.date: date,
      AnalyticsParams.goalType: goalType,
      AnalyticsParams.goalTarget: goalTarget,
    });
  }

  Future<void> logDailyCompleted({
    required String date,
    required int score,
    required int dailyStreak,
  }) async {
    await _log(AnalyticsEvents.dailyCompleted, {
      AnalyticsParams.date: date,
      AnalyticsParams.score: score,
      AnalyticsParams.dailyStreak: dailyStreak,
    });
  }

  Future<void> logDailyAttempted({
    required String date,
    required int score,
  }) async {
    await _log(AnalyticsEvents.dailyAttempted, {
      AnalyticsParams.date: date,
      AnalyticsParams.score: score,
    });
  }

  Future<void> logDailyResultShared({required int dailyStreak}) async {
    await _log(AnalyticsEvents.dailyResultShared, {
      AnalyticsParams.dailyStreak: dailyStreak,
    });
  }

  Future<void> logDailyStreakMilestone({required int dailyStreak}) async {
    await _log(AnalyticsEvents.dailyStreakMilestone, {
      AnalyticsParams.dailyStreak: dailyStreak,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  WEEKLY CHALLENGE
  // ═══════════════════════════════════════════════════════════════

  Future<void> logWeeklyStarted({
    required String week,
    required String goalType,
    required int goalTarget,
  }) async {
    await _log(AnalyticsEvents.weeklyStarted, {
      AnalyticsParams.week: week,
      AnalyticsParams.goalType: goalType,
      AnalyticsParams.goalTarget: goalTarget,
    });
  }

  Future<void> logWeeklyCompleted({
    required String week,
    required int score,
    required int weeklyStreak,
  }) async {
    await _log(AnalyticsEvents.weeklyCompleted, {
      AnalyticsParams.week: week,
      AnalyticsParams.score: score,
      AnalyticsParams.weeklyStreak: weeklyStreak,
    });
  }

  Future<void> logWeeklyAttempted({
    required String week,
    required int score,
  }) async {
    await _log(AnalyticsEvents.weeklyAttempted, {
      AnalyticsParams.week: week,
      AnalyticsParams.score: score,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  SKINS & CUSTOMISATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> logSkinPurchased({
    required String skinId,
    required String skinName,
    required String skinTier,
    required int skinPrice,
    required int coinBalance,
  }) async {
    await _log(AnalyticsEvents.skinPurchased, {
      AnalyticsParams.skinId: skinId,
      AnalyticsParams.skinName: skinName,
      AnalyticsParams.skinTier: skinTier,
      AnalyticsParams.skinPrice: skinPrice,
      AnalyticsParams.coinBalance: coinBalance,
    });
  }

  Future<void> logSkinEquipped({
    required String skinId,
    required String skinName,
  }) async {
    await _log(AnalyticsEvents.skinEquipped, {
      AnalyticsParams.skinId: skinId,
      AnalyticsParams.skinName: skinName,
    });
  }

  Future<void> logSkinShopOpened({required int coinBalance}) async {
    await _log(AnalyticsEvents.skinShopOpened, {
      AnalyticsParams.coinBalance: coinBalance,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  PROFILE
  // ═══════════════════════════════════════════════════════════════

  Future<void> logUsernameChanged() async {
    await _log(AnalyticsEvents.usernameChanged);
  }

  Future<void> logSignInCompleted({required String method}) async {
    await _log(AnalyticsEvents.signInCompleted, {AnalyticsParams.type: method});
  }

  // ═══════════════════════════════════════════════════════════════
  //  SETTINGS
  // ═══════════════════════════════════════════════════════════════

  Future<void> logSettingChanged({
    required String setting,
    required String value,
  }) async {
    await _log(AnalyticsEvents.settingChanged, {
      AnalyticsParams.setting: setting,
      AnalyticsParams.value: value,
    });
  }

  Future<void> logInteractionModeChanged({required String mode}) async {
    await _log(AnalyticsEvents.interactionModeChanged, {
      AnalyticsParams.interactionMode: mode,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  MONETISATION
  // ═══════════════════════════════════════════════════════════════

  Future<void> logAdWatched({
    required String adType,
    required String placement,
  }) async {
    await _log(AnalyticsEvents.adWatched, {
      AnalyticsParams.adType: adType,
      AnalyticsParams.placement: placement,
    });
  }

  Future<void> logRewardedAdCompleted({required String reward}) async {
    await _log(AnalyticsEvents.rewardedAdCompleted, {
      AnalyticsParams.reward: reward,
    });
  }

  Future<void> logRewardedAdFailed({required String placement}) async {
    await _log(AnalyticsEvents.rewardedAdFailed, {
      AnalyticsParams.placement: placement,
    });
  }

  Future<void> logPaywallOpened() async {
    await _log(AnalyticsEvents.paywallOpened);
  }

  Future<void> logPaywallClosed() async {
    await _log(AnalyticsEvents.paywallClosed);
  }

  Future<void> logPurchaseStarted({required String offeringId}) async {
    await _log(AnalyticsEvents.purchaseStarted, {
      AnalyticsParams.offeringId: offeringId,
    });
  }

  Future<void> logPurchaseCompleted({required String offeringId}) async {
    await _log(AnalyticsEvents.purchaseCompleted, {
      AnalyticsParams.offeringId: offeringId,
    });
  }

  Future<void> logPurchaseFailed({
    required String offeringId,
    required String reason,
  }) async {
    await _log(AnalyticsEvents.purchaseFailed, {
      AnalyticsParams.offeringId: offeringId,
      'reason': reason,
    });
  }

  Future<void> logPurchaseRestored() async {
    await _log(AnalyticsEvents.purchaseRestored);
  }

  // ═══════════════════════════════════════════════════════════════
  //  ACHIEVEMENTS
  // ═══════════════════════════════════════════════════════════════

  Future<void> logAchievementUnlocked({required String achievementId}) async {
    await _analytics?.logUnlockAchievement(id: achievementId);
  }

  // ═══════════════════════════════════════════════════════════════
  //  FEEDBACK
  // ═══════════════════════════════════════════════════════════════

  Future<void> logFeedbackSubmitted({required String type}) async {
    await _log(AnalyticsEvents.feedbackSubmitted, {
      AnalyticsParams.feedbackType: type,
    });
  }

  // ═══════════════════════════════════════════════════════════════
  //  NOTIFICATIONS
  // ═══════════════════════════════════════════════════════════════

  Future<void> logNotificationEnabled() async {
    await _log(AnalyticsEvents.notificationEnabled);
  }

  Future<void> logNotificationDisabled() async {
    await _log(AnalyticsEvents.notificationDisabled);
  }

  Future<void> logNotificationTimeChanged({
    required int hour,
    required int minute,
  }) async {
    await _log(AnalyticsEvents.notificationTimeChanged, {
      AnalyticsParams.notificationHour: hour,
      AnalyticsParams.notificationMinute: minute,
    });
  }

  Future<void> logNotificationPermissionGranted() async {
    await _log(AnalyticsEvents.notificationPermissionGranted);
  }

  Future<void> logNotificationPermissionDenied() async {
    await _log(AnalyticsEvents.notificationPermissionDenied);
  }

  Future<void> logNotificationPromptShown() async {
    await _log(AnalyticsEvents.notificationPromptShown);
  }

  Future<void> logNotificationPromptAccepted() async {
    await _log(AnalyticsEvents.notificationPromptAccepted);
  }

  Future<void> logNotificationPromptDeclined() async {
    await _log(AnalyticsEvents.notificationPromptDeclined);
  }

  // ═══════════════════════════════════════════════════════════════
  //  ENGAGEMENT / SOCIAL
  // ═══════════════════════════════════════════════════════════════

  Future<void> logRunShared({
    required String shareType,
    String? shareFormat,
  }) async {
    await _log(AnalyticsEvents.runShared, {
      AnalyticsParams.shareType: shareType,
      AnalyticsParams.shareFormat: ?shareFormat,
    });
  }

  Future<void> logAppShared() async {
    await _log(AnalyticsEvents.appShared);
  }

  Future<void> logRateOpened() async {
    await _log(AnalyticsEvents.rateOpened);
  }

  Future<void> logPromoTapped({required String gameId}) async {
    await _log(AnalyticsEvents.promoTapped, {'game_id': gameId});
  }

  Future<void> logLeaderboardViewed({required String mode}) async {
    await _log(AnalyticsEvents.leaderboardViewed, {
      AnalyticsParams.leaderboardMode: mode,
    });
  }

  Future<void> logStatisticsViewed() async {
    await _log(AnalyticsEvents.statisticsViewed);
  }

  Future<void> logStatisticsReset() async {
    await _log(AnalyticsEvents.statisticsReset);
  }

  // ─── Pre-Run Boosts ─────────────────────────────────────────

  Future<void> logBoostPurchased({
    required List<String> boostTypes,
    required int totalCost,
    required int coinBalance,
  }) async {
    await _log(AnalyticsEvents.boostPurchased, {
      AnalyticsParams.boostType: boostTypes.join(','),
      AnalyticsParams.totalBoostCost: totalCost,
      AnalyticsParams.coinBalance: coinBalance,
      AnalyticsParams.boostCount: boostTypes.length,
    });
  }

  Future<void> logCoinMultiplierWatched() async {
    await _log(AnalyticsEvents.coinMultiplierWatched);
  }
}
