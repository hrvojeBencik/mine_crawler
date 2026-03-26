import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/weekly_challenge_pool.dart';

@lazySingleton
class WeeklyChallengeLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  /// Get the current week as a string key (yyyy-Www)
  String _weekKey(DateTime date) {
    final ws = weekStart(date);
    final wn = weekNumber(date);
    return '${ws.year}-W${wn.toString().padLeft(2, '0')}';
  }

  String get _thisWeekKey => _weekKey(DateTime.now().toUtc());

  /// Check if this week's challenge has been attempted
  bool hasAttemptedThisWeek() {
    return _box.get('weekly_attempted_$_thisWeekKey', defaultValue: false)
        as bool;
  }

  /// Check if this week's challenge has been completed (goal reached)
  bool hasCompletedThisWeek() {
    return _box.get('weekly_completed_$_thisWeekKey', defaultValue: false)
        as bool;
  }

  /// Mark this week's challenge as completed
  Future<void> markCompleted() async {
    await _box.put('weekly_completed_$_thisWeekKey', true);
  }

  /// Record an attempt for this week
  Future<void> recordAttempt(int score, {bool completed = false}) async {
    await _box.put('weekly_attempted_$_thisWeekKey', true);

    if (completed) {
      await markCompleted();
    }

    // Update best score for this week
    final currentBest = getThisWeekBestScore();
    if (score > currentBest) {
      await _box.put('weekly_best_$_thisWeekKey', score);
    }

    // Add to leaderboard history
    await _addToLeaderboard(_thisWeekKey, score);

    // Update streak (only on completion)
    if (completed) {
      await _updateStreak();
    }
  }

  int getThisWeekBestScore() {
    return _box.get('weekly_best_$_thisWeekKey', defaultValue: 0) as int;
  }

  /// Get current weekly streak
  int getCurrentStreak() {
    return _box.get('weekly_streak', defaultValue: 0) as int;
  }

  /// Get best weekly streak
  int getBestStreak() {
    return _box.get('weekly_best_streak', defaultValue: 0) as int;
  }

  Future<void> _updateStreak() async {
    // Check if last week was completed
    final lastWeek = DateTime.now().toUtc().subtract(const Duration(days: 7));
    final lastWeekKey = _weekKey(lastWeek);
    final didLastWeek =
        _box.get('weekly_completed_$lastWeekKey', defaultValue: false) as bool;

    int streak = getCurrentStreak();
    if (didLastWeek || streak == 0) {
      streak++;
    } else {
      streak = 1; // reset
    }
    await _box.put('weekly_streak', streak);

    final best = getBestStreak();
    if (streak > best) {
      await _box.put('weekly_best_streak', streak);
    }
  }

  /// Local leaderboard: list of {date, score} entries, sorted by score desc.
  /// Stores up to 50 entries.
  List<WeeklyLeaderboardEntry> getLeaderboard() {
    final data = _box.get('weekly_leaderboard');
    if (data == null) return [];
    try {
      final list = jsonDecode(data as String) as List;
      return list
          .map((e) =>
              WeeklyLeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));
    } catch (_) {
      return [];
    }
  }

  Future<void> _addToLeaderboard(String weekKey, int score) async {
    final entries = getLeaderboard();

    // Check if we already have an entry for this week, update if higher
    final existingIndex = entries.indexWhere((e) => e.week == weekKey);
    if (existingIndex >= 0) {
      if (score > entries[existingIndex].score) {
        entries[existingIndex] =
            WeeklyLeaderboardEntry(week: weekKey, score: score);
      }
    } else {
      entries.add(WeeklyLeaderboardEntry(week: weekKey, score: score));
    }

    // Keep only top 50
    entries.sort((a, b) => b.score.compareTo(a.score));
    final trimmed = entries.take(50).toList();

    await _box.put(
      'weekly_leaderboard',
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}

class WeeklyLeaderboardEntry {
  final String week;
  final int score;

  const WeeklyLeaderboardEntry({required this.week, required this.score});

  factory WeeklyLeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return WeeklyLeaderboardEntry(
      week: json['week'] as String,
      score: json['score'] as int,
    );
  }

  Map<String, dynamic> toJson() => {'week': week, 'score': score};
}
