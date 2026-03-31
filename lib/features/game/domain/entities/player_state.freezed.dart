// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlayerState {

 int get hp; int get maxHp; int get score; int get streak; int get longestStreak; int get deepestZone; int get cellsRevealed; int get minesHit; int get flagsPlaced; int get correctFlags; List<String> get flaggedMinePositions; int get lootCollected; List<PowerUp> get powerUps; int get doubleScoreRemaining; bool get shieldActive; int get coinsEarned; int get coinMultiplier;
/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerStateCopyWith<PlayerState> get copyWith => _$PlayerStateCopyWithImpl<PlayerState>(this as PlayerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerState&&(identical(other.hp, hp) || other.hp == hp)&&(identical(other.maxHp, maxHp) || other.maxHp == maxHp)&&(identical(other.score, score) || other.score == score)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.deepestZone, deepestZone) || other.deepestZone == deepestZone)&&(identical(other.cellsRevealed, cellsRevealed) || other.cellsRevealed == cellsRevealed)&&(identical(other.minesHit, minesHit) || other.minesHit == minesHit)&&(identical(other.flagsPlaced, flagsPlaced) || other.flagsPlaced == flagsPlaced)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags)&&const DeepCollectionEquality().equals(other.flaggedMinePositions, flaggedMinePositions)&&(identical(other.lootCollected, lootCollected) || other.lootCollected == lootCollected)&&const DeepCollectionEquality().equals(other.powerUps, powerUps)&&(identical(other.doubleScoreRemaining, doubleScoreRemaining) || other.doubleScoreRemaining == doubleScoreRemaining)&&(identical(other.shieldActive, shieldActive) || other.shieldActive == shieldActive)&&(identical(other.coinsEarned, coinsEarned) || other.coinsEarned == coinsEarned)&&(identical(other.coinMultiplier, coinMultiplier) || other.coinMultiplier == coinMultiplier));
}


@override
int get hashCode => Object.hash(runtimeType,hp,maxHp,score,streak,longestStreak,deepestZone,cellsRevealed,minesHit,flagsPlaced,correctFlags,const DeepCollectionEquality().hash(flaggedMinePositions),lootCollected,const DeepCollectionEquality().hash(powerUps),doubleScoreRemaining,shieldActive,coinsEarned,coinMultiplier);

@override
String toString() {
  return 'PlayerState(hp: $hp, maxHp: $maxHp, score: $score, streak: $streak, longestStreak: $longestStreak, deepestZone: $deepestZone, cellsRevealed: $cellsRevealed, minesHit: $minesHit, flagsPlaced: $flagsPlaced, correctFlags: $correctFlags, flaggedMinePositions: $flaggedMinePositions, lootCollected: $lootCollected, powerUps: $powerUps, doubleScoreRemaining: $doubleScoreRemaining, shieldActive: $shieldActive, coinsEarned: $coinsEarned, coinMultiplier: $coinMultiplier)';
}


}

