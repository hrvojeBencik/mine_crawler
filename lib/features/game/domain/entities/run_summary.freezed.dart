// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'run_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RunSummary {

 int get finalScore; int get cellsRevealed; int get minesHit; int get longestStreak; int get deepestZone; int get lootCollected; Duration get runDuration; DateTime get timestamp; int get seed; bool get isNewBest; bool get isDailyChallenge; bool get isCompleted; int get coinsEarned; ClassicSize? get classicSize; bool get isHardcoreMode; bool get isWeeklyChallenge; int get cellsToNextZone; int get nextZone; int get correctFlags;
/// Create a copy of RunSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunSummaryCopyWith<RunSummary> get copyWith => _$RunSummaryCopyWithImpl<RunSummary>(this as RunSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunSummary&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.cellsRevealed, cellsRevealed) || other.cellsRevealed == cellsRevealed)&&(identical(other.minesHit, minesHit) || other.minesHit == minesHit)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.deepestZone, deepestZone) || other.deepestZone == deepestZone)&&(identical(other.lootCollected, lootCollected) || other.lootCollected == lootCollected)&&(identical(other.runDuration, runDuration) || other.runDuration == runDuration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.isNewBest, isNewBest) || other.isNewBest == isNewBest)&&(identical(other.isDailyChallenge, isDailyChallenge) || other.isDailyChallenge == isDailyChallenge)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.coinsEarned, coinsEarned) || other.coinsEarned == coinsEarned)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize)&&(identical(other.isHardcoreMode, isHardcoreMode) || other.isHardcoreMode == isHardcoreMode)&&(identical(other.isWeeklyChallenge, isWeeklyChallenge) || other.isWeeklyChallenge == isWeeklyChallenge)&&(identical(other.cellsToNextZone, cellsToNextZone) || other.cellsToNextZone == cellsToNextZone)&&(identical(other.nextZone, nextZone) || other.nextZone == nextZone)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags));
}


@override
int get hashCode => Object.hashAll([runtimeType,finalScore,cellsRevealed,minesHit,longestStreak,deepestZone,lootCollected,runDuration,timestamp,seed,isNewBest,isDailyChallenge,isCompleted,coinsEarned,classicSize,isHardcoreMode,isWeeklyChallenge,cellsToNextZone,nextZone,correctFlags]);

@override
String toString() {
  return 'RunSummary(finalScore: $finalScore, cellsRevealed: $cellsRevealed, minesHit: $minesHit, longestStreak: $longestStreak, deepestZone: $deepestZone, lootCollected: $lootCollected, runDuration: $runDuration, timestamp: $timestamp, seed: $seed, isNewBest: $isNewBest, isDailyChallenge: $isDailyChallenge, isCompleted: $isCompleted, coinsEarned: $coinsEarned, classicSize: $classicSize, isHardcoreMode: $isHardcoreMode, isWeeklyChallenge: $isWeeklyChallenge, cellsToNextZone: $cellsToNextZone, nextZone: $nextZone, correctFlags: $correctFlags)';
}


}

