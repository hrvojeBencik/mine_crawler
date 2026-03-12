// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SubscriptionEvent()';
}


}

/// @nodoc
class $SubscriptionEventCopyWith<$Res>  {
$SubscriptionEventCopyWith(SubscriptionEvent _, $Res Function(SubscriptionEvent) __);
}


/// Adds pattern-matching-related methods to [SubscriptionEvent].
extension SubscriptionEventPatterns on SubscriptionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadSubscription value)?  load,TResult Function( PurchaseSubscription value)?  purchase,TResult Function( RestorePurchases value)?  restore,TResult Function( DevOverrideSubscription value)?  devOverride,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadSubscription() when load != null:
return load(_that);case PurchaseSubscription() when purchase != null:
return purchase(_that);case RestorePurchases() when restore != null:
return restore(_that);case DevOverrideSubscription() when devOverride != null:
return devOverride(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadSubscription value)  load,required TResult Function( PurchaseSubscription value)  purchase,required TResult Function( RestorePurchases value)  restore,required TResult Function( DevOverrideSubscription value)  devOverride,}){
final _that = this;
switch (_that) {
case LoadSubscription():
return load(_that);case PurchaseSubscription():
return purchase(_that);case RestorePurchases():
return restore(_that);case DevOverrideSubscription():
return devOverride(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadSubscription value)?  load,TResult? Function( PurchaseSubscription value)?  purchase,TResult? Function( RestorePurchases value)?  restore,TResult? Function( DevOverrideSubscription value)?  devOverride,}){
final _that = this;
switch (_that) {
case LoadSubscription() when load != null:
return load(_that);case PurchaseSubscription() when purchase != null:
return purchase(_that);case RestorePurchases() when restore != null:
return restore(_that);case DevOverrideSubscription() when devOverride != null:
return devOverride(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( String offeringId)?  purchase,TResult Function()?  restore,TResult Function( bool isPremium)?  devOverride,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadSubscription() when load != null:
return load();case PurchaseSubscription() when purchase != null:
return purchase(_that.offeringId);case RestorePurchases() when restore != null:
return restore();case DevOverrideSubscription() when devOverride != null:
return devOverride(_that.isPremium);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( String offeringId)  purchase,required TResult Function()  restore,required TResult Function( bool isPremium)  devOverride,}) {final _that = this;
switch (_that) {
case LoadSubscription():
return load();case PurchaseSubscription():
return purchase(_that.offeringId);case RestorePurchases():
return restore();case DevOverrideSubscription():
return devOverride(_that.isPremium);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( String offeringId)?  purchase,TResult? Function()?  restore,TResult? Function( bool isPremium)?  devOverride,}) {final _that = this;
switch (_that) {
case LoadSubscription() when load != null:
return load();case PurchaseSubscription() when purchase != null:
return purchase(_that.offeringId);case RestorePurchases() when restore != null:
return restore();case DevOverrideSubscription() when devOverride != null:
return devOverride(_that.isPremium);case _:
  return null;

}
}

}

/// @nodoc


class LoadSubscription implements SubscriptionEvent {
  const LoadSubscription();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadSubscription);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SubscriptionEvent.load()';
}


}




/// @nodoc


class PurchaseSubscription implements SubscriptionEvent {
  const PurchaseSubscription(this.offeringId);
  

 final  String offeringId;

/// Create a copy of SubscriptionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseSubscriptionCopyWith<PurchaseSubscription> get copyWith => _$PurchaseSubscriptionCopyWithImpl<PurchaseSubscription>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseSubscription&&(identical(other.offeringId, offeringId) || other.offeringId == offeringId));
}


@override
int get hashCode => Object.hash(runtimeType,offeringId);

@override
String toString() {
  return 'SubscriptionEvent.purchase(offeringId: $offeringId)';
}


}

/// @nodoc
abstract mixin class $PurchaseSubscriptionCopyWith<$Res> implements $SubscriptionEventCopyWith<$Res> {
  factory $PurchaseSubscriptionCopyWith(PurchaseSubscription value, $Res Function(PurchaseSubscription) _then) = _$PurchaseSubscriptionCopyWithImpl;
@useResult
$Res call({
 String offeringId
});




}
/// @nodoc
class _$PurchaseSubscriptionCopyWithImpl<$Res>
    implements $PurchaseSubscriptionCopyWith<$Res> {
  _$PurchaseSubscriptionCopyWithImpl(this._self, this._then);

  final PurchaseSubscription _self;
  final $Res Function(PurchaseSubscription) _then;

/// Create a copy of SubscriptionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? offeringId = null,}) {
  return _then(PurchaseSubscription(
null == offeringId ? _self.offeringId : offeringId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RestorePurchases implements SubscriptionEvent {
  const RestorePurchases();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestorePurchases);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SubscriptionEvent.restore()';
}


}




/// @nodoc


class DevOverrideSubscription implements SubscriptionEvent {
  const DevOverrideSubscription(this.isPremium);
  

 final  bool isPremium;

/// Create a copy of SubscriptionEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevOverrideSubscriptionCopyWith<DevOverrideSubscription> get copyWith => _$DevOverrideSubscriptionCopyWithImpl<DevOverrideSubscription>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevOverrideSubscription&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium));
}


@override
int get hashCode => Object.hash(runtimeType,isPremium);

@override
String toString() {
  return 'SubscriptionEvent.devOverride(isPremium: $isPremium)';
}


}

/// @nodoc
abstract mixin class $DevOverrideSubscriptionCopyWith<$Res> implements $SubscriptionEventCopyWith<$Res> {
  factory $DevOverrideSubscriptionCopyWith(DevOverrideSubscription value, $Res Function(DevOverrideSubscription) _then) = _$DevOverrideSubscriptionCopyWithImpl;
@useResult
$Res call({
 bool isPremium
});




}
/// @nodoc
class _$DevOverrideSubscriptionCopyWithImpl<$Res>
    implements $DevOverrideSubscriptionCopyWith<$Res> {
  _$DevOverrideSubscriptionCopyWithImpl(this._self, this._then);

  final DevOverrideSubscription _self;
  final $Res Function(DevOverrideSubscription) _then;

/// Create a copy of SubscriptionEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isPremium = null,}) {
  return _then(DevOverrideSubscription(
null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
