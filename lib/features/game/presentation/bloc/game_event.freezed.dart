// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent()';
}


}

/// @nodoc
class $GameEventCopyWith<$Res>  {
$GameEventCopyWith(GameEvent _, $Res Function(GameEvent) __);
}


/// Adds pattern-matching-related methods to [GameEvent].
extension GameEventPatterns on GameEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( StartRun value)?  startRun,TResult Function( StartHardcoreRun value)?  startHardcoreRun,TResult Function( StartDailyChallenge value)?  startDailyChallenge,TResult Function( StartWeeklyChallenge value)?  startWeeklyChallenge,TResult Function( RevealCell value)?  revealCell,TResult Function( ChordReveal value)?  chordReveal,TResult Function( ToggleFlag value)?  toggleFlag,TResult Function( PanViewport value)?  panViewport,TResult Function( ZoomViewport value)?  zoomViewport,TResult Function( SetViewport value)?  setViewport,TResult Function( ActivatePowerUp value)?  activatePowerUp,TResult Function( UsePowerUpOnCell value)?  usePowerUpOnCell,TResult Function( DismissLootPopup value)?  dismissLootPopup,TResult Function( CollectLoot value)?  collectLoot,TResult Function( ContinuePlaying value)?  continuePlaying,TResult Function( PauseGame value)?  pause,TResult Function( ResumeGame value)?  resume,TResult Function( RetryRun value)?  retry,TResult Function( QuitRun value)?  quitRun,TResult Function( DismissMineHitOverlay value)?  dismissMineHitOverlay,TResult Function( DismissZoneTransition value)?  dismissZoneTransition,TResult Function( DismissBiomeCleared value)?  dismissBiomeCleared,TResult Function( ResumeSavedGame value)?  resumeSavedGame,TResult Function( SaveGame value)?  saveGame,TResult Function( DevAddPowerUp value)?  devAddPowerUp,TResult Function( DevSetHp value)?  devSetHp,TResult Function( ClearPendingToast value)?  clearPendingToast,TResult Function( ShowToast value)?  showToast,TResult Function( DoubleRunCoins value)?  doubleRunCoins,required TResult orElse(),}){
final _that = this;
switch (_that) {
case StartRun() when startRun != null:
return startRun(_that);case StartHardcoreRun() when startHardcoreRun != null:
return startHardcoreRun(_that);case StartDailyChallenge() when startDailyChallenge != null:
return startDailyChallenge(_that);case StartWeeklyChallenge() when startWeeklyChallenge != null:
return startWeeklyChallenge(_that);case RevealCell() when revealCell != null:
return revealCell(_that);case ChordReveal() when chordReveal != null:
return chordReveal(_that);case ToggleFlag() when toggleFlag != null:
return toggleFlag(_that);case PanViewport() when panViewport != null:
return panViewport(_that);case ZoomViewport() when zoomViewport != null:
return zoomViewport(_that);case SetViewport() when setViewport != null:
return setViewport(_that);case ActivatePowerUp() when activatePowerUp != null:
return activatePowerUp(_that);case UsePowerUpOnCell() when usePowerUpOnCell != null:
return usePowerUpOnCell(_that);case DismissLootPopup() when dismissLootPopup != null:
return dismissLootPopup(_that);case CollectLoot() when collectLoot != null:
return collectLoot(_that);case ContinuePlaying() when continuePlaying != null:
return continuePlaying(_that);case PauseGame() when pause != null:
return pause(_that);case ResumeGame() when resume != null:
return resume(_that);case RetryRun() when retry != null:
return retry(_that);case QuitRun() when quitRun != null:
return quitRun(_that);case DismissMineHitOverlay() when dismissMineHitOverlay != null:
return dismissMineHitOverlay(_that);case DismissZoneTransition() when dismissZoneTransition != null:
return dismissZoneTransition(_that);case DismissBiomeCleared() when dismissBiomeCleared != null:
return dismissBiomeCleared(_that);case ResumeSavedGame() when resumeSavedGame != null:
return resumeSavedGame(_that);case SaveGame() when saveGame != null:
return saveGame(_that);case DevAddPowerUp() when devAddPowerUp != null:
return devAddPowerUp(_that);case DevSetHp() when devSetHp != null:
return devSetHp(_that);case ClearPendingToast() when clearPendingToast != null:
return clearPendingToast(_that);case ShowToast() when showToast != null:
return showToast(_that);case DoubleRunCoins() when doubleRunCoins != null:
return doubleRunCoins(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( StartRun value)  startRun,required TResult Function( StartHardcoreRun value)  startHardcoreRun,required TResult Function( StartDailyChallenge value)  startDailyChallenge,required TResult Function( StartWeeklyChallenge value)  startWeeklyChallenge,required TResult Function( RevealCell value)  revealCell,required TResult Function( ChordReveal value)  chordReveal,required TResult Function( ToggleFlag value)  toggleFlag,required TResult Function( PanViewport value)  panViewport,required TResult Function( ZoomViewport value)  zoomViewport,required TResult Function( SetViewport value)  setViewport,required TResult Function( ActivatePowerUp value)  activatePowerUp,required TResult Function( UsePowerUpOnCell value)  usePowerUpOnCell,required TResult Function( DismissLootPopup value)  dismissLootPopup,required TResult Function( CollectLoot value)  collectLoot,required TResult Function( ContinuePlaying value)  continuePlaying,required TResult Function( PauseGame value)  pause,required TResult Function( ResumeGame value)  resume,required TResult Function( RetryRun value)  retry,required TResult Function( QuitRun value)  quitRun,required TResult Function( DismissMineHitOverlay value)  dismissMineHitOverlay,required TResult Function( DismissZoneTransition value)  dismissZoneTransition,required TResult Function( DismissBiomeCleared value)  dismissBiomeCleared,required TResult Function( ResumeSavedGame value)  resumeSavedGame,required TResult Function( SaveGame value)  saveGame,required TResult Function( DevAddPowerUp value)  devAddPowerUp,required TResult Function( DevSetHp value)  devSetHp,required TResult Function( ClearPendingToast value)  clearPendingToast,required TResult Function( ShowToast value)  showToast,required TResult Function( DoubleRunCoins value)  doubleRunCoins,}){
final _that = this;
switch (_that) {
case StartRun():
return startRun(_that);case StartHardcoreRun():
return startHardcoreRun(_that);case StartDailyChallenge():
return startDailyChallenge(_that);case StartWeeklyChallenge():
return startWeeklyChallenge(_that);case RevealCell():
return revealCell(_that);case ChordReveal():
return chordReveal(_that);case ToggleFlag():
return toggleFlag(_that);case PanViewport():
return panViewport(_that);case ZoomViewport():
return zoomViewport(_that);case SetViewport():
return setViewport(_that);case ActivatePowerUp():
return activatePowerUp(_that);case UsePowerUpOnCell():
return usePowerUpOnCell(_that);case DismissLootPopup():
return dismissLootPopup(_that);case CollectLoot():
return collectLoot(_that);case ContinuePlaying():
return continuePlaying(_that);case PauseGame():
return pause(_that);case ResumeGame():
return resume(_that);case RetryRun():
return retry(_that);case QuitRun():
return quitRun(_that);case DismissMineHitOverlay():
return dismissMineHitOverlay(_that);case DismissZoneTransition():
return dismissZoneTransition(_that);case DismissBiomeCleared():
return dismissBiomeCleared(_that);case ResumeSavedGame():
return resumeSavedGame(_that);case SaveGame():
return saveGame(_that);case DevAddPowerUp():
return devAddPowerUp(_that);case DevSetHp():
return devSetHp(_that);case ClearPendingToast():
return clearPendingToast(_that);case ShowToast():
return showToast(_that);case DoubleRunCoins():
return doubleRunCoins(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( StartRun value)?  startRun,TResult? Function( StartHardcoreRun value)?  startHardcoreRun,TResult? Function( StartDailyChallenge value)?  startDailyChallenge,TResult? Function( StartWeeklyChallenge value)?  startWeeklyChallenge,TResult? Function( RevealCell value)?  revealCell,TResult? Function( ChordReveal value)?  chordReveal,TResult? Function( ToggleFlag value)?  toggleFlag,TResult? Function( PanViewport value)?  panViewport,TResult? Function( ZoomViewport value)?  zoomViewport,TResult? Function( SetViewport value)?  setViewport,TResult? Function( ActivatePowerUp value)?  activatePowerUp,TResult? Function( UsePowerUpOnCell value)?  usePowerUpOnCell,TResult? Function( DismissLootPopup value)?  dismissLootPopup,TResult? Function( CollectLoot value)?  collectLoot,TResult? Function( ContinuePlaying value)?  continuePlaying,TResult? Function( PauseGame value)?  pause,TResult? Function( ResumeGame value)?  resume,TResult? Function( RetryRun value)?  retry,TResult? Function( QuitRun value)?  quitRun,TResult? Function( DismissMineHitOverlay value)?  dismissMineHitOverlay,TResult? Function( DismissZoneTransition value)?  dismissZoneTransition,TResult? Function( DismissBiomeCleared value)?  dismissBiomeCleared,TResult? Function( ResumeSavedGame value)?  resumeSavedGame,TResult? Function( SaveGame value)?  saveGame,TResult? Function( DevAddPowerUp value)?  devAddPowerUp,TResult? Function( DevSetHp value)?  devSetHp,TResult? Function( ClearPendingToast value)?  clearPendingToast,TResult? Function( ShowToast value)?  showToast,TResult? Function( DoubleRunCoins value)?  doubleRunCoins,}){
final _that = this;
switch (_that) {
case StartRun() when startRun != null:
return startRun(_that);case StartHardcoreRun() when startHardcoreRun != null:
return startHardcoreRun(_that);case StartDailyChallenge() when startDailyChallenge != null:
return startDailyChallenge(_that);case StartWeeklyChallenge() when startWeeklyChallenge != null:
return startWeeklyChallenge(_that);case RevealCell() when revealCell != null:
return revealCell(_that);case ChordReveal() when chordReveal != null:
return chordReveal(_that);case ToggleFlag() when toggleFlag != null:
return toggleFlag(_that);case PanViewport() when panViewport != null:
return panViewport(_that);case ZoomViewport() when zoomViewport != null:
return zoomViewport(_that);case SetViewport() when setViewport != null:
return setViewport(_that);case ActivatePowerUp() when activatePowerUp != null:
return activatePowerUp(_that);case UsePowerUpOnCell() when usePowerUpOnCell != null:
return usePowerUpOnCell(_that);case DismissLootPopup() when dismissLootPopup != null:
return dismissLootPopup(_that);case CollectLoot() when collectLoot != null:
return collectLoot(_that);case ContinuePlaying() when continuePlaying != null:
return continuePlaying(_that);case PauseGame() when pause != null:
return pause(_that);case ResumeGame() when resume != null:
return resume(_that);case RetryRun() when retry != null:
return retry(_that);case QuitRun() when quitRun != null:
return quitRun(_that);case DismissMineHitOverlay() when dismissMineHitOverlay != null:
return dismissMineHitOverlay(_that);case DismissZoneTransition() when dismissZoneTransition != null:
return dismissZoneTransition(_that);case DismissBiomeCleared() when dismissBiomeCleared != null:
return dismissBiomeCleared(_that);case ResumeSavedGame() when resumeSavedGame != null:
return resumeSavedGame(_that);case SaveGame() when saveGame != null:
return saveGame(_that);case DevAddPowerUp() when devAddPowerUp != null:
return devAddPowerUp(_that);case DevSetHp() when devSetHp != null:
return devSetHp(_that);case ClearPendingToast() when clearPendingToast != null:
return clearPendingToast(_that);case ShowToast() when showToast != null:
return showToast(_that);case DoubleRunCoins() when doubleRunCoins != null:
return doubleRunCoins(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int? seed,  ClassicSize? classicSize,  List<RunBoostType> boosts,  bool hasCoinMultiplier)?  startRun,TResult Function( int? seed,  List<RunBoostType> boosts,  bool hasCoinMultiplier)?  startHardcoreRun,TResult Function( DateTime date)?  startDailyChallenge,TResult Function( DateTime date)?  startWeeklyChallenge,TResult Function( int row,  int col)?  revealCell,TResult Function( int row,  int col)?  chordReveal,TResult Function( int row,  int col)?  toggleFlag,TResult Function( double dx,  double dy)?  panViewport,TResult Function( double zoomDelta)?  zoomViewport,TResult Function( double viewportX,  double viewportY,  double zoomLevel,  double screenWidth,  double screenHeight)?  setViewport,TResult Function( int slotIndex)?  activatePowerUp,TResult Function( int row,  int col)?  usePowerUpOnCell,TResult Function()?  dismissLootPopup,TResult Function()?  collectLoot,TResult Function()?  continuePlaying,TResult Function()?  pause,TResult Function()?  resume,TResult Function()?  retry,TResult Function()?  quitRun,TResult Function()?  dismissMineHitOverlay,TResult Function()?  dismissZoneTransition,TResult Function()?  dismissBiomeCleared,TResult Function()?  resumeSavedGame,TResult Function()?  saveGame,TResult Function( PowerUpType powerUpType)?  devAddPowerUp,TResult Function( int hp)?  devSetHp,TResult Function()?  clearPendingToast,TResult Function( String message)?  showToast,TResult Function()?  doubleRunCoins,required TResult orElse(),}) {final _that = this;
switch (_that) {
case StartRun() when startRun != null:
return startRun(_that.seed,_that.classicSize,_that.boosts,_that.hasCoinMultiplier);case StartHardcoreRun() when startHardcoreRun != null:
return startHardcoreRun(_that.seed,_that.boosts,_that.hasCoinMultiplier);case StartDailyChallenge() when startDailyChallenge != null:
return startDailyChallenge(_that.date);case StartWeeklyChallenge() when startWeeklyChallenge != null:
return startWeeklyChallenge(_that.date);case RevealCell() when revealCell != null:
return revealCell(_that.row,_that.col);case ChordReveal() when chordReveal != null:
return chordReveal(_that.row,_that.col);case ToggleFlag() when toggleFlag != null:
return toggleFlag(_that.row,_that.col);case PanViewport() when panViewport != null:
return panViewport(_that.dx,_that.dy);case ZoomViewport() when zoomViewport != null:
return zoomViewport(_that.zoomDelta);case SetViewport() when setViewport != null:
return setViewport(_that.viewportX,_that.viewportY,_that.zoomLevel,_that.screenWidth,_that.screenHeight);case ActivatePowerUp() when activatePowerUp != null:
return activatePowerUp(_that.slotIndex);case UsePowerUpOnCell() when usePowerUpOnCell != null:
return usePowerUpOnCell(_that.row,_that.col);case DismissLootPopup() when dismissLootPopup != null:
return dismissLootPopup();case CollectLoot() when collectLoot != null:
return collectLoot();case ContinuePlaying() when continuePlaying != null:
return continuePlaying();case PauseGame() when pause != null:
return pause();case ResumeGame() when resume != null:
return resume();case RetryRun() when retry != null:
return retry();case QuitRun() when quitRun != null:
return quitRun();case DismissMineHitOverlay() when dismissMineHitOverlay != null:
return dismissMineHitOverlay();case DismissZoneTransition() when dismissZoneTransition != null:
return dismissZoneTransition();case DismissBiomeCleared() when dismissBiomeCleared != null:
return dismissBiomeCleared();case ResumeSavedGame() when resumeSavedGame != null:
return resumeSavedGame();case SaveGame() when saveGame != null:
return saveGame();case DevAddPowerUp() when devAddPowerUp != null:
return devAddPowerUp(_that.powerUpType);case DevSetHp() when devSetHp != null:
return devSetHp(_that.hp);case ClearPendingToast() when clearPendingToast != null:
return clearPendingToast();case ShowToast() when showToast != null:
return showToast(_that.message);case DoubleRunCoins() when doubleRunCoins != null:
return doubleRunCoins();case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int? seed,  ClassicSize? classicSize,  List<RunBoostType> boosts,  bool hasCoinMultiplier)  startRun,required TResult Function( int? seed,  List<RunBoostType> boosts,  bool hasCoinMultiplier)  startHardcoreRun,required TResult Function( DateTime date)  startDailyChallenge,required TResult Function( DateTime date)  startWeeklyChallenge,required TResult Function( int row,  int col)  revealCell,required TResult Function( int row,  int col)  chordReveal,required TResult Function( int row,  int col)  toggleFlag,required TResult Function( double dx,  double dy)  panViewport,required TResult Function( double zoomDelta)  zoomViewport,required TResult Function( double viewportX,  double viewportY,  double zoomLevel,  double screenWidth,  double screenHeight)  setViewport,required TResult Function( int slotIndex)  activatePowerUp,required TResult Function( int row,  int col)  usePowerUpOnCell,required TResult Function()  dismissLootPopup,required TResult Function()  collectLoot,required TResult Function()  continuePlaying,required TResult Function()  pause,required TResult Function()  resume,required TResult Function()  retry,required TResult Function()  quitRun,required TResult Function()  dismissMineHitOverlay,required TResult Function()  dismissZoneTransition,required TResult Function()  dismissBiomeCleared,required TResult Function()  resumeSavedGame,required TResult Function()  saveGame,required TResult Function( PowerUpType powerUpType)  devAddPowerUp,required TResult Function( int hp)  devSetHp,required TResult Function()  clearPendingToast,required TResult Function( String message)  showToast,required TResult Function()  doubleRunCoins,}) {final _that = this;
switch (_that) {
case StartRun():
return startRun(_that.seed,_that.classicSize,_that.boosts,_that.hasCoinMultiplier);case StartHardcoreRun():
return startHardcoreRun(_that.seed,_that.boosts,_that.hasCoinMultiplier);case StartDailyChallenge():
return startDailyChallenge(_that.date);case StartWeeklyChallenge():
return startWeeklyChallenge(_that.date);case RevealCell():
return revealCell(_that.row,_that.col);case ChordReveal():
return chordReveal(_that.row,_that.col);case ToggleFlag():
return toggleFlag(_that.row,_that.col);case PanViewport():
return panViewport(_that.dx,_that.dy);case ZoomViewport():
return zoomViewport(_that.zoomDelta);case SetViewport():
return setViewport(_that.viewportX,_that.viewportY,_that.zoomLevel,_that.screenWidth,_that.screenHeight);case ActivatePowerUp():
return activatePowerUp(_that.slotIndex);case UsePowerUpOnCell():
return usePowerUpOnCell(_that.row,_that.col);case DismissLootPopup():
return dismissLootPopup();case CollectLoot():
return collectLoot();case ContinuePlaying():
return continuePlaying();case PauseGame():
return pause();case ResumeGame():
return resume();case RetryRun():
return retry();case QuitRun():
return quitRun();case DismissMineHitOverlay():
return dismissMineHitOverlay();case DismissZoneTransition():
return dismissZoneTransition();case DismissBiomeCleared():
return dismissBiomeCleared();case ResumeSavedGame():
return resumeSavedGame();case SaveGame():
return saveGame();case DevAddPowerUp():
return devAddPowerUp(_that.powerUpType);case DevSetHp():
return devSetHp(_that.hp);case ClearPendingToast():
return clearPendingToast();case ShowToast():
return showToast(_that.message);case DoubleRunCoins():
return doubleRunCoins();case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int? seed,  ClassicSize? classicSize,  List<RunBoostType> boosts,  bool hasCoinMultiplier)?  startRun,TResult? Function( int? seed,  List<RunBoostType> boosts,  bool hasCoinMultiplier)?  startHardcoreRun,TResult? Function( DateTime date)?  startDailyChallenge,TResult? Function( DateTime date)?  startWeeklyChallenge,TResult? Function( int row,  int col)?  revealCell,TResult? Function( int row,  int col)?  chordReveal,TResult? Function( int row,  int col)?  toggleFlag,TResult? Function( double dx,  double dy)?  panViewport,TResult? Function( double zoomDelta)?  zoomViewport,TResult? Function( double viewportX,  double viewportY,  double zoomLevel,  double screenWidth,  double screenHeight)?  setViewport,TResult? Function( int slotIndex)?  activatePowerUp,TResult? Function( int row,  int col)?  usePowerUpOnCell,TResult? Function()?  dismissLootPopup,TResult? Function()?  collectLoot,TResult? Function()?  continuePlaying,TResult? Function()?  pause,TResult? Function()?  resume,TResult? Function()?  retry,TResult? Function()?  quitRun,TResult? Function()?  dismissMineHitOverlay,TResult? Function()?  dismissZoneTransition,TResult? Function()?  dismissBiomeCleared,TResult? Function()?  resumeSavedGame,TResult? Function()?  saveGame,TResult? Function( PowerUpType powerUpType)?  devAddPowerUp,TResult? Function( int hp)?  devSetHp,TResult? Function()?  clearPendingToast,TResult? Function( String message)?  showToast,TResult? Function()?  doubleRunCoins,}) {final _that = this;
switch (_that) {
case StartRun() when startRun != null:
return startRun(_that.seed,_that.classicSize,_that.boosts,_that.hasCoinMultiplier);case StartHardcoreRun() when startHardcoreRun != null:
return startHardcoreRun(_that.seed,_that.boosts,_that.hasCoinMultiplier);case StartDailyChallenge() when startDailyChallenge != null:
return startDailyChallenge(_that.date);case StartWeeklyChallenge() when startWeeklyChallenge != null:
return startWeeklyChallenge(_that.date);case RevealCell() when revealCell != null:
return revealCell(_that.row,_that.col);case ChordReveal() when chordReveal != null:
return chordReveal(_that.row,_that.col);case ToggleFlag() when toggleFlag != null:
return toggleFlag(_that.row,_that.col);case PanViewport() when panViewport != null:
return panViewport(_that.dx,_that.dy);case ZoomViewport() when zoomViewport != null:
return zoomViewport(_that.zoomDelta);case SetViewport() when setViewport != null:
return setViewport(_that.viewportX,_that.viewportY,_that.zoomLevel,_that.screenWidth,_that.screenHeight);case ActivatePowerUp() when activatePowerUp != null:
return activatePowerUp(_that.slotIndex);case UsePowerUpOnCell() when usePowerUpOnCell != null:
return usePowerUpOnCell(_that.row,_that.col);case DismissLootPopup() when dismissLootPopup != null:
return dismissLootPopup();case CollectLoot() when collectLoot != null:
return collectLoot();case ContinuePlaying() when continuePlaying != null:
return continuePlaying();case PauseGame() when pause != null:
return pause();case ResumeGame() when resume != null:
return resume();case RetryRun() when retry != null:
return retry();case QuitRun() when quitRun != null:
return quitRun();case DismissMineHitOverlay() when dismissMineHitOverlay != null:
return dismissMineHitOverlay();case DismissZoneTransition() when dismissZoneTransition != null:
return dismissZoneTransition();case DismissBiomeCleared() when dismissBiomeCleared != null:
return dismissBiomeCleared();case ResumeSavedGame() when resumeSavedGame != null:
return resumeSavedGame();case SaveGame() when saveGame != null:
return saveGame();case DevAddPowerUp() when devAddPowerUp != null:
return devAddPowerUp(_that.powerUpType);case DevSetHp() when devSetHp != null:
return devSetHp(_that.hp);case ClearPendingToast() when clearPendingToast != null:
return clearPendingToast();case ShowToast() when showToast != null:
return showToast(_that.message);case DoubleRunCoins() when doubleRunCoins != null:
return doubleRunCoins();case _:
  return null;

}
}

}

