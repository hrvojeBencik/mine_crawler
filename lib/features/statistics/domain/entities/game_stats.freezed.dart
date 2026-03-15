// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GameStats {

// Universal stats
 int get totalRunsPlayed; int get totalScore; int get highestScore; int get totalTimePlayed;// in seconds
// Exploration stats
 int get totalCellsRevealed; int get totalMinesHit; int get totalFlagsPlaced; int get correctFlags;// Streak stats
 int get longestStreak; int get totalStreakResets;// Depth stats
 int get deepestZoneReached; int get runsReachingZone2; int get runsReachingZone3; int get runsReachingZone4; int get runsReachingZone5;// Loot stats
 int get totalLootCollected; int get scannersUsed; int get shieldsUsed; int get medkitsUsed; int get magnetsUsed; int get doubleScoresUsed; int get shieldMinesAbsorbed;// Coin stats
 int get totalCoinsEarned;// Daily challenge stats
 int get dailyChallengesCompleted; int get dailyChallengeCurrentStreak; int get dailyChallengeBestStreak; int get dailyChallengeBestScore;
/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameStatsCopyWith<GameStats> get copyWith => _$GameStatsCopyWithImpl<GameStats>(this as GameStats, _$identity);

  /// Serializes this GameStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameStats&&(identical(other.totalRunsPlayed, totalRunsPlayed) || other.totalRunsPlayed == totalRunsPlayed)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&(identical(other.highestScore, highestScore) || other.highestScore == highestScore)&&(identical(other.totalTimePlayed, totalTimePlayed) || other.totalTimePlayed == totalTimePlayed)&&(identical(other.totalCellsRevealed, totalCellsRevealed) || other.totalCellsRevealed == totalCellsRevealed)&&(identical(other.totalMinesHit, totalMinesHit) || other.totalMinesHit == totalMinesHit)&&(identical(other.totalFlagsPlaced, totalFlagsPlaced) || other.totalFlagsPlaced == totalFlagsPlaced)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.totalStreakResets, totalStreakResets) || other.totalStreakResets == totalStreakResets)&&(identical(other.deepestZoneReached, deepestZoneReached) || other.deepestZoneReached == deepestZoneReached)&&(identical(other.runsReachingZone2, runsReachingZone2) || other.runsReachingZone2 == runsReachingZone2)&&(identical(other.runsReachingZone3, runsReachingZone3) || other.runsReachingZone3 == runsReachingZone3)&&(identical(other.runsReachingZone4, runsReachingZone4) || other.runsReachingZone4 == runsReachingZone4)&&(identical(other.runsReachingZone5, runsReachingZone5) || other.runsReachingZone5 == runsReachingZone5)&&(identical(other.totalLootCollected, totalLootCollected) || other.totalLootCollected == totalLootCollected)&&(identical(other.scannersUsed, scannersUsed) || other.scannersUsed == scannersUsed)&&(identical(other.shieldsUsed, shieldsUsed) || other.shieldsUsed == shieldsUsed)&&(identical(other.medkitsUsed, medkitsUsed) || other.medkitsUsed == medkitsUsed)&&(identical(other.magnetsUsed, magnetsUsed) || other.magnetsUsed == magnetsUsed)&&(identical(other.doubleScoresUsed, doubleScoresUsed) || other.doubleScoresUsed == doubleScoresUsed)&&(identical(other.shieldMinesAbsorbed, shieldMinesAbsorbed) || other.shieldMinesAbsorbed == shieldMinesAbsorbed)&&(identical(other.totalCoinsEarned, totalCoinsEarned) || other.totalCoinsEarned == totalCoinsEarned)&&(identical(other.dailyChallengesCompleted, dailyChallengesCompleted) || other.dailyChallengesCompleted == dailyChallengesCompleted)&&(identical(other.dailyChallengeCurrentStreak, dailyChallengeCurrentStreak) || other.dailyChallengeCurrentStreak == dailyChallengeCurrentStreak)&&(identical(other.dailyChallengeBestStreak, dailyChallengeBestStreak) || other.dailyChallengeBestStreak == dailyChallengeBestStreak)&&(identical(other.dailyChallengeBestScore, dailyChallengeBestScore) || other.dailyChallengeBestScore == dailyChallengeBestScore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,totalRunsPlayed,totalScore,highestScore,totalTimePlayed,totalCellsRevealed,totalMinesHit,totalFlagsPlaced,correctFlags,longestStreak,totalStreakResets,deepestZoneReached,runsReachingZone2,runsReachingZone3,runsReachingZone4,runsReachingZone5,totalLootCollected,scannersUsed,shieldsUsed,medkitsUsed,magnetsUsed,doubleScoresUsed,shieldMinesAbsorbed,totalCoinsEarned,dailyChallengesCompleted,dailyChallengeCurrentStreak,dailyChallengeBestStreak,dailyChallengeBestScore]);

