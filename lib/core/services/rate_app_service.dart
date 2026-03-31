import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_review/in_app_review.dart';

import '../constants/app_constants.dart';

/// Service that prompts users to rate the app at the right moment.
///
/// Triggers after completing a daily challenge when the user has an active
/// streak of 3+. Only asks once every 60 days and at most 3 times total.
class RateAppService {
  RateAppService._();
  static final instance = RateAppService._();

  static const _lastPromptKey = 'rate_last_prompt';
  static const _promptCountKey = 'rate_prompt_count';
  static const _maxPrompts = 3;
  static const _cooldownDays = 60;

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  /// Call after a daily challenge completion (streak-gated).
  Future<void> maybeRequestReview({required int currentStreak}) async {
    // Only prompt when streak is 3+ (user is engaged & happy)
    if (currentStreak < 3) return;
    await _tryRequestReview();
  }

  /// Call after a positive completion (weekly challenge, classic board clear).
  /// No streak gate — completing these is already a positive moment.
  Future<void> maybeRequestReviewOnCompletion() async {
    await _tryRequestReview();
  }

  Future<void> _tryRequestReview() async {
    final promptCount = _box.get(_promptCountKey, defaultValue: 0) as int;
    if (promptCount >= _maxPrompts) return;

    final lastPrompt = _box.get(_lastPromptKey) as int?;
    if (lastPrompt != null) {
      final lastDate = DateTime.fromMillisecondsSinceEpoch(lastPrompt);
      if (DateTime.now().difference(lastDate).inDays < _cooldownDays) return;
    }

    final inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      await inAppReview.requestReview();
      await _box.put(_lastPromptKey, DateTime.now().millisecondsSinceEpoch);
      await _box.put(_promptCountKey, promptCount + 1);
    }
  }
}