/// @nodoc


class StartRun implements GameEvent {
  const StartRun({this.seed, this.classicSize, final  List<RunBoostType> boosts = const [], this.hasCoinMultiplier = false}): _boosts = boosts;
  

 final  int? seed;
 final  ClassicSize? classicSize;
 final  List<RunBoostType> _boosts;
@JsonKey() List<RunBoostType> get boosts {
  if (_boosts is EqualUnmodifiableListView) return _boosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_boosts);
}

@JsonKey() final  bool hasCoinMultiplier;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartRunCopyWith<StartRun> get copyWith => _$StartRunCopyWithImpl<StartRun>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartRun&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize)&&const DeepCollectionEquality().equals(other._boosts, _boosts)&&(identical(other.hasCoinMultiplier, hasCoinMultiplier) || other.hasCoinMultiplier == hasCoinMultiplier));
}


@override
int get hashCode => Object.hash(runtimeType,seed,classicSize,const DeepCollectionEquality().hash(_boosts),hasCoinMultiplier);

@override
String toString() {
  return 'GameEvent.startRun(seed: $seed, classicSize: $classicSize, boosts: $boosts, hasCoinMultiplier: $hasCoinMultiplier)';
}


}

/// @nodoc
abstract mixin class $StartRunCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $StartRunCopyWith(StartRun value, $Res Function(StartRun) _then) = _$StartRunCopyWithImpl;
@useResult
$Res call({
 int? seed, ClassicSize? classicSize, List<RunBoostType> boosts, bool hasCoinMultiplier
});




}
/// @nodoc
class _$StartRunCopyWithImpl<$Res>
    implements $StartRunCopyWith<$Res> {
  _$StartRunCopyWithImpl(this._self, this._then);

  final StartRun _self;
  final $Res Function(StartRun) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? seed = freezed,Object? classicSize = freezed,Object? boosts = null,Object? hasCoinMultiplier = null,}) {
  return _then(StartRun(
seed: freezed == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int?,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as ClassicSize?,boosts: null == boosts ? _self._boosts : boosts // ignore: cast_nullable_to_non_nullable
as List<RunBoostType>,hasCoinMultiplier: null == hasCoinMultiplier ? _self.hasCoinMultiplier : hasCoinMultiplier // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class StartHardcoreRun implements GameEvent {
  const StartHardcoreRun({this.seed, final  List<RunBoostType> boosts = const [], this.hasCoinMultiplier = false}): _boosts = boosts;
  

 final  int? seed;
 final  List<RunBoostType> _boosts;
@JsonKey() List<RunBoostType> get boosts {
  if (_boosts is EqualUnmodifiableListView) return _boosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_boosts);
}

@JsonKey() final  bool hasCoinMultiplier;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartHardcoreRunCopyWith<StartHardcoreRun> get copyWith => _$StartHardcoreRunCopyWithImpl<StartHardcoreRun>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartHardcoreRun&&(identical(other.seed, seed) || other.seed == seed)&&const DeepCollectionEquality().equals(other._boosts, _boosts)&&(identical(other.hasCoinMultiplier, hasCoinMultiplier) || other.hasCoinMultiplier == hasCoinMultiplier));
}


