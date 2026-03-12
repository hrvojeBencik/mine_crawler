// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent()';
}


}

/// @nodoc
class $AuthEventCopyWith<$Res>  {
$AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}


/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SignIn value)?  signIn,TResult Function( UpdateUsername value)?  updateUsername,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SignIn() when signIn != null:
return signIn(_that);case UpdateUsername() when updateUsername != null:
return updateUsername(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SignIn value)  signIn,required TResult Function( UpdateUsername value)  updateUsername,}){
final _that = this;
switch (_that) {
case SignIn():
return signIn(_that);case UpdateUsername():
return updateUsername(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SignIn value)?  signIn,TResult? Function( UpdateUsername value)?  updateUsername,}){
final _that = this;
switch (_that) {
case SignIn() when signIn != null:
return signIn(_that);case UpdateUsername() when updateUsername != null:
return updateUsername(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  signIn,TResult Function( String username)?  updateUsername,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SignIn() when signIn != null:
return signIn();case UpdateUsername() when updateUsername != null:
return updateUsername(_that.username);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  signIn,required TResult Function( String username)  updateUsername,}) {final _that = this;
switch (_that) {
case SignIn():
return signIn();case UpdateUsername():
return updateUsername(_that.username);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  signIn,TResult? Function( String username)?  updateUsername,}) {final _that = this;
switch (_that) {
case SignIn() when signIn != null:
return signIn();case UpdateUsername() when updateUsername != null:
return updateUsername(_that.username);case _:
  return null;

}
}

}

/// @nodoc


class SignIn implements AuthEvent {
  const SignIn();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignIn);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.signIn()';
}


}




/// @nodoc


class UpdateUsername implements AuthEvent {
  const UpdateUsername({required this.username});
  

 final  String username;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateUsernameCopyWith<UpdateUsername> get copyWith => _$UpdateUsernameCopyWithImpl<UpdateUsername>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateUsername&&(identical(other.username, username) || other.username == username));
}


@override
int get hashCode => Object.hash(runtimeType,username);

@override
String toString() {
  return 'AuthEvent.updateUsername(username: $username)';
}


}

/// @nodoc
abstract mixin class $UpdateUsernameCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $UpdateUsernameCopyWith(UpdateUsername value, $Res Function(UpdateUsername) _then) = _$UpdateUsernameCopyWithImpl;
@useResult
$Res call({
 String username
});




}
/// @nodoc
class _$UpdateUsernameCopyWithImpl<$Res>
    implements $UpdateUsernameCopyWith<$Res> {
  _$UpdateUsernameCopyWithImpl(this._self, this._then);

  final UpdateUsername _self;
  final $Res Function(UpdateUsername) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? username = null,}) {
  return _then(UpdateUsername(
username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
