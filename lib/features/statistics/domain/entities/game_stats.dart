import 'package:freezed_annotation/freezed_annotation.dart';

part 'game_stats.freezed.dart';
part 'game_stats.g.dart';

@freezed
abstract class GameStats with _$GameStats {
  const factory GameStats({
    // Universal stats
    @Default(0) int totalRunsPlayed,
    @Default(0) int totalScore,
    @Default(0) int highestScore,
    @Default(0) int totalTimePlayed, // in seconds
    // Exploration stats
    @Default(0) int totalCellsRevealed,
    @Default(0) int totalMinesHit,
    @Default(0) int totalFlagsPlaced,
    @Default(0) int correctFlags,

    // Streak stats
    @Default(0) int longestStreak,
    @Default(0) int totalStreakResets,

    // Depth stats
    @Default(1) int deepestZoneReached,
    @Default(0) int runsReachingZone2,
    @Default(0) int runsReachingZone3,
    @Default(0) int runsReachingZone4,
    @Default(0) int runsReachingZone5,

    // Loot stats
    @Default(0) int totalLootCollected,
    @Default(0) int scannersUsed,
    @Default(0) int shieldsUsed,
    @Default(0) int medkitsUsed,
    @Default(0) int magnetsUsed,
    @Default(0) int doubleScoresUsed,
    @Default(0) int shieldMinesAbsorbed,

    // Coin stats
    @Default(0) int totalCoinsEarned,

    // Daily challenge stats
    @Default(0) int dailyChallengesCompleted,
    @Default(0) int dailyChallengeCurrentStreak,
    @Default(0) int dailyChallengeBestStreak,
    @Default(0) int dailyChallengeBestScore,
  }) = _GameStats;

  factory GameStats.fromJson(Map<String, dynamic> json) =>
      _$GameStatsFromJson(json);
}