@override
int get hashCode => Object.hash(runtimeType,seed,const DeepCollectionEquality().hash(_boosts),hasCoinMultiplier);

@override
String toString() {
  return 'GameEvent.startHardcoreRun(seed: $seed, boosts: $boosts, hasCoinMultiplier: $hasCoinMultiplier)';
}


}

/// @nodoc
abstract mixin class $StartHardcoreRunCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $StartHardcoreRunCopyWith(StartHardcoreRun value, $Res Function(StartHardcoreRun) _then) = _$StartHardcoreRunCopyWithImpl;
@useResult
$Res call({
 int? seed, List<RunBoostType> boosts, bool hasCoinMultiplier
});




}
/// @nodoc
class _$StartHardcoreRunCopyWithImpl<$Res>
    implements $StartHardcoreRunCopyWith<$Res> {
  _$StartHardcoreRunCopyWithImpl(this._self, this._then);

  final StartHardcoreRun _self;
  final $Res Function(StartHardcoreRun) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? seed = freezed,Object? boosts = null,Object? hasCoinMultiplier = null,}) {
  return _then(StartHardcoreRun(
seed: freezed == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int?,boosts: null == boosts ? _self._boosts : boosts // ignore: cast_nullable_to_non_nullable
as List<RunBoostType>,hasCoinMultiplier: null == hasCoinMultiplier ? _self.hasCoinMultiplier : hasCoinMultiplier // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class StartDailyChallenge implements GameEvent {
  const StartDailyChallenge({required this.date});
  

 final  DateTime date;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartDailyChallengeCopyWith<StartDailyChallenge> get copyWith => _$StartDailyChallengeCopyWithImpl<StartDailyChallenge>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartDailyChallenge&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode => Object.hash(runtimeType,date);

@override
String toString() {
  return 'GameEvent.startDailyChallenge(date: $date)';
}


}

/// @nodoc
abstract mixin class $StartDailyChallengeCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $StartDailyChallengeCopyWith(StartDailyChallenge value, $Res Function(StartDailyChallenge) _then) = _$StartDailyChallengeCopyWithImpl;
@useResult
$Res call({
 DateTime date
});




}
/// @nodoc
class _$StartDailyChallengeCopyWithImpl<$Res>
    implements $StartDailyChallengeCopyWith<$Res> {
  _$StartDailyChallengeCopyWithImpl(this._self, this._then);

  final StartDailyChallenge _self;
  final $Res Function(StartDailyChallenge) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,}) {
  return _then(StartDailyChallenge(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class StartWeeklyChallenge implements GameEvent {
  const StartWeeklyChallenge({required this.date});
  

 final  DateTime date;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StartWeeklyChallengeCopyWith<StartWeeklyChallenge> get copyWith => _$StartWeeklyChallengeCopyWithImpl<StartWeeklyChallenge>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StartWeeklyChallenge&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode => Object.hash(runtimeType,date);

@override
String toString() {
  return 'GameEvent.startWeeklyChallenge(date: $date)';
}


}

/// @nodoc
abstract mixin class $StartWeeklyChallengeCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $StartWeeklyChallengeCopyWith(StartWeeklyChallenge value, $Res Function(StartWeeklyChallenge) _then) = _$StartWeeklyChallengeCopyWithImpl;
@useResult
$Res call({
 DateTime date
});




}
/// @nodoc
class _$StartWeeklyChallengeCopyWithImpl<$Res>
    implements $StartWeeklyChallengeCopyWith<$Res> {
  _$StartWeeklyChallengeCopyWithImpl(this._self, this._then);

  final StartWeeklyChallenge _self;
  final $Res Function(StartWeeklyChallenge) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,}) {
  return _then(StartWeeklyChallenge(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class RevealCell implements GameEvent {
  const RevealCell({required this.row, required this.col});
  

 final  int row;
 final  int col;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevealCellCopyWith<RevealCell> get copyWith => _$RevealCellCopyWithImpl<RevealCell>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevealCell&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'GameEvent.revealCell(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class $RevealCellCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $RevealCellCopyWith(RevealCell value, $Res Function(RevealCell) _then) = _$RevealCellCopyWithImpl;
@useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class _$RevealCellCopyWithImpl<$Res>
    implements $RevealCellCopyWith<$Res> {
  _$RevealCellCopyWithImpl(this._self, this._then);

  final RevealCell _self;
  final $Res Function(RevealCell) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,}) {
  return _then(RevealCell(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ChordReveal implements GameEvent {
  const ChordReveal({required this.row, required this.col});
  

 final  int row;
 final  int col;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChordRevealCopyWith<ChordReveal> get copyWith => _$ChordRevealCopyWithImpl<ChordReveal>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChordReveal&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'GameEvent.chordReveal(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class $ChordRevealCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $ChordRevealCopyWith(ChordReveal value, $Res Function(ChordReveal) _then) = _$ChordRevealCopyWithImpl;
@useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class _$ChordRevealCopyWithImpl<$Res>
    implements $ChordRevealCopyWith<$Res> {
  _$ChordRevealCopyWithImpl(this._self, this._then);

  final ChordReveal _self;
  final $Res Function(ChordReveal) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,}) {
  return _then(ChordReveal(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ToggleFlag implements GameEvent {
  const ToggleFlag({required this.row, required this.col});
  

 final  int row;
 final  int col;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToggleFlagCopyWith<ToggleFlag> get copyWith => _$ToggleFlagCopyWithImpl<ToggleFlag>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToggleFlag&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'GameEvent.toggleFlag(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class $ToggleFlagCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $ToggleFlagCopyWith(ToggleFlag value, $Res Function(ToggleFlag) _then) = _$ToggleFlagCopyWithImpl;
@useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class _$ToggleFlagCopyWithImpl<$Res>
    implements $ToggleFlagCopyWith<$Res> {
  _$ToggleFlagCopyWithImpl(this._self, this._then);

  final ToggleFlag _self;
  final $Res Function(ToggleFlag) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,}) {
  return _then(ToggleFlag(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class PanViewport implements GameEvent {
  const PanViewport({required this.dx, required this.dy});
  

 final  double dx;
 final  double dy;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanViewportCopyWith<PanViewport> get copyWith => _$PanViewportCopyWithImpl<PanViewport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanViewport&&(identical(other.dx, dx) || other.dx == dx)&&(identical(other.dy, dy) || other.dy == dy));
}


@override
int get hashCode => Object.hash(runtimeType,dx,dy);

@override
String toString() {
  return 'GameEvent.panViewport(dx: $dx, dy: $dy)';
}


}

/// @nodoc
abstract mixin class $PanViewportCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $PanViewportCopyWith(PanViewport value, $Res Function(PanViewport) _then) = _$PanViewportCopyWithImpl;
@useResult
$Res call({
 double dx, double dy
});




}
/// @nodoc
class _$PanViewportCopyWithImpl<$Res>
    implements $PanViewportCopyWith<$Res> {
  _$PanViewportCopyWithImpl(this._self, this._then);

  final PanViewport _self;
  final $Res Function(PanViewport) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dx = null,Object? dy = null,}) {
  return _then(PanViewport(
dx: null == dx ? _self.dx : dx // ignore: cast_nullable_to_non_nullable
as double,dy: null == dy ? _self.dy : dy // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class ZoomViewport implements GameEvent {
  const ZoomViewport({required this.zoomDelta});
  

 final  double zoomDelta;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoomViewportCopyWith<ZoomViewport> get copyWith => _$ZoomViewportCopyWithImpl<ZoomViewport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ZoomViewport&&(identical(other.zoomDelta, zoomDelta) || other.zoomDelta == zoomDelta));
}


@override
int get hashCode => Object.hash(runtimeType,zoomDelta);

@override
String toString() {
  return 'GameEvent.zoomViewport(zoomDelta: $zoomDelta)';
}


}

/// @nodoc
abstract mixin class $ZoomViewportCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $ZoomViewportCopyWith(ZoomViewport value, $Res Function(ZoomViewport) _then) = _$ZoomViewportCopyWithImpl;
@useResult
$Res call({
 double zoomDelta
});




}
/// @nodoc
class _$ZoomViewportCopyWithImpl<$Res>
    implements $ZoomViewportCopyWith<$Res> {
  _$ZoomViewportCopyWithImpl(this._self, this._then);

  final ZoomViewport _self;
  final $Res Function(ZoomViewport) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? zoomDelta = null,}) {
  return _then(ZoomViewport(
zoomDelta: null == zoomDelta ? _self.zoomDelta : zoomDelta // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SetViewport implements GameEvent {
  const SetViewport({required this.viewportX, required this.viewportY, required this.zoomLevel, this.screenWidth = 0.0, this.screenHeight = 0.0});
  

 final  double viewportX;
 final  double viewportY;
 final  double zoomLevel;
@JsonKey() final  double screenWidth;
@JsonKey() final  double screenHeight;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetViewportCopyWith<SetViewport> get copyWith => _$SetViewportCopyWithImpl<SetViewport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetViewport&&(identical(other.viewportX, viewportX) || other.viewportX == viewportX)&&(identical(other.viewportY, viewportY) || other.viewportY == viewportY)&&(identical(other.zoomLevel, zoomLevel) || other.zoomLevel == zoomLevel)&&(identical(other.screenWidth, screenWidth) || other.screenWidth == screenWidth)&&(identical(other.screenHeight, screenHeight) || other.screenHeight == screenHeight));
}


@override
int get hashCode => Object.hash(runtimeType,viewportX,viewportY,zoomLevel,screenWidth,screenHeight);

@override
String toString() {
  return 'GameEvent.setViewport(viewportX: $viewportX, viewportY: $viewportY, zoomLevel: $zoomLevel, screenWidth: $screenWidth, screenHeight: $screenHeight)';
}


}

/// @nodoc
abstract mixin class $SetViewportCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $SetViewportCopyWith(SetViewport value, $Res Function(SetViewport) _then) = _$SetViewportCopyWithImpl;
@useResult
$Res call({
 double viewportX, double viewportY, double zoomLevel, double screenWidth, double screenHeight
});




}
/// @nodoc
class _$SetViewportCopyWithImpl<$Res>
    implements $SetViewportCopyWith<$Res> {
  _$SetViewportCopyWithImpl(this._self, this._then);

  final SetViewport _self;
  final $Res Function(SetViewport) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? viewportX = null,Object? viewportY = null,Object? zoomLevel = null,Object? screenWidth = null,Object? screenHeight = null,}) {
  return _then(SetViewport(
viewportX: null == viewportX ? _self.viewportX : viewportX // ignore: cast_nullable_to_non_nullable
as double,viewportY: null == viewportY ? _self.viewportY : viewportY // ignore: cast_nullable_to_non_nullable
as double,zoomLevel: null == zoomLevel ? _self.zoomLevel : zoomLevel // ignore: cast_nullable_to_non_nullable
as double,screenWidth: null == screenWidth ? _self.screenWidth : screenWidth // ignore: cast_nullable_to_non_nullable
as double,screenHeight: null == screenHeight ? _self.screenHeight : screenHeight // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class ActivatePowerUp implements GameEvent {
  const ActivatePowerUp({required this.slotIndex});
  

 final  int slotIndex;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivatePowerUpCopyWith<ActivatePowerUp> get copyWith => _$ActivatePowerUpCopyWithImpl<ActivatePowerUp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivatePowerUp&&(identical(other.slotIndex, slotIndex) || other.slotIndex == slotIndex));
}


@override
int get hashCode => Object.hash(runtimeType,slotIndex);

@override
String toString() {
  return 'GameEvent.activatePowerUp(slotIndex: $slotIndex)';
}


}

/// @nodoc
abstract mixin class $ActivatePowerUpCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $ActivatePowerUpCopyWith(ActivatePowerUp value, $Res Function(ActivatePowerUp) _then) = _$ActivatePowerUpCopyWithImpl;
@useResult
$Res call({
 int slotIndex
});




}
/// @nodoc
class _$ActivatePowerUpCopyWithImpl<$Res>
    implements $ActivatePowerUpCopyWith<$Res> {
  _$ActivatePowerUpCopyWithImpl(this._self, this._then);

  final ActivatePowerUp _self;
  final $Res Function(ActivatePowerUp) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? slotIndex = null,}) {
  return _then(ActivatePowerUp(
slotIndex: null == slotIndex ? _self.slotIndex : slotIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class UsePowerUpOnCell implements GameEvent {
  const UsePowerUpOnCell({required this.row, required this.col});
  

 final  int row;
 final  int col;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UsePowerUpOnCellCopyWith<UsePowerUpOnCell> get copyWith => _$UsePowerUpOnCellCopyWithImpl<UsePowerUpOnCell>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UsePowerUpOnCell&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col));
}


@override
int get hashCode => Object.hash(runtimeType,row,col);

@override
String toString() {
  return 'GameEvent.usePowerUpOnCell(row: $row, col: $col)';
}


}

/// @nodoc
abstract mixin class $UsePowerUpOnCellCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $UsePowerUpOnCellCopyWith(UsePowerUpOnCell value, $Res Function(UsePowerUpOnCell) _then) = _$UsePowerUpOnCellCopyWithImpl;
@useResult
$Res call({
 int row, int col
});




}
/// @nodoc
class _$UsePowerUpOnCellCopyWithImpl<$Res>
    implements $UsePowerUpOnCellCopyWith<$Res> {
  _$UsePowerUpOnCellCopyWithImpl(this._self, this._then);

  final UsePowerUpOnCell _self;
  final $Res Function(UsePowerUpOnCell) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,}) {
  return _then(UsePowerUpOnCell(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DismissLootPopup implements GameEvent {
  const DismissLootPopup();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DismissLootPopup);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.dismissLootPopup()';
}


}




/// @nodoc


class CollectLoot implements GameEvent {
  const CollectLoot();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CollectLoot);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.collectLoot()';
}


}




