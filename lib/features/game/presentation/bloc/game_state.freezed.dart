// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameState {

 GameStatus get status; Board? get board; PlayerState get player; int get seed; bool get isDailyChallenge; DateTime? get runStartTime; RunSummary? get lastRunSummary;// Overlay states
 LootType? get pendingLoot; Cell? get lastDetonatedCell; bool get showMineHitOverlay; bool get showZoneTransition; int get transitionZone;// Biome-cleared celebration (shows when leaving a zone)
 bool get showBiomeCleared; int get clearedBiomeZone;// Power-up targeting mode
 PowerUpType? get targetingPowerUp; int get targetingSlotIndex; PowerUpPhase get powerUpPhase; String? get pendingToast;// Continue (rewarded ad)
 bool get canContinue; int get continueCount;// Daily challenge goal (null for normal runs)
 DailyChallengeGoal? get dailyChallengeGoal;// Date used for this daily challenge (for consistent retry)
 DateTime? get dailyChallengeDate;// Daily challenge cell limit (0 = unlimited) — kept for backward compat
 int get dailyCellsTarget;// Weekly challenge
 bool get isWeeklyChallenge; DailyChallengeGoal? get weeklyChallengeGoal; DateTime? get weeklyChallengeDate;// Classic mode — null means normal adventure mode
 ClassicSize? get classicSize;// Hardcore mode — 1 HP, no loot, max danger from the start
 bool get isHardcoreMode;
/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameStateCopyWith<GameState> get copyWith => _$GameStateCopyWithImpl<GameState>(this as GameState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameState&&(identical(other.status, status) || other.status == status)&&(identical(other.board, board) || other.board == board)&&(identical(other.player, player) || other.player == player)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.isDailyChallenge, isDailyChallenge) || other.isDailyChallenge == isDailyChallenge)&&(identical(other.runStartTime, runStartTime) || other.runStartTime == runStartTime)&&(identical(other.lastRunSummary, lastRunSummary) || other.lastRunSummary == lastRunSummary)&&(identical(other.pendingLoot, pendingLoot) || other.pendingLoot == pendingLoot)&&(identical(other.lastDetonatedCell, lastDetonatedCell) || other.lastDetonatedCell == lastDetonatedCell)&&(identical(other.showMineHitOverlay, showMineHitOverlay) || other.showMineHitOverlay == showMineHitOverlay)&&(identical(other.showZoneTransition, showZoneTransition) || other.showZoneTransition == showZoneTransition)&&(identical(other.transitionZone, transitionZone) || other.transitionZone == transitionZone)&&(identical(other.showBiomeCleared, showBiomeCleared) || other.showBiomeCleared == showBiomeCleared)&&(identical(other.clearedBiomeZone, clearedBiomeZone) || other.clearedBiomeZone == clearedBiomeZone)&&(identical(other.targetingPowerUp, targetingPowerUp) || other.targetingPowerUp == targetingPowerUp)&&(identical(other.targetingSlotIndex, targetingSlotIndex) || other.targetingSlotIndex == targetingSlotIndex)&&(identical(other.powerUpPhase, powerUpPhase) || other.powerUpPhase == powerUpPhase)&&(identical(other.pendingToast, pendingToast) || other.pendingToast == pendingToast)&&(identical(other.canContinue, canContinue) || other.canContinue == canContinue)&&(identical(other.continueCount, continueCount) || other.continueCount == continueCount)&&(identical(other.dailyChallengeGoal, dailyChallengeGoal) || other.dailyChallengeGoal == dailyChallengeGoal)&&(identical(other.dailyChallengeDate, dailyChallengeDate) || other.dailyChallengeDate == dailyChallengeDate)&&(identical(other.dailyCellsTarget, dailyCellsTarget) || other.dailyCellsTarget == dailyCellsTarget)&&(identical(other.isWeeklyChallenge, isWeeklyChallenge) || other.isWeeklyChallenge == isWeeklyChallenge)&&(identical(other.weeklyChallengeGoal, weeklyChallengeGoal) || other.weeklyChallengeGoal == weeklyChallengeGoal)&&(identical(other.weeklyChallengeDate, weeklyChallengeDate) || other.weeklyChallengeDate == weeklyChallengeDate)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize)&&(identical(other.isHardcoreMode, isHardcoreMode) || other.isHardcoreMode == isHardcoreMode));
}