/// @nodoc
abstract mixin class $RunSummaryCopyWith<$Res>  {
  factory $RunSummaryCopyWith(RunSummary value, $Res Function(RunSummary) _then) = _$RunSummaryCopyWithImpl;
@useResult
$Res call({
 int finalScore, int cellsRevealed, int minesHit, int longestStreak, int deepestZone, int lootCollected, Duration runDuration, DateTime timestamp, int seed, bool isNewBest, bool isDailyChallenge, bool isCompleted, int coinsEarned, ClassicSize? classicSize, bool isHardcoreMode, bool isWeeklyChallenge, int cellsToNextZone, int nextZone, int correctFlags
});




}
/// @nodoc
class _$RunSummaryCopyWithImpl<$Res>
    implements $RunSummaryCopyWith<$Res> {
  _$RunSummaryCopyWithImpl(this._self, this._then);

  final RunSummary _self;
  final $Res Function(RunSummary) _then;

/// Create a copy of RunSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? finalScore = null,Object? cellsRevealed = null,Object? minesHit = null,Object? longestStreak = null,Object? deepestZone = null,Object? lootCollected = null,Object? runDuration = null,Object? timestamp = null,Object? seed = null,Object? isNewBest = null,Object? isDailyChallenge = null,Object? isCompleted = null,Object? coinsEarned = null,Object? classicSize = freezed,Object? isHardcoreMode = null,Object? isWeeklyChallenge = null,Object? cellsToNextZone = null,Object? nextZone = null,Object? correctFlags = null,}) {
  return _then(_self.copyWith(
finalScore: null == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int,cellsRevealed: null == cellsRevealed ? _self.cellsRevealed : cellsRevealed // ignore: cast_nullable_to_non_nullable
as int,minesHit: null == minesHit ? _self.minesHit : minesHit // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,deepestZone: null == deepestZone ? _self.deepestZone : deepestZone // ignore: cast_nullable_to_non_nullable
as int,lootCollected: null == lootCollected ? _self.lootCollected : lootCollected // ignore: cast_nullable_to_non_nullable
as int,runDuration: null == runDuration ? _self.runDuration : runDuration // ignore: cast_nullable_to_non_nullable
as Duration,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,isNewBest: null == isNewBest ? _self.isNewBest : isNewBest // ignore: cast_nullable_to_non_nullable
as bool,isDailyChallenge: null == isDailyChallenge ? _self.isDailyChallenge : isDailyChallenge // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,coinsEarned: null == coinsEarned ? _self.coinsEarned : coinsEarned // ignore: cast_nullable_to_non_nullable
as int,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as ClassicSize?,isHardcoreMode: null == isHardcoreMode ? _self.isHardcoreMode : isHardcoreMode // ignore: cast_nullable_to_non_nullable
as bool,isWeeklyChallenge: null == isWeeklyChallenge ? _self.isWeeklyChallenge : isWeeklyChallenge // ignore: cast_nullable_to_non_nullable
as bool,cellsToNextZone: null == cellsToNextZone ? _self.cellsToNextZone : cellsToNextZone // ignore: cast_nullable_to_non_nullable
as int,nextZone: null == nextZone ? _self.nextZone : nextZone // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RunSummary].
extension RunSummaryPatterns on RunSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunSummary value)  $default,){
final _that = this;
switch (_that) {
case _RunSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RunSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int finalScore,  int cellsRevealed,  int minesHit,  int longestStreak,  int deepestZone,  int lootCollected,  Duration runDuration,  DateTime timestamp,  int seed,  bool isNewBest,  bool isDailyChallenge,  bool isCompleted,  int coinsEarned,  ClassicSize? classicSize,  bool isHardcoreMode,  bool isWeeklyChallenge,  int cellsToNextZone,  int nextZone,  int correctFlags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunSummary() when $default != null:
return $default(_that.finalScore,_that.cellsRevealed,_that.minesHit,_that.longestStreak,_that.deepestZone,_that.lootCollected,_that.runDuration,_that.timestamp,_that.seed,_that.isNewBest,_that.isDailyChallenge,_that.isCompleted,_that.coinsEarned,_that.classicSize,_that.isHardcoreMode,_that.isWeeklyChallenge,_that.cellsToNextZone,_that.nextZone,_that.correctFlags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int finalScore,  int cellsRevealed,  int minesHit,  int longestStreak,  int deepestZone,  int lootCollected,  Duration runDuration,  DateTime timestamp,  int seed,  bool isNewBest,  bool isDailyChallenge,  bool isCompleted,  int coinsEarned,  ClassicSize? classicSize,  bool isHardcoreMode,  bool isWeeklyChallenge,  int cellsToNextZone,  int nextZone,  int correctFlags)  $default,) {final _that = this;
switch (_that) {
case _RunSummary():
return $default(_that.finalScore,_that.cellsRevealed,_that.minesHit,_that.longestStreak,_that.deepestZone,_that.lootCollected,_that.runDuration,_that.timestamp,_that.seed,_that.isNewBest,_that.isDailyChallenge,_that.isCompleted,_that.coinsEarned,_that.classicSize,_that.isHardcoreMode,_that.isWeeklyChallenge,_that.cellsToNextZone,_that.nextZone,_that.correctFlags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int finalScore,  int cellsRevealed,  int minesHit,  int longestStreak,  int deepestZone,  int lootCollected,  Duration runDuration,  DateTime timestamp,  int seed,  bool isNewBest,  bool isDailyChallenge,  bool isCompleted,  int coinsEarned,  ClassicSize? classicSize,  bool isHardcoreMode,  bool isWeeklyChallenge,  int cellsToNextZone,  int nextZone,  int correctFlags)?  $default,) {final _that = this;
switch (_that) {
case _RunSummary() when $default != null:
return $default(_that.finalScore,_that.cellsRevealed,_that.minesHit,_that.longestStreak,_that.deepestZone,_that.lootCollected,_that.runDuration,_that.timestamp,_that.seed,_that.isNewBest,_that.isDailyChallenge,_that.isCompleted,_that.coinsEarned,_that.classicSize,_that.isHardcoreMode,_that.isWeeklyChallenge,_that.cellsToNextZone,_that.nextZone,_that.correctFlags);case _:
  return null;

}
}

}

/// @nodoc


class _RunSummary implements RunSummary {
  const _RunSummary({required this.finalScore, required this.cellsRevealed, required this.minesHit, required this.longestStreak, required this.deepestZone, required this.lootCollected, required this.runDuration, required this.timestamp, required this.seed, this.isNewBest = false, this.isDailyChallenge = false, this.isCompleted = false, this.coinsEarned = 0, this.classicSize, this.isHardcoreMode = false, this.isWeeklyChallenge = false, this.cellsToNextZone = 0, this.nextZone = 0, this.correctFlags = 0});
  

@override final  int finalScore;
@override final  int cellsRevealed;
@override final  int minesHit;
@override final  int longestStreak;
@override final  int deepestZone;
@override final  int lootCollected;
@override final  Duration runDuration;
@override final  DateTime timestamp;
@override final  int seed;
@override@JsonKey() final  bool isNewBest;
@override@JsonKey() final  bool isDailyChallenge;
@override@JsonKey() final  bool isCompleted;
@override@JsonKey() final  int coinsEarned;
@override final  ClassicSize? classicSize;
@override@JsonKey() final  bool isHardcoreMode;
@override@JsonKey() final  bool isWeeklyChallenge;
@override@JsonKey() final  int cellsToNextZone;
@override@JsonKey() final  int nextZone;
@override@JsonKey() final  int correctFlags;

/// Create a copy of RunSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunSummaryCopyWith<_RunSummary> get copyWith => __$RunSummaryCopyWithImpl<_RunSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunSummary&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore)&&(identical(other.cellsRevealed, cellsRevealed) || other.cellsRevealed == cellsRevealed)&&(identical(other.minesHit, minesHit) || other.minesHit == minesHit)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.deepestZone, deepestZone) || other.deepestZone == deepestZone)&&(identical(other.lootCollected, lootCollected) || other.lootCollected == lootCollected)&&(identical(other.runDuration, runDuration) || other.runDuration == runDuration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.isNewBest, isNewBest) || other.isNewBest == isNewBest)&&(identical(other.isDailyChallenge, isDailyChallenge) || other.isDailyChallenge == isDailyChallenge)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.coinsEarned, coinsEarned) || other.coinsEarned == coinsEarned)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize)&&(identical(other.isHardcoreMode, isHardcoreMode) || other.isHardcoreMode == isHardcoreMode)&&(identical(other.isWeeklyChallenge, isWeeklyChallenge) || other.isWeeklyChallenge == isWeeklyChallenge)&&(identical(other.cellsToNextZone, cellsToNextZone) || other.cellsToNextZone == cellsToNextZone)&&(identical(other.nextZone, nextZone) || other.nextZone == nextZone)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags));
}


@override
int get hashCode => Object.hashAll([runtimeType,finalScore,cellsRevealed,minesHit,longestStreak,deepestZone,lootCollected,runDuration,timestamp,seed,isNewBest,isDailyChallenge,isCompleted,coinsEarned,classicSize,isHardcoreMode,isWeeklyChallenge,cellsToNextZone,nextZone,correctFlags]);

@override
String toString() {
  return 'RunSummary(finalScore: $finalScore, cellsRevealed: $cellsRevealed, minesHit: $minesHit, longestStreak: $longestStreak, deepestZone: $deepestZone, lootCollected: $lootCollected, runDuration: $runDuration, timestamp: $timestamp, seed: $seed, isNewBest: $isNewBest, isDailyChallenge: $isDailyChallenge, isCompleted: $isCompleted, coinsEarned: $coinsEarned, classicSize: $classicSize, isHardcoreMode: $isHardcoreMode, isWeeklyChallenge: $isWeeklyChallenge, cellsToNextZone: $cellsToNextZone, nextZone: $nextZone, correctFlags: $correctFlags)';
}


}

/// @nodoc
abstract mixin class _$RunSummaryCopyWith<$Res> implements $RunSummaryCopyWith<$Res> {
  factory _$RunSummaryCopyWith(_RunSummary value, $Res Function(_RunSummary) _then) = __$RunSummaryCopyWithImpl;
@override @useResult
$Res call({
 int finalScore, int cellsRevealed, int minesHit, int longestStreak, int deepestZone, int lootCollected, Duration runDuration, DateTime timestamp, int seed, bool isNewBest, bool isDailyChallenge, bool isCompleted, int coinsEarned, ClassicSize? classicSize, bool isHardcoreMode, bool isWeeklyChallenge, int cellsToNextZone, int nextZone, int correctFlags
});




}
/// @nodoc
class __$RunSummaryCopyWithImpl<$Res>
    implements _$RunSummaryCopyWith<$Res> {
  __$RunSummaryCopyWithImpl(this._self, this._then);

  final _RunSummary _self;
  final $Res Function(_RunSummary) _then;

/// Create a copy of RunSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? finalScore = null,Object? cellsRevealed = null,Object? minesHit = null,Object? longestStreak = null,Object? deepestZone = null,Object? lootCollected = null,Object? runDuration = null,Object? timestamp = null,Object? seed = null,Object? isNewBest = null,Object? isDailyChallenge = null,Object? isCompleted = null,Object? coinsEarned = null,Object? classicSize = freezed,Object? isHardcoreMode = null,Object? isWeeklyChallenge = null,Object? cellsToNextZone = null,Object? nextZone = null,Object? correctFlags = null,}) {
  return _then(_RunSummary(
finalScore: null == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as int,cellsRevealed: null == cellsRevealed ? _self.cellsRevealed : cellsRevealed // ignore: cast_nullable_to_non_nullable
as int,minesHit: null == minesHit ? _self.minesHit : minesHit // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,deepestZone: null == deepestZone ? _self.deepestZone : deepestZone // ignore: cast_nullable_to_non_nullable
as int,lootCollected: null == lootCollected ? _self.lootCollected : lootCollected // ignore: cast_nullable_to_non_nullable
as int,runDuration: null == runDuration ? _self.runDuration : runDuration // ignore: cast_nullable_to_non_nullable
as Duration,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,isNewBest: null == isNewBest ? _self.isNewBest : isNewBest // ignore: cast_nullable_to_non_nullable
as bool,isDailyChallenge: null == isDailyChallenge ? _self.isDailyChallenge : isDailyChallenge // ignore: cast_nullable_to_non_nullable
as bool,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,coinsEarned: null == coinsEarned ? _self.coinsEarned : coinsEarned // ignore: cast_nullable_to_non_nullable
as int,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as ClassicSize?,isHardcoreMode: null == isHardcoreMode ? _self.isHardcoreMode : isHardcoreMode // ignore: cast_nullable_to_non_nullable
as bool,isWeeklyChallenge: null == isWeeklyChallenge ? _self.isWeeklyChallenge : isWeeklyChallenge // ignore: cast_nullable_to_non_nullable
as bool,cellsToNextZone: null == cellsToNextZone ? _self.cellsToNextZone : cellsToNextZone // ignore: cast_nullable_to_non_nullable
as int,nextZone: null == nextZone ? _self.nextZone : nextZone // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
