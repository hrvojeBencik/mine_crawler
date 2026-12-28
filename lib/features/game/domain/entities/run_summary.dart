import 'package:freezed_annotation/freezed_annotation.dart';

import 'classic_config.dart';

part 'run_summary.freezed.dart';

@freezed
abstract class RunSummary with _$RunSummary {
  const factory RunSummary({
    required int finalScore,
    required int cellsRevealed,
    required int minesHit,
    required int longestStreak,
    required int deepestZone,
    required int lootCollected,
    required Duration runDuration,
    required DateTime timestamp,
    required int seed,
    @Default(false) bool isNewBest,
    @Default(false) bool isDailyChallenge,
    @Default(false) bool isCompleted,
    @Default(0) int coinsEarned,
    ClassicSize? classicSize,
    @Default(false) bool isHardcoreMode,
    @Default(false) bool isWeeklyChallenge,
    @Default(0) int cellsToNextZone,
    @Default(0) int nextZone,
    @Default(0) int correctFlags,
  }) = _RunSummary;
}