/// @nodoc


class ContinuePlaying implements GameEvent {
  const ContinuePlaying();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContinuePlaying);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.continuePlaying()';
}


}




/// @nodoc


class PauseGame implements GameEvent {
  const PauseGame();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PauseGame);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.pause()';
}


}




/// @nodoc


class ResumeGame implements GameEvent {
  const ResumeGame();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResumeGame);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.resume()';
}


}




/// @nodoc


class RetryRun implements GameEvent {
  const RetryRun();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RetryRun);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.retry()';
}


}




/// @nodoc


class QuitRun implements GameEvent {
  const QuitRun();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuitRun);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.quitRun()';
}


}




/// @nodoc


class DismissMineHitOverlay implements GameEvent {
  const DismissMineHitOverlay();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DismissMineHitOverlay);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.dismissMineHitOverlay()';
}


}




/// @nodoc


class DismissZoneTransition implements GameEvent {
  const DismissZoneTransition();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DismissZoneTransition);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.dismissZoneTransition()';
}


}




/// @nodoc


class DismissBiomeCleared implements GameEvent {
  const DismissBiomeCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DismissBiomeCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.dismissBiomeCleared()';
}


}




/// @nodoc


class ResumeSavedGame implements GameEvent {
  const ResumeSavedGame();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResumeSavedGame);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.resumeSavedGame()';
}


}




