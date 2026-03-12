// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'achievements_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AchievementsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AchievementsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AchievementsEvent()';
}


}

/// @nodoc
class $AchievementsEventCopyWith<$Res>  {
$AchievementsEventCopyWith(AchievementsEvent _, $Res Function(AchievementsEvent) __);
}


/// Adds pattern-matching-related methods to [AchievementsEvent].
extension AchievementsEventPatterns on AchievementsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadAchievements value)?  load,TResult Function( TrackAchievementProgress value)?  trackProgress,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadAchievements() when load != null:
return load(_that);case TrackAchievementProgress() when trackProgress != null:
return trackProgress(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadAchievements value)  load,required TResult Function( TrackAchievementProgress value)  trackProgress,}){
final _that = this;
switch (_that) {
case LoadAchievements():
return load(_that);case TrackAchievementProgress():
return trackProgress(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadAchievements value)?  load,TResult? Function( TrackAchievementProgress value)?  trackProgress,}){
final _that = this;
switch (_that) {
case LoadAchievements() when load != null:
return load(_that);case TrackAchievementProgress() when trackProgress != null:
return trackProgress(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( String achievementId,  double progress)?  trackProgress,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadAchievements() when load != null:
return load();case TrackAchievementProgress() when trackProgress != null:
return trackProgress(_that.achievementId,_that.progress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( String achievementId,  double progress)  trackProgress,}) {final _that = this;
switch (_that) {
case LoadAchievements():
return load();case TrackAchievementProgress():
return trackProgress(_that.achievementId,_that.progress);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( String achievementId,  double progress)?  trackProgress,}) {final _that = this;
switch (_that) {
case LoadAchievements() when load != null:
return load();case TrackAchievementProgress() when trackProgress != null:
return trackProgress(_that.achievementId,_that.progress);case _:
  return null;

}
}

}

/// @nodoc


class LoadAchievements implements AchievementsEvent {
  const LoadAchievements();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadAchievements);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AchievementsEvent.load()';
}


}




/// @nodoc


class TrackAchievementProgress implements AchievementsEvent {
  const TrackAchievementProgress({required this.achievementId, required this.progress});
  

 final  String achievementId;
 final  double progress;

/// Create a copy of AchievementsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrackAchievementProgressCopyWith<TrackAchievementProgress> get copyWith => _$TrackAchievementProgressCopyWithImpl<TrackAchievementProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrackAchievementProgress&&(identical(other.achievementId, achievementId) || other.achievementId == achievementId)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode => Object.hash(runtimeType,achievementId,progress);

@override
String toString() {
  return 'AchievementsEvent.trackProgress(achievementId: $achievementId, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $TrackAchievementProgressCopyWith<$Res> implements $AchievementsEventCopyWith<$Res> {
  factory $TrackAchievementProgressCopyWith(TrackAchievementProgress value, $Res Function(TrackAchievementProgress) _then) = _$TrackAchievementProgressCopyWithImpl;
@useResult
$Res call({
 String achievementId, double progress
});




}
/// @nodoc
class _$TrackAchievementProgressCopyWithImpl<$Res>
    implements $TrackAchievementProgressCopyWith<$Res> {
  _$TrackAchievementProgressCopyWithImpl(this._self, this._then);

  final TrackAchievementProgress _self;
  final $Res Function(TrackAchievementProgress) _then;

/// Create a copy of AchievementsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? achievementId = null,Object? progress = null,}) {
  return _then(TrackAchievementProgress(
achievementId: null == achievementId ? _self.achievementId : achievementId // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