/// @nodoc
abstract mixin class $PlayerStateCopyWith<$Res>  {
  factory $PlayerStateCopyWith(PlayerState value, $Res Function(PlayerState) _then) = _$PlayerStateCopyWithImpl;
@useResult
$Res call({
 int hp, int maxHp, int score, int streak, int longestStreak, int deepestZone, int cellsRevealed, int minesHit, int flagsPlaced, int correctFlags, List<String> flaggedMinePositions, int lootCollected, List<PowerUp> powerUps, int doubleScoreRemaining, bool shieldActive, int coinsEarned, int coinMultiplier
});




}
/// @nodoc
class _$PlayerStateCopyWithImpl<$Res>
    implements $PlayerStateCopyWith<$Res> {
  _$PlayerStateCopyWithImpl(this._self, this._then);

  final PlayerState _self;
  final $Res Function(PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hp = null,Object? maxHp = null,Object? score = null,Object? streak = null,Object? longestStreak = null,Object? deepestZone = null,Object? cellsRevealed = null,Object? minesHit = null,Object? flagsPlaced = null,Object? correctFlags = null,Object? flaggedMinePositions = null,Object? lootCollected = null,Object? powerUps = null,Object? doubleScoreRemaining = null,Object? shieldActive = null,Object? coinsEarned = null,Object? coinMultiplier = null,}) {
  return _then(_self.copyWith(
hp: null == hp ? _self.hp : hp // ignore: cast_nullable_to_non_nullable
as int,maxHp: null == maxHp ? _self.maxHp : maxHp // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,deepestZone: null == deepestZone ? _self.deepestZone : deepestZone // ignore: cast_nullable_to_non_nullable
as int,cellsRevealed: null == cellsRevealed ? _self.cellsRevealed : cellsRevealed // ignore: cast_nullable_to_non_nullable
as int,minesHit: null == minesHit ? _self.minesHit : minesHit // ignore: cast_nullable_to_non_nullable
as int,flagsPlaced: null == flagsPlaced ? _self.flagsPlaced : flagsPlaced // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,flaggedMinePositions: null == flaggedMinePositions ? _self.flaggedMinePositions : flaggedMinePositions // ignore: cast_nullable_to_non_nullable
as List<String>,lootCollected: null == lootCollected ? _self.lootCollected : lootCollected // ignore: cast_nullable_to_non_nullable
as int,powerUps: null == powerUps ? _self.powerUps : powerUps // ignore: cast_nullable_to_non_nullable
as List<PowerUp>,doubleScoreRemaining: null == doubleScoreRemaining ? _self.doubleScoreRemaining : doubleScoreRemaining // ignore: cast_nullable_to_non_nullable
as int,shieldActive: null == shieldActive ? _self.shieldActive : shieldActive // ignore: cast_nullable_to_non_nullable
as bool,coinsEarned: null == coinsEarned ? _self.coinsEarned : coinsEarned // ignore: cast_nullable_to_non_nullable
as int,coinMultiplier: null == coinMultiplier ? _self.coinMultiplier : coinMultiplier // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerState].
extension PlayerStatePatterns on PlayerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerState value)  $default,){
final _that = this;
switch (_that) {
case _PlayerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerState value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int hp,  int maxHp,  int score,  int streak,  int longestStreak,  int deepestZone,  int cellsRevealed,  int minesHit,  int flagsPlaced,  int correctFlags,  List<String> flaggedMinePositions,  int lootCollected,  List<PowerUp> powerUps,  int doubleScoreRemaining,  bool shieldActive,  int coinsEarned,  int coinMultiplier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.hp,_that.maxHp,_that.score,_that.streak,_that.longestStreak,_that.deepestZone,_that.cellsRevealed,_that.minesHit,_that.flagsPlaced,_that.correctFlags,_that.flaggedMinePositions,_that.lootCollected,_that.powerUps,_that.doubleScoreRemaining,_that.shieldActive,_that.coinsEarned,_that.coinMultiplier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int hp,  int maxHp,  int score,  int streak,  int longestStreak,  int deepestZone,  int cellsRevealed,  int minesHit,  int flagsPlaced,  int correctFlags,  List<String> flaggedMinePositions,  int lootCollected,  List<PowerUp> powerUps,  int doubleScoreRemaining,  bool shieldActive,  int coinsEarned,  int coinMultiplier)  $default,) {final _that = this;
switch (_that) {
case _PlayerState():
return $default(_that.hp,_that.maxHp,_that.score,_that.streak,_that.longestStreak,_that.deepestZone,_that.cellsRevealed,_that.minesHit,_that.flagsPlaced,_that.correctFlags,_that.flaggedMinePositions,_that.lootCollected,_that.powerUps,_that.doubleScoreRemaining,_that.shieldActive,_that.coinsEarned,_that.coinMultiplier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int hp,  int maxHp,  int score,  int streak,  int longestStreak,  int deepestZone,  int cellsRevealed,  int minesHit,  int flagsPlaced,  int correctFlags,  List<String> flaggedMinePositions,  int lootCollected,  List<PowerUp> powerUps,  int doubleScoreRemaining,  bool shieldActive,  int coinsEarned,  int coinMultiplier)?  $default,) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.hp,_that.maxHp,_that.score,_that.streak,_that.longestStreak,_that.deepestZone,_that.cellsRevealed,_that.minesHit,_that.flagsPlaced,_that.correctFlags,_that.flaggedMinePositions,_that.lootCollected,_that.powerUps,_that.doubleScoreRemaining,_that.shieldActive,_that.coinsEarned,_that.coinMultiplier);case _:
  return null;

}
}

}