/// @nodoc


class SaveGame implements GameEvent {
  const SaveGame();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaveGame);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.saveGame()';
}


}




/// @nodoc


class DevAddPowerUp implements GameEvent {
  const DevAddPowerUp({required this.powerUpType});
  

 final  PowerUpType powerUpType;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevAddPowerUpCopyWith<DevAddPowerUp> get copyWith => _$DevAddPowerUpCopyWithImpl<DevAddPowerUp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevAddPowerUp&&(identical(other.powerUpType, powerUpType) || other.powerUpType == powerUpType));
}


@override
int get hashCode => Object.hash(runtimeType,powerUpType);

@override
String toString() {
  return 'GameEvent.devAddPowerUp(powerUpType: $powerUpType)';
}


}

/// @nodoc
abstract mixin class $DevAddPowerUpCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $DevAddPowerUpCopyWith(DevAddPowerUp value, $Res Function(DevAddPowerUp) _then) = _$DevAddPowerUpCopyWithImpl;
@useResult
$Res call({
 PowerUpType powerUpType
});




}
/// @nodoc
class _$DevAddPowerUpCopyWithImpl<$Res>
    implements $DevAddPowerUpCopyWith<$Res> {
  _$DevAddPowerUpCopyWithImpl(this._self, this._then);

  final DevAddPowerUp _self;
  final $Res Function(DevAddPowerUp) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? powerUpType = null,}) {
  return _then(DevAddPowerUp(
powerUpType: null == powerUpType ? _self.powerUpType : powerUpType // ignore: cast_nullable_to_non_nullable
as PowerUpType,
  ));
}


}

