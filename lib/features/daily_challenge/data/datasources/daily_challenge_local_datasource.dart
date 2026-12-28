import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';

@lazySingleton
class DailyChallengeLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  /// Get today's date as a string key (yyyy-MM-dd) — UTC normalized
  String get _todayKey {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Check if today's challenge has been attempted
  bool hasAttemptedToday() {
    return _box.get('daily_attempted_$_todayKey', defaultValue: false) as bool;
  }

  /// Check if today's challenge has been completed (goal reached)
  bool hasCompletedToday() {
    return _box.get('daily_completed_$_todayKey', defaultValue: false) as bool;
  }

  /// Mark today's challenge as completed
  Future<void> markCompleted() async {
    await _box.put('daily_completed_$_todayKey', true);
  }

  /// Record an attempt for today
  Future<void> recordAttempt(int score, {bool completed = false}) async {
    await _box.put('daily_attempted_$_todayKey', true);

    if (completed) {
      await markCompleted();
    }

    // Update best score for today
    final currentBest = getTodayBestScore();
    if (score > currentBest) {
      await _box.put('daily_best_$_todayKey', score);
    }

    // Add to leaderboard history
    await _addToLeaderboard(_todayKey, score);

    // Update streak (only on completion)
    if (completed) {
      await _updateStreak();
    }
  }

  int getTodayBestScore() {
    return _box.get('daily_best_$_todayKey', defaultValue: 0) as int;
  }

  /// Get current daily streak
  int getCurrentStreak() {
    return _box.get('daily_streak', defaultValue: 0) as int;
  }

  /// Get best daily streak
  int getBestStreak() {
    return _box.get('daily_best_streak', defaultValue: 0) as int;
  }

  /// True if the player had a streak of 2+ days, missed yesterday, and
  /// hasn't completed today yet — eligible for a Streak Repair rewarded ad.
  bool canRepairStreak() {
    if (hasCompletedToday()) return false;
    final streak = getCurrentStreak();
    if (streak < 2) return false;
    final now = DateTime.now().toUtc();
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    final didYesterday =
        _box.get('daily_completed_$yesterdayKey', defaultValue: false) as bool;
    if (didYesterday) return false;

    final twoDaysAgo = now.subtract(const Duration(days: 2));
    final twoDaysAgoKey =
        '${twoDaysAgo.year}-${twoDaysAgo.month.toString().padLeft(2, '0')}-${twoDaysAgo.day.toString().padLeft(2, '0')}';
    return _box.get('daily_completed_$twoDaysAgoKey', defaultValue: false)
        as bool;
  }

  /// Repairs a 1-day missed streak by marking yesterday as completed so
  /// completing today's challenge continues the streak.
  Future<void> repairStreak() async {
    final yesterday = DateTime.now().toUtc().subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    await _box.put('daily_completed_$yesterdayKey', true);
  }

  Future<void> _updateStreak() async {
    // Streak is based on completing (not just attempting) challenges
    final yesterday = DateTime.now().toUtc().subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    final didYesterday =
        _box.get('daily_completed_$yesterdayKey', defaultValue: false) as bool;

    int streak = getCurrentStreak();
    if (didYesterday || streak == 0) {
      streak++;
    } else {
      streak = 1; // reset
    }
    await _box.put('daily_streak', streak);

    final best = getBestStreak();
    if (streak > best) {
      await _box.put('daily_best_streak', streak);
    }
  }

  /// Local leaderboard: list of {date, score} entries, sorted by score desc
  /// Stores up to 50 entries
  List<LeaderboardEntry> getLeaderboard() {
    final data = _box.get('daily_leaderboard');
    if (data == null) return [];
    try {
      final list = jsonDecode(data as String) as List;
      return list
          .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));
    } catch (_) {
      return [];
    }
  }

  Future<void> _addToLeaderboard(String date, int score) async {
    final entries = getLeaderboard();

    // Check if we already have an entry for this date, update if higher
    final existingIndex = entries.indexWhere((e) => e.date == date);
    if (existingIndex >= 0) {
      if (score > entries[existingIndex].score) {
        entries[existingIndex] = LeaderboardEntry(date: date, score: score);
      }
    } else {
      entries.add(LeaderboardEntry(date: date, score: score));
    }

    // Keep only top 50
    entries.sort((a, b) => b.score.compareTo(a.score));
    final trimmed = entries.take(50).toList();

    await _box.put(
      'daily_leaderboard',
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }
}

class LeaderboardEntry {
  final String date;
  final int score;

  const LeaderboardEntry({required this.date, required this.score});

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      date: json['date'] as String,
      score: json['score'] as int,
    );
  }

  Map<String, dynamic> toJson() => {'date': date, 'score': score};
}