@override
int get hashCode => Object.hashAll([runtimeType,status,board,player,seed,isDailyChallenge,runStartTime,lastRunSummary,pendingLoot,lastDetonatedCell,showMineHitOverlay,showZoneTransition,transitionZone,showBiomeCleared,clearedBiomeZone,targetingPowerUp,targetingSlotIndex,powerUpPhase,pendingToast,canContinue,continueCount,dailyChallengeGoal,dailyChallengeDate,dailyCellsTarget,isWeeklyChallenge,weeklyChallengeGoal,weeklyChallengeDate,classicSize,isHardcoreMode]);

@override
String toString() {
  return 'GameState(status: $status, board: $board, player: $player, seed: $seed, isDailyChallenge: $isDailyChallenge, runStartTime: $runStartTime, lastRunSummary: $lastRunSummary, pendingLoot: $pendingLoot, lastDetonatedCell: $lastDetonatedCell, showMineHitOverlay: $showMineHitOverlay, showZoneTransition: $showZoneTransition, transitionZone: $transitionZone, showBiomeCleared: $showBiomeCleared, clearedBiomeZone: $clearedBiomeZone, targetingPowerUp: $targetingPowerUp, targetingSlotIndex: $targetingSlotIndex, powerUpPhase: $powerUpPhase, pendingToast: $pendingToast, canContinue: $canContinue, continueCount: $continueCount, dailyChallengeGoal: $dailyChallengeGoal, dailyChallengeDate: $dailyChallengeDate, dailyCellsTarget: $dailyCellsTarget, isWeeklyChallenge: $isWeeklyChallenge, weeklyChallengeGoal: $weeklyChallengeGoal, weeklyChallengeDate: $weeklyChallengeDate, classicSize: $classicSize, isHardcoreMode: $isHardcoreMode)';
}


}