/// @nodoc


class DevSetHp implements GameEvent {
  const DevSetHp({required this.hp});
  

 final  int hp;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevSetHpCopyWith<DevSetHp> get copyWith => _$DevSetHpCopyWithImpl<DevSetHp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevSetHp&&(identical(other.hp, hp) || other.hp == hp));
}


@override
int get hashCode => Object.hash(runtimeType,hp);

@override
String toString() {
  return 'GameEvent.devSetHp(hp: $hp)';
}


}

/// @nodoc
abstract mixin class $DevSetHpCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $DevSetHpCopyWith(DevSetHp value, $Res Function(DevSetHp) _then) = _$DevSetHpCopyWithImpl;
@useResult
$Res call({
 int hp
});




}
/// @nodoc
class _$DevSetHpCopyWithImpl<$Res>
    implements $DevSetHpCopyWith<$Res> {
  _$DevSetHpCopyWithImpl(this._self, this._then);

  final DevSetHp _self;
  final $Res Function(DevSetHp) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hp = null,}) {
  return _then(DevSetHp(
hp: null == hp ? _self.hp : hp // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ClearPendingToast implements GameEvent {
  const ClearPendingToast();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClearPendingToast);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.clearPendingToast()';
}


}




/// @nodoc


class ShowToast implements GameEvent {
  const ShowToast({required this.message});
  

 final  String message;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShowToastCopyWith<ShowToast> get copyWith => _$ShowToastCopyWithImpl<ShowToast>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShowToast&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'GameEvent.showToast(message: $message)';
}


}

/// @nodoc
abstract mixin class $ShowToastCopyWith<$Res> implements $GameEventCopyWith<$Res> {
  factory $ShowToastCopyWith(ShowToast value, $Res Function(ShowToast) _then) = _$ShowToastCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ShowToastCopyWithImpl<$Res>
    implements $ShowToastCopyWith<$Res> {
  _$ShowToastCopyWithImpl(this._self, this._then);

  final ShowToast _self;
  final $Res Function(ShowToast) _then;

/// Create a copy of GameEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ShowToast(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class DoubleRunCoins implements GameEvent {
  const DoubleRunCoins();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoubleRunCoins);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'GameEvent.doubleRunCoins()';
}


}




// dart format on
