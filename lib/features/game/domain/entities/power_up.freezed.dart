// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'power_up.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PowerUp {

 PowerUpType get type; int get uses; bool get isActive;
/// Create a copy of PowerUp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PowerUpCopyWith<PowerUp> get copyWith => _$PowerUpCopyWithImpl<PowerUp>(this as PowerUp, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PowerUp&&(identical(other.type, type) || other.type == type)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode => Object.hash(runtimeType,type,uses,isActive);

@override
String toString() {
  return 'PowerUp(type: $type, uses: $uses, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $PowerUpCopyWith<$Res>  {
  factory $PowerUpCopyWith(PowerUp value, $Res Function(PowerUp) _then) = _$PowerUpCopyWithImpl;
@useResult
$Res call({
 PowerUpType type, int uses, bool isActive
});




}
/// @nodoc
class _$PowerUpCopyWithImpl<$Res>
    implements $PowerUpCopyWith<$Res> {
  _$PowerUpCopyWithImpl(this._self, this._then);

  final PowerUp _self;
  final $Res Function(PowerUp) _then;

/// Create a copy of PowerUp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? uses = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PowerUpType,uses: null == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PowerUp].
extension PowerUpPatterns on PowerUp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PowerUp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PowerUp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PowerUp value)  $default,){
final _that = this;
switch (_that) {
case _PowerUp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PowerUp value)?  $default,){
final _that = this;
switch (_that) {
case _PowerUp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PowerUpType type,  int uses,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PowerUp() when $default != null:
return $default(_that.type,_that.uses,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PowerUpType type,  int uses,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _PowerUp():
return $default(_that.type,_that.uses,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PowerUpType type,  int uses,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _PowerUp() when $default != null:
return $default(_that.type,_that.uses,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _PowerUp implements PowerUp {
  const _PowerUp({required this.type, this.uses = 1, this.isActive = false});
  

@override final  PowerUpType type;
@override@JsonKey() final  int uses;
@override@JsonKey() final  bool isActive;

/// Create a copy of PowerUp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PowerUpCopyWith<_PowerUp> get copyWith => __$PowerUpCopyWithImpl<_PowerUp>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PowerUp&&(identical(other.type, type) || other.type == type)&&(identical(other.uses, uses) || other.uses == uses)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode => Object.hash(runtimeType,type,uses,isActive);

@override
String toString() {
  return 'PowerUp(type: $type, uses: $uses, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$PowerUpCopyWith<$Res> implements $PowerUpCopyWith<$Res> {
  factory _$PowerUpCopyWith(_PowerUp value, $Res Function(_PowerUp) _then) = __$PowerUpCopyWithImpl;
@override @useResult
$Res call({
 PowerUpType type, int uses, bool isActive
});




}
/// @nodoc
class __$PowerUpCopyWithImpl<$Res>
    implements _$PowerUpCopyWith<$Res> {
  __$PowerUpCopyWithImpl(this._self, this._then);

  final _PowerUp _self;
  final $Res Function(_PowerUp) _then;

/// Create a copy of PowerUp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? uses = null,Object? isActive = null,}) {
  return _then(_PowerUp(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PowerUpType,uses: null == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