/// @nodoc
abstract mixin class $GameStateCopyWith<$Res>  {
  factory $GameStateCopyWith(GameState value, $Res Function(GameState) _then) = _$GameStateCopyWithImpl;
@useResult
$Res call({
 GameStatus status, Board? board, PlayerState player, int seed, bool isDailyChallenge, DateTime? runStartTime, RunSummary? lastRunSummary, LootType? pendingLoot, Cell? lastDetonatedCell, bool showMineHitOverlay, bool showZoneTransition, int transitionZone, bool showBiomeCleared, int clearedBiomeZone, PowerUpType? targetingPowerUp, int targetingSlotIndex, PowerUpPhase powerUpPhase, String? pendingToast, bool canContinue, int continueCount, DailyChallengeGoal? dailyChallengeGoal, DateTime? dailyChallengeDate, int dailyCellsTarget, bool isWeeklyChallenge, DailyChallengeGoal? weeklyChallengeGoal, DateTime? weeklyChallengeDate, ClassicSize? classicSize, bool isHardcoreMode
});


$BoardCopyWith<$Res>? get board;$PlayerStateCopyWith<$Res> get player;$RunSummaryCopyWith<$Res>? get lastRunSummary;$CellCopyWith<$Res>? get lastDetonatedCell;

}
/// @nodoc
class _$GameStateCopyWithImpl<$Res>
    implements $GameStateCopyWith<$Res> {
  _$GameStateCopyWithImpl(this._self, this._then);

  final GameState _self;
  final $Res Function(GameState) _then;

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? board = freezed,Object? player = null,Object? seed = null,Object? isDailyChallenge = null,Object? runStartTime = freezed,Object? lastRunSummary = freezed,Object? pendingLoot = freezed,Object? lastDetonatedCell = freezed,Object? showMineHitOverlay = null,Object? showZoneTransition = null,Object? transitionZone = null,Object? showBiomeCleared = null,Object? clearedBiomeZone = null,Object? targetingPowerUp = freezed,Object? targetingSlotIndex = null,Object? powerUpPhase = null,Object? pendingToast = freezed,Object? canContinue = null,Object? continueCount = null,Object? dailyChallengeGoal = freezed,Object? dailyChallengeDate = freezed,Object? dailyCellsTarget = null,Object? isWeeklyChallenge = null,Object? weeklyChallengeGoal = freezed,Object? weeklyChallengeDate = freezed,Object? classicSize = freezed,Object? isHardcoreMode = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GameStatus,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as Board?,player: null == player ? _self.player : player // ignore: cast_nullable_to_non_nullable
as PlayerState,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,isDailyChallenge: null == isDailyChallenge ? _self.isDailyChallenge : isDailyChallenge // ignore: cast_nullable_to_non_nullable
as bool,runStartTime: freezed == runStartTime ? _self.runStartTime : runStartTime // ignore: cast_nullable_to_non_nullable
as DateTime?,lastRunSummary: freezed == lastRunSummary ? _self.lastRunSummary : lastRunSummary // ignore: cast_nullable_to_non_nullable
as RunSummary?,pendingLoot: freezed == pendingLoot ? _self.pendingLoot : pendingLoot // ignore: cast_nullable_to_non_nullable
as LootType?,lastDetonatedCell: freezed == lastDetonatedCell ? _self.lastDetonatedCell : lastDetonatedCell // ignore: cast_nullable_to_non_nullable
as Cell?,showMineHitOverlay: null == showMineHitOverlay ? _self.showMineHitOverlay : showMineHitOverlay // ignore: cast_nullable_to_non_nullable
as bool,showZoneTransition: null == showZoneTransition ? _self.showZoneTransition : showZoneTransition // ignore: cast_nullable_to_non_nullable
as bool,transitionZone: null == transitionZone ? _self.transitionZone : transitionZone // ignore: cast_nullable_to_non_nullable
as int,showBiomeCleared: null == showBiomeCleared ? _self.showBiomeCleared : showBiomeCleared // ignore: cast_nullable_to_non_nullable
as bool,clearedBiomeZone: null == clearedBiomeZone ? _self.clearedBiomeZone : clearedBiomeZone // ignore: cast_nullable_to_non_nullable
as int,targetingPowerUp: freezed == targetingPowerUp ? _self.targetingPowerUp : targetingPowerUp // ignore: cast_nullable_to_non_nullable
as PowerUpType?,targetingSlotIndex: null == targetingSlotIndex ? _self.targetingSlotIndex : targetingSlotIndex // ignore: cast_nullable_to_non_nullable
as int,powerUpPhase: null == powerUpPhase ? _self.powerUpPhase : powerUpPhase // ignore: cast_nullable_to_non_nullable
as PowerUpPhase,pendingToast: freezed == pendingToast ? _self.pendingToast : pendingToast // ignore: cast_nullable_to_non_nullable
as String?,canContinue: null == canContinue ? _self.canContinue : canContinue // ignore: cast_nullable_to_non_nullable
as bool,continueCount: null == continueCount ? _self.continueCount : continueCount // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeGoal: freezed == dailyChallengeGoal ? _self.dailyChallengeGoal : dailyChallengeGoal // ignore: cast_nullable_to_non_nullable
as DailyChallengeGoal?,dailyChallengeDate: freezed == dailyChallengeDate ? _self.dailyChallengeDate : dailyChallengeDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dailyCellsTarget: null == dailyCellsTarget ? _self.dailyCellsTarget : dailyCellsTarget // ignore: cast_nullable_to_non_nullable
as int,isWeeklyChallenge: null == isWeeklyChallenge ? _self.isWeeklyChallenge : isWeeklyChallenge // ignore: cast_nullable_to_non_nullable
as bool,weeklyChallengeGoal: freezed == weeklyChallengeGoal ? _self.weeklyChallengeGoal : weeklyChallengeGoal // ignore: cast_nullable_to_non_nullable
as DailyChallengeGoal?,weeklyChallengeDate: freezed == weeklyChallengeDate ? _self.weeklyChallengeDate : weeklyChallengeDate // ignore: cast_nullable_to_non_nullable
as DateTime?,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as ClassicSize?,isHardcoreMode: null == isHardcoreMode ? _self.isHardcoreMode : isHardcoreMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoardCopyWith<$Res>? get board {
    if (_self.board == null) {
    return null;
  }

  return $BoardCopyWith<$Res>(_self.board!, (value) {
    return _then(_self.copyWith(board: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayerStateCopyWith<$Res> get player {
  
  return $PlayerStateCopyWith<$Res>(_self.player, (value) {
    return _then(_self.copyWith(player: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunSummaryCopyWith<$Res>? get lastRunSummary {
    if (_self.lastRunSummary == null) {
    return null;
  }

  return $RunSummaryCopyWith<$Res>(_self.lastRunSummary!, (value) {
    return _then(_self.copyWith(lastRunSummary: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CellCopyWith<$Res>? get lastDetonatedCell {
    if (_self.lastDetonatedCell == null) {
    return null;
  }

  return $CellCopyWith<$Res>(_self.lastDetonatedCell!, (value) {
    return _then(_self.copyWith(lastDetonatedCell: value));
  });
}
}


/// Adds pattern-matching-related methods to [GameState].
extension GameStatePatterns on GameState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameState value)  $default,){
final _that = this;
switch (_that) {
case _GameState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameState value)?  $default,){
final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GameStatus status,  Board? board,  PlayerState player,  int seed,  bool isDailyChallenge,  DateTime? runStartTime,  RunSummary? lastRunSummary,  LootType? pendingLoot,  Cell? lastDetonatedCell,  bool showMineHitOverlay,  bool showZoneTransition,  int transitionZone,  bool showBiomeCleared,  int clearedBiomeZone,  PowerUpType? targetingPowerUp,  int targetingSlotIndex,  PowerUpPhase powerUpPhase,  String? pendingToast,  bool canContinue,  int continueCount,  DailyChallengeGoal? dailyChallengeGoal,  DateTime? dailyChallengeDate,  int dailyCellsTarget,  bool isWeeklyChallenge,  DailyChallengeGoal? weeklyChallengeGoal,  DateTime? weeklyChallengeDate,  ClassicSize? classicSize,  bool isHardcoreMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that.status,_that.board,_that.player,_that.seed,_that.isDailyChallenge,_that.runStartTime,_that.lastRunSummary,_that.pendingLoot,_that.lastDetonatedCell,_that.showMineHitOverlay,_that.showZoneTransition,_that.transitionZone,_that.showBiomeCleared,_that.clearedBiomeZone,_that.targetingPowerUp,_that.targetingSlotIndex,_that.powerUpPhase,_that.pendingToast,_that.canContinue,_that.continueCount,_that.dailyChallengeGoal,_that.dailyChallengeDate,_that.dailyCellsTarget,_that.isWeeklyChallenge,_that.weeklyChallengeGoal,_that.weeklyChallengeDate,_that.classicSize,_that.isHardcoreMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GameStatus status,  Board? board,  PlayerState player,  int seed,  bool isDailyChallenge,  DateTime? runStartTime,  RunSummary? lastRunSummary,  LootType? pendingLoot,  Cell? lastDetonatedCell,  bool showMineHitOverlay,  bool showZoneTransition,  int transitionZone,  bool showBiomeCleared,  int clearedBiomeZone,  PowerUpType? targetingPowerUp,  int targetingSlotIndex,  PowerUpPhase powerUpPhase,  String? pendingToast,  bool canContinue,  int continueCount,  DailyChallengeGoal? dailyChallengeGoal,  DateTime? dailyChallengeDate,  int dailyCellsTarget,  bool isWeeklyChallenge,  DailyChallengeGoal? weeklyChallengeGoal,  DateTime? weeklyChallengeDate,  ClassicSize? classicSize,  bool isHardcoreMode)  $default,) {final _that = this;
switch (_that) {
case _GameState():
return $default(_that.status,_that.board,_that.player,_that.seed,_that.isDailyChallenge,_that.runStartTime,_that.lastRunSummary,_that.pendingLoot,_that.lastDetonatedCell,_that.showMineHitOverlay,_that.showZoneTransition,_that.transitionZone,_that.showBiomeCleared,_that.clearedBiomeZone,_that.targetingPowerUp,_that.targetingSlotIndex,_that.powerUpPhase,_that.pendingToast,_that.canContinue,_that.continueCount,_that.dailyChallengeGoal,_that.dailyChallengeDate,_that.dailyCellsTarget,_that.isWeeklyChallenge,_that.weeklyChallengeGoal,_that.weeklyChallengeDate,_that.classicSize,_that.isHardcoreMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GameStatus status,  Board? board,  PlayerState player,  int seed,  bool isDailyChallenge,  DateTime? runStartTime,  RunSummary? lastRunSummary,  LootType? pendingLoot,  Cell? lastDetonatedCell,  bool showMineHitOverlay,  bool showZoneTransition,  int transitionZone,  bool showBiomeCleared,  int clearedBiomeZone,  PowerUpType? targetingPowerUp,  int targetingSlotIndex,  PowerUpPhase powerUpPhase,  String? pendingToast,  bool canContinue,  int continueCount,  DailyChallengeGoal? dailyChallengeGoal,  DateTime? dailyChallengeDate,  int dailyCellsTarget,  bool isWeeklyChallenge,  DailyChallengeGoal? weeklyChallengeGoal,  DateTime? weeklyChallengeDate,  ClassicSize? classicSize,  bool isHardcoreMode)?  $default,) {final _that = this;
switch (_that) {
case _GameState() when $default != null:
return $default(_that.status,_that.board,_that.player,_that.seed,_that.isDailyChallenge,_that.runStartTime,_that.lastRunSummary,_that.pendingLoot,_that.lastDetonatedCell,_that.showMineHitOverlay,_that.showZoneTransition,_that.transitionZone,_that.showBiomeCleared,_that.clearedBiomeZone,_that.targetingPowerUp,_that.targetingSlotIndex,_that.powerUpPhase,_that.pendingToast,_that.canContinue,_that.continueCount,_that.dailyChallengeGoal,_that.dailyChallengeDate,_that.dailyCellsTarget,_that.isWeeklyChallenge,_that.weeklyChallengeGoal,_that.weeklyChallengeDate,_that.classicSize,_that.isHardcoreMode);case _:
  return null;

}
}

}

/// @nodoc


class _GameState extends GameState {
  const _GameState({this.status = GameStatus.idle, this.board, this.player = const PlayerState(), this.seed = 0, this.isDailyChallenge = false, this.runStartTime, this.lastRunSummary, this.pendingLoot, this.lastDetonatedCell, this.showMineHitOverlay = false, this.showZoneTransition = false, this.transitionZone = 0, this.showBiomeCleared = false, this.clearedBiomeZone = 0, this.targetingPowerUp, this.targetingSlotIndex = -1, this.powerUpPhase = PowerUpPhase.idle, this.pendingToast, this.canContinue = false, this.continueCount = 0, this.dailyChallengeGoal, this.dailyChallengeDate, this.dailyCellsTarget = 0, this.isWeeklyChallenge = false, this.weeklyChallengeGoal, this.weeklyChallengeDate, this.classicSize, this.isHardcoreMode = false}): super._();
  

@override@JsonKey() final  GameStatus status;
@override final  Board? board;
@override@JsonKey() final  PlayerState player;
@override@JsonKey() final  int seed;
@override@JsonKey() final  bool isDailyChallenge;
@override final  DateTime? runStartTime;
@override final  RunSummary? lastRunSummary;
// Overlay states
@override final  LootType? pendingLoot;
@override final  Cell? lastDetonatedCell;
@override@JsonKey() final  bool showMineHitOverlay;
@override@JsonKey() final  bool showZoneTransition;
@override@JsonKey() final  int transitionZone;
// Biome-cleared celebration (shows when leaving a zone)
@override@JsonKey() final  bool showBiomeCleared;
@override@JsonKey() final  int clearedBiomeZone;
// Power-up targeting mode
@override final  PowerUpType? targetingPowerUp;
@override@JsonKey() final  int targetingSlotIndex;
@override@JsonKey() final  PowerUpPhase powerUpPhase;
@override final  String? pendingToast;
// Continue (rewarded ad)
@override@JsonKey() final  bool canContinue;
@override@JsonKey() final  int continueCount;
// Daily challenge goal (null for normal runs)
@override final  DailyChallengeGoal? dailyChallengeGoal;
// Date used for this daily challenge (for consistent retry)
@override final  DateTime? dailyChallengeDate;
// Daily challenge cell limit (0 = unlimited) — kept for backward compat
@override@JsonKey() final  int dailyCellsTarget;
// Weekly challenge
@override@JsonKey() final  bool isWeeklyChallenge;
@override final  DailyChallengeGoal? weeklyChallengeGoal;
@override final  DateTime? weeklyChallengeDate;
// Classic mode — null means normal adventure mode
@override final  ClassicSize? classicSize;
// Hardcore mode — 1 HP, no loot, max danger from the start
@override@JsonKey() final  bool isHardcoreMode;

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameStateCopyWith<_GameState> get copyWith => __$GameStateCopyWithImpl<_GameState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameState&&(identical(other.status, status) || other.status == status)&&(identical(other.board, board) || other.board == board)&&(identical(other.player, player) || other.player == player)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.isDailyChallenge, isDailyChallenge) || other.isDailyChallenge == isDailyChallenge)&&(identical(other.runStartTime, runStartTime) || other.runStartTime == runStartTime)&&(identical(other.lastRunSummary, lastRunSummary) || other.lastRunSummary == lastRunSummary)&&(identical(other.pendingLoot, pendingLoot) || other.pendingLoot == pendingLoot)&&(identical(other.lastDetonatedCell, lastDetonatedCell) || other.lastDetonatedCell == lastDetonatedCell)&&(identical(other.showMineHitOverlay, showMineHitOverlay) || other.showMineHitOverlay == showMineHitOverlay)&&(identical(other.showZoneTransition, showZoneTransition) || other.showZoneTransition == showZoneTransition)&&(identical(other.transitionZone, transitionZone) || other.transitionZone == transitionZone)&&(identical(other.showBiomeCleared, showBiomeCleared) || other.showBiomeCleared == showBiomeCleared)&&(identical(other.clearedBiomeZone, clearedBiomeZone) || other.clearedBiomeZone == clearedBiomeZone)&&(identical(other.targetingPowerUp, targetingPowerUp) || other.targetingPowerUp == targetingPowerUp)&&(identical(other.targetingSlotIndex, targetingSlotIndex) || other.targetingSlotIndex == targetingSlotIndex)&&(identical(other.powerUpPhase, powerUpPhase) || other.powerUpPhase == powerUpPhase)&&(identical(other.pendingToast, pendingToast) || other.pendingToast == pendingToast)&&(identical(other.canContinue, canContinue) || other.canContinue == canContinue)&&(identical(other.continueCount, continueCount) || other.continueCount == continueCount)&&(identical(other.dailyChallengeGoal, dailyChallengeGoal) || other.dailyChallengeGoal == dailyChallengeGoal)&&(identical(other.dailyChallengeDate, dailyChallengeDate) || other.dailyChallengeDate == dailyChallengeDate)&&(identical(other.dailyCellsTarget, dailyCellsTarget) || other.dailyCellsTarget == dailyCellsTarget)&&(identical(other.isWeeklyChallenge, isWeeklyChallenge) || other.isWeeklyChallenge == isWeeklyChallenge)&&(identical(other.weeklyChallengeGoal, weeklyChallengeGoal) || other.weeklyChallengeGoal == weeklyChallengeGoal)&&(identical(other.weeklyChallengeDate, weeklyChallengeDate) || other.weeklyChallengeDate == weeklyChallengeDate)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize)&&(identical(other.isHardcoreMode, isHardcoreMode) || other.isHardcoreMode == isHardcoreMode));
}


@override
int get hashCode => Object.hashAll([runtimeType,status,board,player,seed,isDailyChallenge,runStartTime,lastRunSummary,pendingLoot,lastDetonatedCell,showMineHitOverlay,showZoneTransition,transitionZone,showBiomeCleared,clearedBiomeZone,targetingPowerUp,targetingSlotIndex,powerUpPhase,pendingToast,canContinue,continueCount,dailyChallengeGoal,dailyChallengeDate,dailyCellsTarget,isWeeklyChallenge,weeklyChallengeGoal,weeklyChallengeDate,classicSize,isHardcoreMode]);

@override
String toString() {
  return 'GameState(status: $status, board: $board, player: $player, seed: $seed, isDailyChallenge: $isDailyChallenge, runStartTime: $runStartTime, lastRunSummary: $lastRunSummary, pendingLoot: $pendingLoot, lastDetonatedCell: $lastDetonatedCell, showMineHitOverlay: $showMineHitOverlay, showZoneTransition: $showZoneTransition, transitionZone: $transitionZone, showBiomeCleared: $showBiomeCleared, clearedBiomeZone: $clearedBiomeZone, targetingPowerUp: $targetingPowerUp, targetingSlotIndex: $targetingSlotIndex, powerUpPhase: $powerUpPhase, pendingToast: $pendingToast, canContinue: $canContinue, continueCount: $continueCount, dailyChallengeGoal: $dailyChallengeGoal, dailyChallengeDate: $dailyChallengeDate, dailyCellsTarget: $dailyCellsTarget, isWeeklyChallenge: $isWeeklyChallenge, weeklyChallengeGoal: $weeklyChallengeGoal, weeklyChallengeDate: $weeklyChallengeDate, classicSize: $classicSize, isHardcoreMode: $isHardcoreMode)';
}


}

/// @nodoc
abstract mixin class _$GameStateCopyWith<$Res> implements $GameStateCopyWith<$Res> {
  factory _$GameStateCopyWith(_GameState value, $Res Function(_GameState) _then) = __$GameStateCopyWithImpl;
@override @useResult
$Res call({
 GameStatus status, Board? board, PlayerState player, int seed, bool isDailyChallenge, DateTime? runStartTime, RunSummary? lastRunSummary, LootType? pendingLoot, Cell? lastDetonatedCell, bool showMineHitOverlay, bool showZoneTransition, int transitionZone, bool showBiomeCleared, int clearedBiomeZone, PowerUpType? targetingPowerUp, int targetingSlotIndex, PowerUpPhase powerUpPhase, String? pendingToast, bool canContinue, int continueCount, DailyChallengeGoal? dailyChallengeGoal, DateTime? dailyChallengeDate, int dailyCellsTarget, bool isWeeklyChallenge, DailyChallengeGoal? weeklyChallengeGoal, DateTime? weeklyChallengeDate, ClassicSize? classicSize, bool isHardcoreMode
});


@override $BoardCopyWith<$Res>? get board;@override $PlayerStateCopyWith<$Res> get player;@override $RunSummaryCopyWith<$Res>? get lastRunSummary;@override $CellCopyWith<$Res>? get lastDetonatedCell;

}
/// @nodoc
class __$GameStateCopyWithImpl<$Res>
    implements _$GameStateCopyWith<$Res> {
  __$GameStateCopyWithImpl(this._self, this._then);

  final _GameState _self;
  final $Res Function(_GameState) _then;

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? board = freezed,Object? player = null,Object? seed = null,Object? isDailyChallenge = null,Object? runStartTime = freezed,Object? lastRunSummary = freezed,Object? pendingLoot = freezed,Object? lastDetonatedCell = freezed,Object? showMineHitOverlay = null,Object? showZoneTransition = null,Object? transitionZone = null,Object? showBiomeCleared = null,Object? clearedBiomeZone = null,Object? targetingPowerUp = freezed,Object? targetingSlotIndex = null,Object? powerUpPhase = null,Object? pendingToast = freezed,Object? canContinue = null,Object? continueCount = null,Object? dailyChallengeGoal = freezed,Object? dailyChallengeDate = freezed,Object? dailyCellsTarget = null,Object? isWeeklyChallenge = null,Object? weeklyChallengeGoal = freezed,Object? weeklyChallengeDate = freezed,Object? classicSize = freezed,Object? isHardcoreMode = null,}) {
  return _then(_GameState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as GameStatus,board: freezed == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as Board?,player: null == player ? _self.player : player // ignore: cast_nullable_to_non_nullable
as PlayerState,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,isDailyChallenge: null == isDailyChallenge ? _self.isDailyChallenge : isDailyChallenge // ignore: cast_nullable_to_non_nullable
as bool,runStartTime: freezed == runStartTime ? _self.runStartTime : runStartTime // ignore: cast_nullable_to_non_nullable
as DateTime?,lastRunSummary: freezed == lastRunSummary ? _self.lastRunSummary : lastRunSummary // ignore: cast_nullable_to_non_nullable
as RunSummary?,pendingLoot: freezed == pendingLoot ? _self.pendingLoot : pendingLoot // ignore: cast_nullable_to_non_nullable
as LootType?,lastDetonatedCell: freezed == lastDetonatedCell ? _self.lastDetonatedCell : lastDetonatedCell // ignore: cast_nullable_to_non_nullable
as Cell?,showMineHitOverlay: null == showMineHitOverlay ? _self.showMineHitOverlay : showMineHitOverlay // ignore: cast_nullable_to_non_nullable
as bool,showZoneTransition: null == showZoneTransition ? _self.showZoneTransition : showZoneTransition // ignore: cast_nullable_to_non_nullable
as bool,transitionZone: null == transitionZone ? _self.transitionZone : transitionZone // ignore: cast_nullable_to_non_nullable
as int,showBiomeCleared: null == showBiomeCleared ? _self.showBiomeCleared : showBiomeCleared // ignore: cast_nullable_to_non_nullable
as bool,clearedBiomeZone: null == clearedBiomeZone ? _self.clearedBiomeZone : clearedBiomeZone // ignore: cast_nullable_to_non_nullable
as int,targetingPowerUp: freezed == targetingPowerUp ? _self.targetingPowerUp : targetingPowerUp // ignore: cast_nullable_to_non_nullable
as PowerUpType?,targetingSlotIndex: null == targetingSlotIndex ? _self.targetingSlotIndex : targetingSlotIndex // ignore: cast_nullable_to_non_nullable
as int,powerUpPhase: null == powerUpPhase ? _self.powerUpPhase : powerUpPhase // ignore: cast_nullable_to_non_nullable
as PowerUpPhase,pendingToast: freezed == pendingToast ? _self.pendingToast : pendingToast // ignore: cast_nullable_to_non_nullable
as String?,canContinue: null == canContinue ? _self.canContinue : canContinue // ignore: cast_nullable_to_non_nullable
as bool,continueCount: null == continueCount ? _self.continueCount : continueCount // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeGoal: freezed == dailyChallengeGoal ? _self.dailyChallengeGoal : dailyChallengeGoal // ignore: cast_nullable_to_non_nullable
as DailyChallengeGoal?,dailyChallengeDate: freezed == dailyChallengeDate ? _self.dailyChallengeDate : dailyChallengeDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dailyCellsTarget: null == dailyCellsTarget ? _self.dailyCellsTarget : dailyCellsTarget // ignore: cast_nullable_to_non_nullable
as int,isWeeklyChallenge: null == isWeeklyChallenge ? _self.isWeeklyChallenge : isWeeklyChallenge // ignore: cast_nullable_to_non_nullable
as bool,weeklyChallengeGoal: freezed == weeklyChallengeGoal ? _self.weeklyChallengeGoal : weeklyChallengeGoal // ignore: cast_nullable_to_non_nullable
as DailyChallengeGoal?,weeklyChallengeDate: freezed == weeklyChallengeDate ? _self.weeklyChallengeDate : weeklyChallengeDate // ignore: cast_nullable_to_non_nullable
as DateTime?,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as ClassicSize?,isHardcoreMode: null == isHardcoreMode ? _self.isHardcoreMode : isHardcoreMode // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoardCopyWith<$Res>? get board {
    if (_self.board == null) {
    return null;
  }

  return $BoardCopyWith<$Res>(_self.board!, (value) {
    return _then(_self.copyWith(board: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlayerStateCopyWith<$Res> get player {
  
  return $PlayerStateCopyWith<$Res>(_self.player, (value) {
    return _then(_self.copyWith(player: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RunSummaryCopyWith<$Res>? get lastRunSummary {
    if (_self.lastRunSummary == null) {
    return null;
  }

  return $RunSummaryCopyWith<$Res>(_self.lastRunSummary!, (value) {
    return _then(_self.copyWith(lastRunSummary: value));
  });
}/// Create a copy of GameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CellCopyWith<$Res>? get lastDetonatedCell {
    if (_self.lastDetonatedCell == null) {
    return null;
  }

  return $CellCopyWith<$Res>(_self.lastDetonatedCell!, (value) {
    return _then(_self.copyWith(lastDetonatedCell: value));
  });
}
}

// dart format on
