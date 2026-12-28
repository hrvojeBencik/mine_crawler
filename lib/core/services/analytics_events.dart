/// All Firebase Analytics event names in one place.
///
/// Naming: snake_case, max 40 chars, no reserved prefixes (`firebase_`, `ga_`, `google_`).
abstract final class AnalyticsEvents {
  // ─── Lifecycle ──────────────────────────────────────────────
  static const appOpened = 'app_opened';
  static const onboardingCompleted = 'onboarding_completed';

  // ─── Navigation ─────────────────────────────────────────────
  static const screenView = 'screen_view';
  static const tabSwitched = 'tab_switched';

  // ─── Run lifecycle ──────────────────────────────────────────
  static const runStarted = 'run_started';
  static const runEnded = 'run_ended';
  static const runResumed = 'run_resumed';
  static const runRetried = 'run_retried';
  static const runQuit = 'run_quit';
  static const runPaused = 'run_paused';
  static const runContinued = 'run_continued';

  // ─── Gameplay ───────────────────────────────────────────────
  static const cellRevealed = 'cell_revealed';
  static const chordRevealed = 'chord_revealed';
  static const flagToggled = 'flag_toggled';
  static const mineHit = 'mine_hit';
  static const zoneEntered = 'zone_entered';
  static const streakMilestone = 'streak_milestone';
  static const classicBoardCleared = 'classic_board_cleared';

  // ─── Loot & Power-ups ──────────────────────────────────────
  static const lootCollected = 'loot_collected';
  static const powerUpActivated = 'power_up_activated';
  static const powerUpUsedOnCell = 'power_up_used_on_cell';

  // ─── Daily Challenge ────────────────────────────────────────
  static const dailyStarted = 'daily_started';
  static const dailyCompleted = 'daily_completed';
  static const dailyAttempted = 'daily_attempted';
  static const dailyResultShared = 'daily_result_shared';
  static const dailyStreakMilestone = 'daily_streak_milestone';

  // ─── Weekly Challenge ────────────────────────────────────────
  static const weeklyStarted = 'weekly_started';
  static const weeklyCompleted = 'weekly_completed';
  static const weeklyAttempted = 'weekly_attempted';

  // ─── Skins & Customisation ─────────────────────────────────
  static const skinPurchased = 'skin_purchased';
  static const skinEquipped = 'skin_equipped';
  static const skinShopOpened = 'skin_shop_opened';

  // ─── Profile ────────────────────────────────────────────────
  static const usernameChanged = 'username_changed';
  static const signInCompleted = 'sign_in_completed';

  // ─── Settings ───────────────────────────────────────────────
  static const settingChanged = 'setting_changed';
  static const interactionModeChanged = 'interaction_mode_changed';

  // ─── Monetisation ───────────────────────────────────────────
  static const adWatched = 'ad_watched';
  static const rewardedAdCompleted = 'rewarded_ad_completed';
  static const rewardedAdFailed = 'rewarded_ad_failed';
  static const paywallOpened = 'paywall_opened';
  static const paywallClosed = 'paywall_closed';
  static const purchaseStarted = 'purchase_started';
  static const purchaseCompleted = 'purchase_completed';
  static const purchaseFailed = 'purchase_failed';
  static const purchaseRestored = 'purchase_restored';

  // ─── Achievements ──────────────────────────────────────────
  static const achievementUnlocked = 'achievement_unlocked';

  // ─── Feedback ──────────────────────────────────────────────
  static const feedbackSubmitted = 'feedback_submitted';

  // ─── Notifications ─────────────────────────────────────────
  static const notificationEnabled = 'notification_enabled';
  static const notificationDisabled = 'notification_disabled';
  static const notificationTimeChanged = 'notification_time_changed';
  static const notificationPermissionGranted = 'notif_permission_granted';
  static const notificationPermissionDenied = 'notif_permission_denied';
  static const notificationPromptShown = 'notif_prompt_shown';
  static const notificationPromptAccepted = 'notif_prompt_accepted';
  static const notificationPromptDeclined = 'notif_prompt_declined';

  // ─── Pre-Run Boosts ─────────────────────────────────────────
  static const boostPurchased = 'boost_purchased';
  static const coinMultiplierWatched = 'coin_multiplier_watched';

  // ─── Engagement / Social ────────────────────────────────────
  static const runShared = 'run_shared';
  static const appShared = 'app_shared';
  static const rateOpened = 'rate_opened';
  static const promoTapped = 'promo_tapped';
  static const leaderboardViewed = 'leaderboard_viewed';
  static const statisticsViewed = 'statistics_viewed';
  static const statisticsReset = 'statistics_reset';
}

/// Reusable parameter keys for analytics events.
abstract final class AnalyticsParams {
  static const mode = 'mode';
  static const seed = 'seed';
  static const score = 'score';
  static const cellsRevealed = 'cells_revealed';
  static const deepestZone = 'deepest_zone';
  static const duration = 'duration';
  static const longestStreak = 'longest_streak';
  static const minesHit = 'mines_hit';
  static const lootCollected = 'loot_collected';
  static const coinsEarned = 'coins_earned';
  static const isNewBest = 'is_new_best';
  static const isCompleted = 'is_completed';
  static const classicSize = 'classic_size';
  static const isDailyChallenge = 'is_daily_challenge';

  static const zone = 'zone';
  static const remainingHp = 'remaining_hp';
  static const streak = 'streak';
  static const hp = 'hp';

  static const lootType = 'loot_type';
  static const powerUpType = 'power_up_type';
  static const type = 'type';

  static const date = 'date';
  static const dailyStreak = 'daily_streak';
  static const weeklyStreak = 'weekly_streak';
  static const week = 'week';
  static const goalType = 'goal_type';
  static const goalTarget = 'goal_target';

  static const skinId = 'skin_id';
  static const skinName = 'skin_name';
  static const skinTier = 'skin_tier';
  static const skinPrice = 'skin_price';
  static const coinBalance = 'coin_balance';

  static const setting = 'setting';
  static const value = 'value';
  static const interactionMode = 'interaction_mode';

  static const adType = 'ad_type';
  static const placement = 'placement';
  static const reward = 'reward';
  static const offeringId = 'offering_id';

  static const achievementId = 'achievement_id';

  static const feedbackType = 'feedback_type';

  static const boostType = 'boost_type';
  static const boostCost = 'boost_cost';
  static const totalBoostCost = 'total_boost_cost';
  static const boostCount = 'boost_count';

  static const shareType = 'share_type';
  static const shareFormat = 'share_format';
  static const leaderboardMode = 'leaderboard_mode';
  static const tab = 'tab';
  static const screenName = 'screen_name';

  static const notificationHour = 'notification_hour';
  static const notificationMinute = 'notification_minute';
}