/// @nodoc


class _PlayerState implements PlayerState {
  const _PlayerState({this.hp = 3, this.maxHp = 3, this.score = 0, this.streak = 0, this.longestStreak = 0, this.deepestZone = 1, this.cellsRevealed = 0, this.minesHit = 0, this.flagsPlaced = 0, this.correctFlags = 0, final  List<String> flaggedMinePositions = const [], this.lootCollected = 0, final  List<PowerUp> powerUps = const [], this.doubleScoreRemaining = 0, this.shieldActive = false, this.coinsEarned = 0, this.coinMultiplier = 1}): _flaggedMinePositions = flaggedMinePositions,_powerUps = powerUps;
  

@override@JsonKey() final  int hp;
@override@JsonKey() final  int maxHp;
@override@JsonKey() final  int score;
@override@JsonKey() final  int streak;
@override@JsonKey() final  int longestStreak;
@override@JsonKey() final  int deepestZone;
@override@JsonKey() final  int cellsRevealed;
@override@JsonKey() final  int minesHit;
@override@JsonKey() final  int flagsPlaced;
@override@JsonKey() final  int correctFlags;
 final  List<String> _flaggedMinePositions;
@override@JsonKey() List<String> get flaggedMinePositions {
  if (_flaggedMinePositions is EqualUnmodifiableListView) return _flaggedMinePositions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flaggedMinePositions);
}

@override@JsonKey() final  int lootCollected;
 final  List<PowerUp> _powerUps;
@override@JsonKey() List<PowerUp> get powerUps {
  if (_powerUps is EqualUnmodifiableListView) return _powerUps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_powerUps);
}

@override@JsonKey() final  int doubleScoreRemaining;
@override@JsonKey() final  bool shieldActive;
@override@JsonKey() final  int coinsEarned;
@override@JsonKey() final  int coinMultiplier;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerStateCopyWith<_PlayerState> get copyWith => __$PlayerStateCopyWithImpl<_PlayerState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerState&&(identical(other.hp, hp) || other.hp == hp)&&(identical(other.maxHp, maxHp) || other.maxHp == maxHp)&&(identical(other.score, score) || other.score == score)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.deepestZone, deepestZone) || other.deepestZone == deepestZone)&&(identical(other.cellsRevealed, cellsRevealed) || other.cellsRevealed == cellsRevealed)&&(identical(other.minesHit, minesHit) || other.minesHit == minesHit)&&(identical(other.flagsPlaced, flagsPlaced) || other.flagsPlaced == flagsPlaced)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags)&&const DeepCollectionEquality().equals(other._flaggedMinePositions, _flaggedMinePositions)&&(identical(other.lootCollected, lootCollected) || other.lootCollected == lootCollected)&&const DeepCollectionEquality().equals(other._powerUps, _powerUps)&&(identical(other.doubleScoreRemaining, doubleScoreRemaining) || other.doubleScoreRemaining == doubleScoreRemaining)&&(identical(other.shieldActive, shieldActive) || other.shieldActive == shieldActive)&&(identical(other.coinsEarned, coinsEarned) || other.coinsEarned == coinsEarned)&&(identical(other.coinMultiplier, coinMultiplier) || other.coinMultiplier == coinMultiplier));
}


