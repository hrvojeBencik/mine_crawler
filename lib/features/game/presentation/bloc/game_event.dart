import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/power_up.dart';
import '../../domain/entities/run_boost.dart';

part 'game_event.freezed.dart';

@freezed
abstract class GameEvent with _$GameEvent {
  const factory GameEvent.startRun({int? seed, ClassicSize? classicSize, @Default([]) List<RunBoostType> boosts, @Default(false) bool hasCoinMultiplier}) = StartRun;
  const factory GameEvent.startHardcoreRun({int? seed, @Default([]) List<RunBoostType> boosts, @Default(false) bool hasCoinMultiplier}) = StartHardcoreRun;
  const factory GameEvent.startDailyChallenge({required DateTime date}) = StartDailyChallenge;
  const factory GameEvent.startWeeklyChallenge({required DateTime date}) = StartWeeklyChallenge;
  const factory GameEvent.revealCell({required int row, required int col}) =
      RevealCell;
  const factory GameEvent.chordReveal({required int row, required int col}) =
      ChordReveal;
  const factory GameEvent.toggleFlag({required int row, required int col}) =
      ToggleFlag;
  const factory GameEvent.panViewport({
    required double dx,
    required double dy,
  }) = PanViewport;
  const factory GameEvent.zoomViewport({required double zoomDelta}) =
      ZoomViewport;
  const factory GameEvent.setViewport({
    required double viewportX,
    required double viewportY,
    required double zoomLevel,
    @Default(0.0) double screenWidth,
    @Default(0.0) double screenHeight,
  }) = SetViewport;
  const factory GameEvent.activatePowerUp({required int slotIndex}) =
      ActivatePowerUp;
  const factory GameEvent.usePowerUpOnCell({
    required int row,
    required int col,
  }) = UsePowerUpOnCell;
  const factory GameEvent.dismissLootPopup() = DismissLootPopup;
  const factory GameEvent.collectLoot() = CollectLoot;
  const factory GameEvent.continuePlaying() = ContinuePlaying;
  const factory GameEvent.pause() = PauseGame;
  const factory GameEvent.resume() = ResumeGame;
  const factory GameEvent.retry() = RetryRun;
  const factory GameEvent.quitRun() = QuitRun;
  const factory GameEvent.dismissMineHitOverlay() = DismissMineHitOverlay;
  const factory GameEvent.dismissZoneTransition() = DismissZoneTransition;
  const factory GameEvent.dismissBiomeCleared() = DismissBiomeCleared;
  const factory GameEvent.resumeSavedGame() = ResumeSavedGame;
  const factory GameEvent.saveGame() = SaveGame;
  const factory GameEvent.devAddPowerUp({required PowerUpType powerUpType}) =
      DevAddPowerUp;
  const factory GameEvent.devSetHp({required int hp}) = DevSetHp;
  const factory GameEvent.clearPendingToast() = ClearPendingToast;
  const factory GameEvent.showToast({required String message}) = ShowToast;
  const factory GameEvent.doubleRunCoins() = DoubleRunCoins;
}
