import 'package:freezed_annotation/freezed_annotation.dart';
import 'power_up.dart';

part 'player_state.freezed.dart';

@freezed
abstract class PlayerState with _$PlayerState {
  const factory PlayerState({
    @Default(3) int hp,
    @Default(3) int maxHp,
    @Default(0) int score,
    @Default(0) int streak,
    @Default(0) int longestStreak,
    @Default(1) int deepestZone,
    @Default(0) int cellsRevealed,
    @Default(0) int minesHit,
    @Default(0) int flagsPlaced,
    @Default(0) int correctFlags,
    @Default([]) List<String> flaggedMinePositions,
    @Default(0) int lootCollected,
    @Default([]) List<PowerUp> powerUps,
    @Default(0) int doubleScoreRemaining,
    @Default(false) bool shieldActive,
    @Default(0) int coinsEarned,
    @Default(1) int coinMultiplier,
  }) = _PlayerState;
}