@override
int get hashCode => Object.hash(runtimeType,hp,maxHp,score,streak,longestStreak,deepestZone,cellsRevealed,minesHit,flagsPlaced,correctFlags,const DeepCollectionEquality().hash(_flaggedMinePositions),lootCollected,const DeepCollectionEquality().hash(_powerUps),doubleScoreRemaining,shieldActive,coinsEarned,coinMultiplier);

@override
String toString() {
  return 'PlayerState(hp: $hp, maxHp: $maxHp, score: $score, streak: $streak, longestStreak: $longestStreak, deepestZone: $deepestZone, cellsRevealed: $cellsRevealed, minesHit: $minesHit, flagsPlaced: $flagsPlaced, correctFlags: $correctFlags, flaggedMinePositions: $flaggedMinePositions, lootCollected: $lootCollected, powerUps: $powerUps, doubleScoreRemaining: $doubleScoreRemaining, shieldActive: $shieldActive, coinsEarned: $coinsEarned, coinMultiplier: $coinMultiplier)';
}


}

/// @nodoc
abstract mixin class _$PlayerStateCopyWith<$Res> implements $PlayerStateCopyWith<$Res> {
  factory _$PlayerStateCopyWith(_PlayerState value, $Res Function(_PlayerState) _then) = __$PlayerStateCopyWithImpl;
@override @useResult
$Res call({
 int hp, int maxHp, int score, int streak, int longestStreak, int deepestZone, int cellsRevealed, int minesHit, int flagsPlaced, int correctFlags, List<String> flaggedMinePositions, int lootCollected, List<PowerUp> powerUps, int doubleScoreRemaining, bool shieldActive, int coinsEarned, int coinMultiplier
});




}
/// @nodoc
class __$PlayerStateCopyWithImpl<$Res>
    implements _$PlayerStateCopyWith<$Res> {
  __$PlayerStateCopyWithImpl(this._self, this._then);

  final _PlayerState _self;
  final $Res Function(_PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hp = null,Object? maxHp = null,Object? score = null,Object? streak = null,Object? longestStreak = null,Object? deepestZone = null,Object? cellsRevealed = null,Object? minesHit = null,Object? flagsPlaced = null,Object? correctFlags = null,Object? flaggedMinePositions = null,Object? lootCollected = null,Object? powerUps = null,Object? doubleScoreRemaining = null,Object? shieldActive = null,Object? coinsEarned = null,Object? coinMultiplier = null,}) {
  return _then(_PlayerState(
hp: null == hp ? _self.hp : hp // ignore: cast_nullable_to_non_nullable
as int,maxHp: null == maxHp ? _self.maxHp : maxHp // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,deepestZone: null == deepestZone ? _self.deepestZone : deepestZone // ignore: cast_nullable_to_non_nullable
as int,cellsRevealed: null == cellsRevealed ? _self.cellsRevealed : cellsRevealed // ignore: cast_nullable_to_non_nullable
as int,minesHit: null == minesHit ? _self.minesHit : minesHit // ignore: cast_nullable_to_non_nullable
as int,flagsPlaced: null == flagsPlaced ? _self.flagsPlaced : flagsPlaced // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,flaggedMinePositions: null == flaggedMinePositions ? _self._flaggedMinePositions : flaggedMinePositions // ignore: cast_nullable_to_non_nullable
as List<String>,lootCollected: null == lootCollected ? _self.lootCollected : lootCollected // ignore: cast_nullable_to_non_nullable
as int,powerUps: null == powerUps ? _self._powerUps : powerUps // ignore: cast_nullable_to_non_nullable
as List<PowerUp>,doubleScoreRemaining: null == doubleScoreRemaining ? _self.doubleScoreRemaining : doubleScoreRemaining // ignore: cast_nullable_to_non_nullable
as int,shieldActive: null == shieldActive ? _self.shieldActive : shieldActive // ignore: cast_nullable_to_non_nullable
as bool,coinsEarned: null == coinsEarned ? _self.coinsEarned : coinsEarned // ignore: cast_nullable_to_non_nullable
as int,coinMultiplier: null == coinMultiplier ? _self.coinMultiplier : coinMultiplier // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
