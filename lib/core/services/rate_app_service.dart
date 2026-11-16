import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_constants.dart';
import '../constants/store_links.dart';

/// Service that prompts users to rate the app at the right moment.
///
/// Triggers after completing a daily challenge when the user has an active
/// streak of 3+, after a weekly challenge or classic board clear, and after a
/// new personal best. Only asks once every 30 days and at most 3 times total.
/// The stores decide whether the sheet really appears.
class RateAppService {
  RateAppService._();
  static final instance = RateAppService._();

  static const _lastPromptKey = 'rate_last_prompt';
  static const _promptCountKey = 'rate_prompt_count';
  static const _maxPrompts = 3;
  static const _cooldownDays = 30;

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

  /// Call after an adventure run that set a new personal best. The first few
  /// runs always set one, so this waits until the player has played a while.
  Future<void> maybeRequestReviewOnPersonalBest({
    required int totalRuns,
    required int deepestZone,
  }) async {
    if (totalRuns < minRunsForBestPrompt || deepestZone < 2) return;
    await _tryRequestReview();
  }

  static const minRunsForBestPrompt = 5;

  /// The "Rate Mine Crawler" row: the player asked, so open the store page.
  Future<bool> openStoreListing() async {
    final uri = Uri.parse(StoreLinks.reviewUrl);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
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