@override
String toString() {
  return 'GameStats(totalRunsPlayed: $totalRunsPlayed, totalScore: $totalScore, highestScore: $highestScore, totalTimePlayed: $totalTimePlayed, totalCellsRevealed: $totalCellsRevealed, totalMinesHit: $totalMinesHit, totalFlagsPlaced: $totalFlagsPlaced, correctFlags: $correctFlags, longestStreak: $longestStreak, totalStreakResets: $totalStreakResets, deepestZoneReached: $deepestZoneReached, runsReachingZone2: $runsReachingZone2, runsReachingZone3: $runsReachingZone3, runsReachingZone4: $runsReachingZone4, runsReachingZone5: $runsReachingZone5, totalLootCollected: $totalLootCollected, scannersUsed: $scannersUsed, shieldsUsed: $shieldsUsed, medkitsUsed: $medkitsUsed, magnetsUsed: $magnetsUsed, doubleScoresUsed: $doubleScoresUsed, shieldMinesAbsorbed: $shieldMinesAbsorbed, totalCoinsEarned: $totalCoinsEarned, dailyChallengesCompleted: $dailyChallengesCompleted, dailyChallengeCurrentStreak: $dailyChallengeCurrentStreak, dailyChallengeBestStreak: $dailyChallengeBestStreak, dailyChallengeBestScore: $dailyChallengeBestScore)';
}


}

