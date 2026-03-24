import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/power_up.dart';
import '../../domain/entities/run_summary.dart';

part 'game_state.freezed.dart';

enum GameStatus { idle, playing, paused, runOver }

enum PowerUpPhase { idle, targeting, executing }

@freezed
abstract class GameState with _$GameState {
  const GameState._();

  const factory GameState({
    @Default(GameStatus.idle) GameStatus status,
    Board? board,
    @Default(PlayerState()) PlayerState player,
    @Default(0) int seed,
    @Default(false) bool isDailyChallenge,
    DateTime? runStartTime,
    RunSummary? lastRunSummary,
    // Overlay states
    LootType? pendingLoot,
    Cell? lastDetonatedCell,
    @Default(false) bool showMineHitOverlay,
    @Default(false) bool showZoneTransition,
    @Default(0) int transitionZone,
    // Biome-cleared celebration (shows when leaving a zone)
    @Default(false) bool showBiomeCleared,
    @Default(0) int clearedBiomeZone,
    // Power-up targeting mode
    PowerUpType? targetingPowerUp,
    @Default(-1) int targetingSlotIndex,
    @Default(PowerUpPhase.idle) PowerUpPhase powerUpPhase,
    String? pendingToast,
    // Continue (rewarded ad)
    @Default(false) bool canContinue,
    @Default(0) int continueCount,
    // Daily challenge goal (null for normal runs)
    DailyChallengeGoal? dailyChallengeGoal,
    // Date used for this daily challenge (for consistent retry)
    DateTime? dailyChallengeDate,
    // Daily challenge cell limit (0 = unlimited) — kept for backward compat
    @Default(0) int dailyCellsTarget,
    // Weekly challenge
    @Default(false) bool isWeeklyChallenge,
    DailyChallengeGoal? weeklyChallengeGoal,
    DateTime? weeklyChallengeDate,
    // Classic mode — null means normal adventure mode
    ClassicSize? classicSize,
    // Hardcore mode — 1 HP, no loot, max danger from the start
    @Default(false) bool isHardcoreMode,
  }) = _GameState;

  /// True if playing any classic variant (finite or unlimited).
  bool get isClassicMode => classicSize != null;

  /// True if playing a mode with no boosts (classic or hardcore).
  bool get isVanillaMode => classicSize != null || isHardcoreMode;

  /// True if playing a finite-board classic game (small/medium/large).
  bool get isFiniteBoard =>
      classicSize != null && classicSize != ClassicSize.unlimited;

  /// The classic config for the current game, or null.
  ClassicConfig? get classicConfig =>
      classicSize != null ? ClassicConfig.fromSize(classicSize!) : null;
}
