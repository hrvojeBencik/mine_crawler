import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/game_stats.dart';

@lazySingleton
class StatisticsLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const String _statsKey = 'game_stats';

  GameStats getStats() {
    final data = _box.get(_statsKey);
    if (data == null) return const GameStats();
    try {
      final map = jsonDecode(data as String) as Map<String, dynamic>;
      return GameStats.fromJson(map);
    } catch (_) {
      return const GameStats();
    }
  }

  Future<void> saveStats(GameStats stats) async {
    await _box.put(_statsKey, jsonEncode(stats.toJson()));
  }

  Future<void> recordRunPlayed() async {
    final stats = getStats();
    await saveStats(stats.copyWith(totalRunsPlayed: stats.totalRunsPlayed + 1));
  }

  Future<void> recordRunCompleted({
    required int score,
    required int cellsRevealed,
    required int minesHit,
    required int longestStreak,
    required int deepestZone,
    required int lootCollected,
    required int duration,
    int coinsEarned = 0,
  }) async {
    final stats = getStats();
    await saveStats(
      stats.copyWith(
        totalScore: stats.totalScore + score,
        highestScore: score > stats.highestScore ? score : stats.highestScore,
        totalCellsRevealed: stats.totalCellsRevealed + cellsRevealed,
        totalMinesHit: stats.totalMinesHit + minesHit,
        longestStreak: longestStreak > stats.longestStreak
            ? longestStreak
            : stats.longestStreak,
        deepestZoneReached: deepestZone > stats.deepestZoneReached
            ? deepestZone
            : stats.deepestZoneReached,
        totalLootCollected: stats.totalLootCollected + lootCollected,
        totalTimePlayed: stats.totalTimePlayed + duration,
        totalCoinsEarned: stats.totalCoinsEarned + coinsEarned,
        runsReachingZone2: stats.runsReachingZone2 + (deepestZone >= 2 ? 1 : 0),
        runsReachingZone3: stats.runsReachingZone3 + (deepestZone >= 3 ? 1 : 0),
        runsReachingZone4: stats.runsReachingZone4 + (deepestZone >= 4 ? 1 : 0),
        runsReachingZone5: stats.runsReachingZone5 + (deepestZone >= 5 ? 1 : 0),
      ),
    );
  }

  Future<void> resetStats() async {
    await saveStats(const GameStats());
  }
}
