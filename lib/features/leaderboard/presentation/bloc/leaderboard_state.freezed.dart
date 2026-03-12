// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LeaderboardState {

 LeaderboardStatus get status; List<LeaderboardEntry> get topScores; List<LeaderboardEntry> get userScores; String get selectedMode; String? get selectedClassicSize; String? get errorMessage;
/// Create a copy of LeaderboardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardStateCopyWith<LeaderboardState> get copyWith => _$LeaderboardStateCopyWithImpl<LeaderboardState>(this as LeaderboardState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.topScores, topScores)&&const DeepCollectionEquality().equals(other.userScores, userScores)&&(identical(other.selectedMode, selectedMode) || other.selectedMode == selectedMode)&&(identical(other.selectedClassicSize, selectedClassicSize) || other.selectedClassicSize == selectedClassicSize)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(topScores),const DeepCollectionEquality().hash(userScores),selectedMode,selectedClassicSize,errorMessage);

@override
String toString() {
  return 'LeaderboardState(status: $status, topScores: $topScores, userScores: $userScores, selectedMode: $selectedMode, selectedClassicSize: $selectedClassicSize, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $LeaderboardStateCopyWith<$Res>  {
  factory $LeaderboardStateCopyWith(LeaderboardState value, $Res Function(LeaderboardState) _then) = _$LeaderboardStateCopyWithImpl;
@useResult
$Res call({
 LeaderboardStatus status, List<LeaderboardEntry> topScores, List<LeaderboardEntry> userScores, String selectedMode, String? selectedClassicSize, String? errorMessage
});




}
/// @nodoc
class _$LeaderboardStateCopyWithImpl<$Res>
    implements $LeaderboardStateCopyWith<$Res> {
  _$LeaderboardStateCopyWithImpl(this._self, this._then);

  final LeaderboardState _self;
  final $Res Function(LeaderboardState) _then;

/// Create a copy of LeaderboardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? topScores = null,Object? userScores = null,Object? selectedMode = null,Object? selectedClassicSize = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeaderboardStatus,topScores: null == topScores ? _self.topScores : topScores // ignore: cast_nullable_to_non_nullable
as List<LeaderboardEntry>,userScores: null == userScores ? _self.userScores : userScores // ignore: cast_nullable_to_non_nullable
as List<LeaderboardEntry>,selectedMode: null == selectedMode ? _self.selectedMode : selectedMode // ignore: cast_nullable_to_non_nullable
as String,selectedClassicSize: freezed == selectedClassicSize ? _self.selectedClassicSize : selectedClassicSize // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LeaderboardState].
extension LeaderboardStatePatterns on LeaderboardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardState value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardState value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LeaderboardStatus status,  List<LeaderboardEntry> topScores,  List<LeaderboardEntry> userScores,  String selectedMode,  String? selectedClassicSize,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardState() when $default != null:
return $default(_that.status,_that.topScores,_that.userScores,_that.selectedMode,_that.selectedClassicSize,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LeaderboardStatus status,  List<LeaderboardEntry> topScores,  List<LeaderboardEntry> userScores,  String selectedMode,  String? selectedClassicSize,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardState():
return $default(_that.status,_that.topScores,_that.userScores,_that.selectedMode,_that.selectedClassicSize,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LeaderboardStatus status,  List<LeaderboardEntry> topScores,  List<LeaderboardEntry> userScores,  String selectedMode,  String? selectedClassicSize,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardState() when $default != null:
return $default(_that.status,_that.topScores,_that.userScores,_that.selectedMode,_that.selectedClassicSize,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _LeaderboardState implements LeaderboardState {
  const _LeaderboardState({this.status = LeaderboardStatus.initial, final  List<LeaderboardEntry> topScores = const [], final  List<LeaderboardEntry> userScores = const [], this.selectedMode = 'endless', this.selectedClassicSize, this.errorMessage}): _topScores = topScores,_userScores = userScores;
  

@override@JsonKey() final  LeaderboardStatus status;
 final  List<LeaderboardEntry> _topScores;
@override@JsonKey() List<LeaderboardEntry> get topScores {
  if (_topScores is EqualUnmodifiableListView) return _topScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topScores);
}

 final  List<LeaderboardEntry> _userScores;
@override@JsonKey() List<LeaderboardEntry> get userScores {
  if (_userScores is EqualUnmodifiableListView) return _userScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_userScores);
}

@override@JsonKey() final  String selectedMode;
@override final  String? selectedClassicSize;
@override final  String? errorMessage;

/// Create a copy of LeaderboardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardStateCopyWith<_LeaderboardState> get copyWith => __$LeaderboardStateCopyWithImpl<_LeaderboardState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._topScores, _topScores)&&const DeepCollectionEquality().equals(other._userScores, _userScores)&&(identical(other.selectedMode, selectedMode) || other.selectedMode == selectedMode)&&(identical(other.selectedClassicSize, selectedClassicSize) || other.selectedClassicSize == selectedClassicSize)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_topScores),const DeepCollectionEquality().hash(_userScores),selectedMode,selectedClassicSize,errorMessage);

@override
String toString() {
  return 'LeaderboardState(status: $status, topScores: $topScores, userScores: $userScores, selectedMode: $selectedMode, selectedClassicSize: $selectedClassicSize, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardStateCopyWith<$Res> implements $LeaderboardStateCopyWith<$Res> {
  factory _$LeaderboardStateCopyWith(_LeaderboardState value, $Res Function(_LeaderboardState) _then) = __$LeaderboardStateCopyWithImpl;
@override @useResult
$Res call({
 LeaderboardStatus status, List<LeaderboardEntry> topScores, List<LeaderboardEntry> userScores, String selectedMode, String? selectedClassicSize, String? errorMessage
});




}
/// @nodoc
class __$LeaderboardStateCopyWithImpl<$Res>
    implements _$LeaderboardStateCopyWith<$Res> {
  __$LeaderboardStateCopyWithImpl(this._self, this._then);

  final _LeaderboardState _self;
  final $Res Function(_LeaderboardState) _then;

/// Create a copy of LeaderboardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? topScores = null,Object? userScores = null,Object? selectedMode = null,Object? selectedClassicSize = freezed,Object? errorMessage = freezed,}) {
  return _then(_LeaderboardState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LeaderboardStatus,topScores: null == topScores ? _self._topScores : topScores // ignore: cast_nullable_to_non_nullable
as List<LeaderboardEntry>,userScores: null == userScores ? _self._userScores : userScores // ignore: cast_nullable_to_non_nullable
as List<LeaderboardEntry>,selectedMode: null == selectedMode ? _self.selectedMode : selectedMode // ignore: cast_nullable_to_non_nullable
as String,selectedClassicSize: freezed == selectedClassicSize ? _self.selectedClassicSize : selectedClassicSize // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
