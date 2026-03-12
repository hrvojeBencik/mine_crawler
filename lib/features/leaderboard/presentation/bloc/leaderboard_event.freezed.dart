// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LeaderboardEvent()';
}


}

/// @nodoc
class $LeaderboardEventCopyWith<$Res>  {
$LeaderboardEventCopyWith(LeaderboardEvent _, $Res Function(LeaderboardEvent) __);
}


/// Adds pattern-matching-related methods to [LeaderboardEvent].
extension LeaderboardEventPatterns on LeaderboardEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadTopScores value)?  loadTopScores,TResult Function( LoadUserScores value)?  loadUserScores,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadTopScores() when loadTopScores != null:
return loadTopScores(_that);case LoadUserScores() when loadUserScores != null:
return loadUserScores(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadTopScores value)  loadTopScores,required TResult Function( LoadUserScores value)  loadUserScores,}){
final _that = this;
switch (_that) {
case LoadTopScores():
return loadTopScores(_that);case LoadUserScores():
return loadUserScores(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadTopScores value)?  loadTopScores,TResult? Function( LoadUserScores value)?  loadUserScores,}){
final _that = this;
switch (_that) {
case LoadTopScores() when loadTopScores != null:
return loadTopScores(_that);case LoadUserScores() when loadUserScores != null:
return loadUserScores(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String mode,  String? classicSize)?  loadTopScores,TResult Function( String uid)?  loadUserScores,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadTopScores() when loadTopScores != null:
return loadTopScores(_that.mode,_that.classicSize);case LoadUserScores() when loadUserScores != null:
return loadUserScores(_that.uid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String mode,  String? classicSize)  loadTopScores,required TResult Function( String uid)  loadUserScores,}) {final _that = this;
switch (_that) {
case LoadTopScores():
return loadTopScores(_that.mode,_that.classicSize);case LoadUserScores():
return loadUserScores(_that.uid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String mode,  String? classicSize)?  loadTopScores,TResult? Function( String uid)?  loadUserScores,}) {final _that = this;
switch (_that) {
case LoadTopScores() when loadTopScores != null:
return loadTopScores(_that.mode,_that.classicSize);case LoadUserScores() when loadUserScores != null:
return loadUserScores(_that.uid);case _:
  return null;

}
}

}

/// @nodoc


class LoadTopScores implements LeaderboardEvent {
  const LoadTopScores({required this.mode, this.classicSize});
  

 final  String mode;
 final  String? classicSize;

/// Create a copy of LeaderboardEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadTopScoresCopyWith<LoadTopScores> get copyWith => _$LoadTopScoresCopyWithImpl<LoadTopScores>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadTopScores&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.classicSize, classicSize) || other.classicSize == classicSize));
}


@override
int get hashCode => Object.hash(runtimeType,mode,classicSize);

@override
String toString() {
  return 'LeaderboardEvent.loadTopScores(mode: $mode, classicSize: $classicSize)';
}


}

/// @nodoc
abstract mixin class $LoadTopScoresCopyWith<$Res> implements $LeaderboardEventCopyWith<$Res> {
  factory $LoadTopScoresCopyWith(LoadTopScores value, $Res Function(LoadTopScores) _then) = _$LoadTopScoresCopyWithImpl;
@useResult
$Res call({
 String mode, String? classicSize
});




}
/// @nodoc
class _$LoadTopScoresCopyWithImpl<$Res>
    implements $LoadTopScoresCopyWith<$Res> {
  _$LoadTopScoresCopyWithImpl(this._self, this._then);

  final LoadTopScores _self;
  final $Res Function(LoadTopScores) _then;

/// Create a copy of LeaderboardEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? classicSize = freezed,}) {
  return _then(LoadTopScores(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,classicSize: freezed == classicSize ? _self.classicSize : classicSize // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class LoadUserScores implements LeaderboardEvent {
  const LoadUserScores({required this.uid});
  

 final  String uid;

/// Create a copy of LeaderboardEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadUserScoresCopyWith<LoadUserScores> get copyWith => _$LoadUserScoresCopyWithImpl<LoadUserScores>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadUserScores&&(identical(other.uid, uid) || other.uid == uid));
}


@override
int get hashCode => Object.hash(runtimeType,uid);

@override
String toString() {
  return 'LeaderboardEvent.loadUserScores(uid: $uid)';
}


}

/// @nodoc
abstract mixin class $LoadUserScoresCopyWith<$Res> implements $LeaderboardEventCopyWith<$Res> {
  factory $LoadUserScoresCopyWith(LoadUserScores value, $Res Function(LoadUserScores) _then) = _$LoadUserScoresCopyWithImpl;
@useResult
$Res call({
 String uid
});




}
/// @nodoc
class _$LoadUserScoresCopyWithImpl<$Res>
    implements $LoadUserScoresCopyWith<$Res> {
  _$LoadUserScoresCopyWithImpl(this._self, this._then);

  final LoadUserScores _self;
  final $Res Function(LoadUserScores) _then;

/// Create a copy of LeaderboardEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uid = null,}) {
  return _then(LoadUserScores(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