/// @nodoc
abstract mixin class $GameStatsCopyWith<$Res>  {
  factory $GameStatsCopyWith(GameStats value, $Res Function(GameStats) _then) = _$GameStatsCopyWithImpl;
@useResult
$Res call({
 int totalRunsPlayed, int totalScore, int highestScore, int totalTimePlayed, int totalCellsRevealed, int totalMinesHit, int totalFlagsPlaced, int correctFlags, int longestStreak, int totalStreakResets, int deepestZoneReached, int runsReachingZone2, int runsReachingZone3, int runsReachingZone4, int runsReachingZone5, int totalLootCollected, int scannersUsed, int shieldsUsed, int medkitsUsed, int magnetsUsed, int doubleScoresUsed, int shieldMinesAbsorbed, int totalCoinsEarned, int dailyChallengesCompleted, int dailyChallengeCurrentStreak, int dailyChallengeBestStreak, int dailyChallengeBestScore
});




}
/// @nodoc
class _$GameStatsCopyWithImpl<$Res>
    implements $GameStatsCopyWith<$Res> {
  _$GameStatsCopyWithImpl(this._self, this._then);

  final GameStats _self;
  final $Res Function(GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalRunsPlayed = null,Object? totalScore = null,Object? highestScore = null,Object? totalTimePlayed = null,Object? totalCellsRevealed = null,Object? totalMinesHit = null,Object? totalFlagsPlaced = null,Object? correctFlags = null,Object? longestStreak = null,Object? totalStreakResets = null,Object? deepestZoneReached = null,Object? runsReachingZone2 = null,Object? runsReachingZone3 = null,Object? runsReachingZone4 = null,Object? runsReachingZone5 = null,Object? totalLootCollected = null,Object? scannersUsed = null,Object? shieldsUsed = null,Object? medkitsUsed = null,Object? magnetsUsed = null,Object? doubleScoresUsed = null,Object? shieldMinesAbsorbed = null,Object? totalCoinsEarned = null,Object? dailyChallengesCompleted = null,Object? dailyChallengeCurrentStreak = null,Object? dailyChallengeBestStreak = null,Object? dailyChallengeBestScore = null,}) {
  return _then(_self.copyWith(
totalRunsPlayed: null == totalRunsPlayed ? _self.totalRunsPlayed : totalRunsPlayed // ignore: cast_nullable_to_non_nullable
as int,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,highestScore: null == highestScore ? _self.highestScore : highestScore // ignore: cast_nullable_to_non_nullable
as int,totalTimePlayed: null == totalTimePlayed ? _self.totalTimePlayed : totalTimePlayed // ignore: cast_nullable_to_non_nullable
as int,totalCellsRevealed: null == totalCellsRevealed ? _self.totalCellsRevealed : totalCellsRevealed // ignore: cast_nullable_to_non_nullable
as int,totalMinesHit: null == totalMinesHit ? _self.totalMinesHit : totalMinesHit // ignore: cast_nullable_to_non_nullable
as int,totalFlagsPlaced: null == totalFlagsPlaced ? _self.totalFlagsPlaced : totalFlagsPlaced // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,totalStreakResets: null == totalStreakResets ? _self.totalStreakResets : totalStreakResets // ignore: cast_nullable_to_non_nullable
as int,deepestZoneReached: null == deepestZoneReached ? _self.deepestZoneReached : deepestZoneReached // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone2: null == runsReachingZone2 ? _self.runsReachingZone2 : runsReachingZone2 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone3: null == runsReachingZone3 ? _self.runsReachingZone3 : runsReachingZone3 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone4: null == runsReachingZone4 ? _self.runsReachingZone4 : runsReachingZone4 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone5: null == runsReachingZone5 ? _self.runsReachingZone5 : runsReachingZone5 // ignore: cast_nullable_to_non_nullable
as int,totalLootCollected: null == totalLootCollected ? _self.totalLootCollected : totalLootCollected // ignore: cast_nullable_to_non_nullable
as int,scannersUsed: null == scannersUsed ? _self.scannersUsed : scannersUsed // ignore: cast_nullable_to_non_nullable
as int,shieldsUsed: null == shieldsUsed ? _self.shieldsUsed : shieldsUsed // ignore: cast_nullable_to_non_nullable
as int,medkitsUsed: null == medkitsUsed ? _self.medkitsUsed : medkitsUsed // ignore: cast_nullable_to_non_nullable
as int,magnetsUsed: null == magnetsUsed ? _self.magnetsUsed : magnetsUsed // ignore: cast_nullable_to_non_nullable
as int,doubleScoresUsed: null == doubleScoresUsed ? _self.doubleScoresUsed : doubleScoresUsed // ignore: cast_nullable_to_non_nullable
as int,shieldMinesAbsorbed: null == shieldMinesAbsorbed ? _self.shieldMinesAbsorbed : shieldMinesAbsorbed // ignore: cast_nullable_to_non_nullable
as int,totalCoinsEarned: null == totalCoinsEarned ? _self.totalCoinsEarned : totalCoinsEarned // ignore: cast_nullable_to_non_nullable
as int,dailyChallengesCompleted: null == dailyChallengesCompleted ? _self.dailyChallengesCompleted : dailyChallengesCompleted // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeCurrentStreak: null == dailyChallengeCurrentStreak ? _self.dailyChallengeCurrentStreak : dailyChallengeCurrentStreak // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeBestStreak: null == dailyChallengeBestStreak ? _self.dailyChallengeBestStreak : dailyChallengeBestStreak // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeBestScore: null == dailyChallengeBestScore ? _self.dailyChallengeBestScore : dailyChallengeBestScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GameStats].
extension GameStatsPatterns on GameStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameStats value)  $default,){
final _that = this;
switch (_that) {
case _GameStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameStats value)?  $default,){
final _that = this;
switch (_that) {
case _GameStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalRunsPlayed,  int totalScore,  int highestScore,  int totalTimePlayed,  int totalCellsRevealed,  int totalMinesHit,  int totalFlagsPlaced,  int correctFlags,  int longestStreak,  int totalStreakResets,  int deepestZoneReached,  int runsReachingZone2,  int runsReachingZone3,  int runsReachingZone4,  int runsReachingZone5,  int totalLootCollected,  int scannersUsed,  int shieldsUsed,  int medkitsUsed,  int magnetsUsed,  int doubleScoresUsed,  int shieldMinesAbsorbed,  int totalCoinsEarned,  int dailyChallengesCompleted,  int dailyChallengeCurrentStreak,  int dailyChallengeBestStreak,  int dailyChallengeBestScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.totalRunsPlayed,_that.totalScore,_that.highestScore,_that.totalTimePlayed,_that.totalCellsRevealed,_that.totalMinesHit,_that.totalFlagsPlaced,_that.correctFlags,_that.longestStreak,_that.totalStreakResets,_that.deepestZoneReached,_that.runsReachingZone2,_that.runsReachingZone3,_that.runsReachingZone4,_that.runsReachingZone5,_that.totalLootCollected,_that.scannersUsed,_that.shieldsUsed,_that.medkitsUsed,_that.magnetsUsed,_that.doubleScoresUsed,_that.shieldMinesAbsorbed,_that.totalCoinsEarned,_that.dailyChallengesCompleted,_that.dailyChallengeCurrentStreak,_that.dailyChallengeBestStreak,_that.dailyChallengeBestScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalRunsPlayed,  int totalScore,  int highestScore,  int totalTimePlayed,  int totalCellsRevealed,  int totalMinesHit,  int totalFlagsPlaced,  int correctFlags,  int longestStreak,  int totalStreakResets,  int deepestZoneReached,  int runsReachingZone2,  int runsReachingZone3,  int runsReachingZone4,  int runsReachingZone5,  int totalLootCollected,  int scannersUsed,  int shieldsUsed,  int medkitsUsed,  int magnetsUsed,  int doubleScoresUsed,  int shieldMinesAbsorbed,  int totalCoinsEarned,  int dailyChallengesCompleted,  int dailyChallengeCurrentStreak,  int dailyChallengeBestStreak,  int dailyChallengeBestScore)  $default,) {final _that = this;
switch (_that) {
case _GameStats():
return $default(_that.totalRunsPlayed,_that.totalScore,_that.highestScore,_that.totalTimePlayed,_that.totalCellsRevealed,_that.totalMinesHit,_that.totalFlagsPlaced,_that.correctFlags,_that.longestStreak,_that.totalStreakResets,_that.deepestZoneReached,_that.runsReachingZone2,_that.runsReachingZone3,_that.runsReachingZone4,_that.runsReachingZone5,_that.totalLootCollected,_that.scannersUsed,_that.shieldsUsed,_that.medkitsUsed,_that.magnetsUsed,_that.doubleScoresUsed,_that.shieldMinesAbsorbed,_that.totalCoinsEarned,_that.dailyChallengesCompleted,_that.dailyChallengeCurrentStreak,_that.dailyChallengeBestStreak,_that.dailyChallengeBestScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalRunsPlayed,  int totalScore,  int highestScore,  int totalTimePlayed,  int totalCellsRevealed,  int totalMinesHit,  int totalFlagsPlaced,  int correctFlags,  int longestStreak,  int totalStreakResets,  int deepestZoneReached,  int runsReachingZone2,  int runsReachingZone3,  int runsReachingZone4,  int runsReachingZone5,  int totalLootCollected,  int scannersUsed,  int shieldsUsed,  int medkitsUsed,  int magnetsUsed,  int doubleScoresUsed,  int shieldMinesAbsorbed,  int totalCoinsEarned,  int dailyChallengesCompleted,  int dailyChallengeCurrentStreak,  int dailyChallengeBestStreak,  int dailyChallengeBestScore)?  $default,) {final _that = this;
switch (_that) {
case _GameStats() when $default != null:
return $default(_that.totalRunsPlayed,_that.totalScore,_that.highestScore,_that.totalTimePlayed,_that.totalCellsRevealed,_that.totalMinesHit,_that.totalFlagsPlaced,_that.correctFlags,_that.longestStreak,_that.totalStreakResets,_that.deepestZoneReached,_that.runsReachingZone2,_that.runsReachingZone3,_that.runsReachingZone4,_that.runsReachingZone5,_that.totalLootCollected,_that.scannersUsed,_that.shieldsUsed,_that.medkitsUsed,_that.magnetsUsed,_that.doubleScoresUsed,_that.shieldMinesAbsorbed,_that.totalCoinsEarned,_that.dailyChallengesCompleted,_that.dailyChallengeCurrentStreak,_that.dailyChallengeBestStreak,_that.dailyChallengeBestScore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GameStats implements GameStats {
  const _GameStats({this.totalRunsPlayed = 0, this.totalScore = 0, this.highestScore = 0, this.totalTimePlayed = 0, this.totalCellsRevealed = 0, this.totalMinesHit = 0, this.totalFlagsPlaced = 0, this.correctFlags = 0, this.longestStreak = 0, this.totalStreakResets = 0, this.deepestZoneReached = 1, this.runsReachingZone2 = 0, this.runsReachingZone3 = 0, this.runsReachingZone4 = 0, this.runsReachingZone5 = 0, this.totalLootCollected = 0, this.scannersUsed = 0, this.shieldsUsed = 0, this.medkitsUsed = 0, this.magnetsUsed = 0, this.doubleScoresUsed = 0, this.shieldMinesAbsorbed = 0, this.totalCoinsEarned = 0, this.dailyChallengesCompleted = 0, this.dailyChallengeCurrentStreak = 0, this.dailyChallengeBestStreak = 0, this.dailyChallengeBestScore = 0});
  factory _GameStats.fromJson(Map<String, dynamic> json) => _$GameStatsFromJson(json);

// Universal stats
@override@JsonKey() final  int totalRunsPlayed;
@override@JsonKey() final  int totalScore;
@override@JsonKey() final  int highestScore;
@override@JsonKey() final  int totalTimePlayed;
// in seconds
// Exploration stats
@override@JsonKey() final  int totalCellsRevealed;
@override@JsonKey() final  int totalMinesHit;
@override@JsonKey() final  int totalFlagsPlaced;
@override@JsonKey() final  int correctFlags;
// Streak stats
@override@JsonKey() final  int longestStreak;
@override@JsonKey() final  int totalStreakResets;
// Depth stats
@override@JsonKey() final  int deepestZoneReached;
@override@JsonKey() final  int runsReachingZone2;
@override@JsonKey() final  int runsReachingZone3;
@override@JsonKey() final  int runsReachingZone4;
@override@JsonKey() final  int runsReachingZone5;
// Loot stats
@override@JsonKey() final  int totalLootCollected;
@override@JsonKey() final  int scannersUsed;
@override@JsonKey() final  int shieldsUsed;
@override@JsonKey() final  int medkitsUsed;
@override@JsonKey() final  int magnetsUsed;
@override@JsonKey() final  int doubleScoresUsed;
@override@JsonKey() final  int shieldMinesAbsorbed;
// Coin stats
@override@JsonKey() final  int totalCoinsEarned;
// Daily challenge stats
@override@JsonKey() final  int dailyChallengesCompleted;
@override@JsonKey() final  int dailyChallengeCurrentStreak;
@override@JsonKey() final  int dailyChallengeBestStreak;
@override@JsonKey() final  int dailyChallengeBestScore;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameStatsCopyWith<_GameStats> get copyWith => __$GameStatsCopyWithImpl<_GameStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GameStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameStats&&(identical(other.totalRunsPlayed, totalRunsPlayed) || other.totalRunsPlayed == totalRunsPlayed)&&(identical(other.totalScore, totalScore) || other.totalScore == totalScore)&&(identical(other.highestScore, highestScore) || other.highestScore == highestScore)&&(identical(other.totalTimePlayed, totalTimePlayed) || other.totalTimePlayed == totalTimePlayed)&&(identical(other.totalCellsRevealed, totalCellsRevealed) || other.totalCellsRevealed == totalCellsRevealed)&&(identical(other.totalMinesHit, totalMinesHit) || other.totalMinesHit == totalMinesHit)&&(identical(other.totalFlagsPlaced, totalFlagsPlaced) || other.totalFlagsPlaced == totalFlagsPlaced)&&(identical(other.correctFlags, correctFlags) || other.correctFlags == correctFlags)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.totalStreakResets, totalStreakResets) || other.totalStreakResets == totalStreakResets)&&(identical(other.deepestZoneReached, deepestZoneReached) || other.deepestZoneReached == deepestZoneReached)&&(identical(other.runsReachingZone2, runsReachingZone2) || other.runsReachingZone2 == runsReachingZone2)&&(identical(other.runsReachingZone3, runsReachingZone3) || other.runsReachingZone3 == runsReachingZone3)&&(identical(other.runsReachingZone4, runsReachingZone4) || other.runsReachingZone4 == runsReachingZone4)&&(identical(other.runsReachingZone5, runsReachingZone5) || other.runsReachingZone5 == runsReachingZone5)&&(identical(other.totalLootCollected, totalLootCollected) || other.totalLootCollected == totalLootCollected)&&(identical(other.scannersUsed, scannersUsed) || other.scannersUsed == scannersUsed)&&(identical(other.shieldsUsed, shieldsUsed) || other.shieldsUsed == shieldsUsed)&&(identical(other.medkitsUsed, medkitsUsed) || other.medkitsUsed == medkitsUsed)&&(identical(other.magnetsUsed, magnetsUsed) || other.magnetsUsed == magnetsUsed)&&(identical(other.doubleScoresUsed, doubleScoresUsed) || other.doubleScoresUsed == doubleScoresUsed)&&(identical(other.shieldMinesAbsorbed, shieldMinesAbsorbed) || other.shieldMinesAbsorbed == shieldMinesAbsorbed)&&(identical(other.totalCoinsEarned, totalCoinsEarned) || other.totalCoinsEarned == totalCoinsEarned)&&(identical(other.dailyChallengesCompleted, dailyChallengesCompleted) || other.dailyChallengesCompleted == dailyChallengesCompleted)&&(identical(other.dailyChallengeCurrentStreak, dailyChallengeCurrentStreak) || other.dailyChallengeCurrentStreak == dailyChallengeCurrentStreak)&&(identical(other.dailyChallengeBestStreak, dailyChallengeBestStreak) || other.dailyChallengeBestStreak == dailyChallengeBestStreak)&&(identical(other.dailyChallengeBestScore, dailyChallengeBestScore) || other.dailyChallengeBestScore == dailyChallengeBestScore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,totalRunsPlayed,totalScore,highestScore,totalTimePlayed,totalCellsRevealed,totalMinesHit,totalFlagsPlaced,correctFlags,longestStreak,totalStreakResets,deepestZoneReached,runsReachingZone2,runsReachingZone3,runsReachingZone4,runsReachingZone5,totalLootCollected,scannersUsed,shieldsUsed,medkitsUsed,magnetsUsed,doubleScoresUsed,shieldMinesAbsorbed,totalCoinsEarned,dailyChallengesCompleted,dailyChallengeCurrentStreak,dailyChallengeBestStreak,dailyChallengeBestScore]);

@override
String toString() {
  return 'GameStats(totalRunsPlayed: $totalRunsPlayed, totalScore: $totalScore, highestScore: $highestScore, totalTimePlayed: $totalTimePlayed, totalCellsRevealed: $totalCellsRevealed, totalMinesHit: $totalMinesHit, totalFlagsPlaced: $totalFlagsPlaced, correctFlags: $correctFlags, longestStreak: $longestStreak, totalStreakResets: $totalStreakResets, deepestZoneReached: $deepestZoneReached, runsReachingZone2: $runsReachingZone2, runsReachingZone3: $runsReachingZone3, runsReachingZone4: $runsReachingZone4, runsReachingZone5: $runsReachingZone5, totalLootCollected: $totalLootCollected, scannersUsed: $scannersUsed, shieldsUsed: $shieldsUsed, medkitsUsed: $medkitsUsed, magnetsUsed: $magnetsUsed, doubleScoresUsed: $doubleScoresUsed, shieldMinesAbsorbed: $shieldMinesAbsorbed, totalCoinsEarned: $totalCoinsEarned, dailyChallengesCompleted: $dailyChallengesCompleted, dailyChallengeCurrentStreak: $dailyChallengeCurrentStreak, dailyChallengeBestStreak: $dailyChallengeBestStreak, dailyChallengeBestScore: $dailyChallengeBestScore)';
}


}

/// @nodoc
abstract mixin class _$GameStatsCopyWith<$Res> implements $GameStatsCopyWith<$Res> {
  factory _$GameStatsCopyWith(_GameStats value, $Res Function(_GameStats) _then) = __$GameStatsCopyWithImpl;
@override @useResult
$Res call({
 int totalRunsPlayed, int totalScore, int highestScore, int totalTimePlayed, int totalCellsRevealed, int totalMinesHit, int totalFlagsPlaced, int correctFlags, int longestStreak, int totalStreakResets, int deepestZoneReached, int runsReachingZone2, int runsReachingZone3, int runsReachingZone4, int runsReachingZone5, int totalLootCollected, int scannersUsed, int shieldsUsed, int medkitsUsed, int magnetsUsed, int doubleScoresUsed, int shieldMinesAbsorbed, int totalCoinsEarned, int dailyChallengesCompleted, int dailyChallengeCurrentStreak, int dailyChallengeBestStreak, int dailyChallengeBestScore
});




}
/// @nodoc
class __$GameStatsCopyWithImpl<$Res>
    implements _$GameStatsCopyWith<$Res> {
  __$GameStatsCopyWithImpl(this._self, this._then);

  final _GameStats _self;
  final $Res Function(_GameStats) _then;

/// Create a copy of GameStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalRunsPlayed = null,Object? totalScore = null,Object? highestScore = null,Object? totalTimePlayed = null,Object? totalCellsRevealed = null,Object? totalMinesHit = null,Object? totalFlagsPlaced = null,Object? correctFlags = null,Object? longestStreak = null,Object? totalStreakResets = null,Object? deepestZoneReached = null,Object? runsReachingZone2 = null,Object? runsReachingZone3 = null,Object? runsReachingZone4 = null,Object? runsReachingZone5 = null,Object? totalLootCollected = null,Object? scannersUsed = null,Object? shieldsUsed = null,Object? medkitsUsed = null,Object? magnetsUsed = null,Object? doubleScoresUsed = null,Object? shieldMinesAbsorbed = null,Object? totalCoinsEarned = null,Object? dailyChallengesCompleted = null,Object? dailyChallengeCurrentStreak = null,Object? dailyChallengeBestStreak = null,Object? dailyChallengeBestScore = null,}) {
  return _then(_GameStats(
totalRunsPlayed: null == totalRunsPlayed ? _self.totalRunsPlayed : totalRunsPlayed // ignore: cast_nullable_to_non_nullable
as int,totalScore: null == totalScore ? _self.totalScore : totalScore // ignore: cast_nullable_to_non_nullable
as int,highestScore: null == highestScore ? _self.highestScore : highestScore // ignore: cast_nullable_to_non_nullable
as int,totalTimePlayed: null == totalTimePlayed ? _self.totalTimePlayed : totalTimePlayed // ignore: cast_nullable_to_non_nullable
as int,totalCellsRevealed: null == totalCellsRevealed ? _self.totalCellsRevealed : totalCellsRevealed // ignore: cast_nullable_to_non_nullable
as int,totalMinesHit: null == totalMinesHit ? _self.totalMinesHit : totalMinesHit // ignore: cast_nullable_to_non_nullable
as int,totalFlagsPlaced: null == totalFlagsPlaced ? _self.totalFlagsPlaced : totalFlagsPlaced // ignore: cast_nullable_to_non_nullable
as int,correctFlags: null == correctFlags ? _self.correctFlags : correctFlags // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,totalStreakResets: null == totalStreakResets ? _self.totalStreakResets : totalStreakResets // ignore: cast_nullable_to_non_nullable
as int,deepestZoneReached: null == deepestZoneReached ? _self.deepestZoneReached : deepestZoneReached // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone2: null == runsReachingZone2 ? _self.runsReachingZone2 : runsReachingZone2 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone3: null == runsReachingZone3 ? _self.runsReachingZone3 : runsReachingZone3 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone4: null == runsReachingZone4 ? _self.runsReachingZone4 : runsReachingZone4 // ignore: cast_nullable_to_non_nullable
as int,runsReachingZone5: null == runsReachingZone5 ? _self.runsReachingZone5 : runsReachingZone5 // ignore: cast_nullable_to_non_nullable
as int,totalLootCollected: null == totalLootCollected ? _self.totalLootCollected : totalLootCollected // ignore: cast_nullable_to_non_nullable
as int,scannersUsed: null == scannersUsed ? _self.scannersUsed : scannersUsed // ignore: cast_nullable_to_non_nullable
as int,shieldsUsed: null == shieldsUsed ? _self.shieldsUsed : shieldsUsed // ignore: cast_nullable_to_non_nullable
as int,medkitsUsed: null == medkitsUsed ? _self.medkitsUsed : medkitsUsed // ignore: cast_nullable_to_non_nullable
as int,magnetsUsed: null == magnetsUsed ? _self.magnetsUsed : magnetsUsed // ignore: cast_nullable_to_non_nullable
as int,doubleScoresUsed: null == doubleScoresUsed ? _self.doubleScoresUsed : doubleScoresUsed // ignore: cast_nullable_to_non_nullable
as int,shieldMinesAbsorbed: null == shieldMinesAbsorbed ? _self.shieldMinesAbsorbed : shieldMinesAbsorbed // ignore: cast_nullable_to_non_nullable
as int,totalCoinsEarned: null == totalCoinsEarned ? _self.totalCoinsEarned : totalCoinsEarned // ignore: cast_nullable_to_non_nullable
as int,dailyChallengesCompleted: null == dailyChallengesCompleted ? _self.dailyChallengesCompleted : dailyChallengesCompleted // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeCurrentStreak: null == dailyChallengeCurrentStreak ? _self.dailyChallengeCurrentStreak : dailyChallengeCurrentStreak // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeBestStreak: null == dailyChallengeBestStreak ? _self.dailyChallengeBestStreak : dailyChallengeBestStreak // ignore: cast_nullable_to_non_nullable
as int,dailyChallengeBestScore: null == dailyChallengeBestScore ? _self.dailyChallengeBestScore : dailyChallengeBestScore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
