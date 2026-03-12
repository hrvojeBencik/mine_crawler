// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chunk.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Chunk {

 int get chunkX; int get chunkY; List<List<Cell>> get cells; int get biomeZone; bool get isGenerated;
/// Create a copy of Chunk
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChunkCopyWith<Chunk> get copyWith => _$ChunkCopyWithImpl<Chunk>(this as Chunk, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Chunk&&(identical(other.chunkX, chunkX) || other.chunkX == chunkX)&&(identical(other.chunkY, chunkY) || other.chunkY == chunkY)&&const DeepCollectionEquality().equals(other.cells, cells)&&(identical(other.biomeZone, biomeZone) || other.biomeZone == biomeZone)&&(identical(other.isGenerated, isGenerated) || other.isGenerated == isGenerated));
}


@override
int get hashCode => Object.hash(runtimeType,chunkX,chunkY,const DeepCollectionEquality().hash(cells),biomeZone,isGenerated);

@override
String toString() {
  return 'Chunk(chunkX: $chunkX, chunkY: $chunkY, cells: $cells, biomeZone: $biomeZone, isGenerated: $isGenerated)';
}


}

/// @nodoc
abstract mixin class $ChunkCopyWith<$Res>  {
  factory $ChunkCopyWith(Chunk value, $Res Function(Chunk) _then) = _$ChunkCopyWithImpl;
@useResult
$Res call({
 int chunkX, int chunkY, List<List<Cell>> cells, int biomeZone, bool isGenerated
});




}
/// @nodoc
class _$ChunkCopyWithImpl<$Res>
    implements $ChunkCopyWith<$Res> {
  _$ChunkCopyWithImpl(this._self, this._then);

  final Chunk _self;
  final $Res Function(Chunk) _then;

/// Create a copy of Chunk
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chunkX = null,Object? chunkY = null,Object? cells = null,Object? biomeZone = null,Object? isGenerated = null,}) {
  return _then(_self.copyWith(
chunkX: null == chunkX ? _self.chunkX : chunkX // ignore: cast_nullable_to_non_nullable
as int,chunkY: null == chunkY ? _self.chunkY : chunkY // ignore: cast_nullable_to_non_nullable
as int,cells: null == cells ? _self.cells : cells // ignore: cast_nullable_to_non_nullable
as List<List<Cell>>,biomeZone: null == biomeZone ? _self.biomeZone : biomeZone // ignore: cast_nullable_to_non_nullable
as int,isGenerated: null == isGenerated ? _self.isGenerated : isGenerated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Chunk].
extension ChunkPatterns on Chunk {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Chunk value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Chunk() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Chunk value)  $default,){
final _that = this;
switch (_that) {
case _Chunk():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Chunk value)?  $default,){
final _that = this;
switch (_that) {
case _Chunk() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int chunkX,  int chunkY,  List<List<Cell>> cells,  int biomeZone,  bool isGenerated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Chunk() when $default != null:
return $default(_that.chunkX,_that.chunkY,_that.cells,_that.biomeZone,_that.isGenerated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int chunkX,  int chunkY,  List<List<Cell>> cells,  int biomeZone,  bool isGenerated)  $default,) {final _that = this;
switch (_that) {
case _Chunk():
return $default(_that.chunkX,_that.chunkY,_that.cells,_that.biomeZone,_that.isGenerated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int chunkX,  int chunkY,  List<List<Cell>> cells,  int biomeZone,  bool isGenerated)?  $default,) {final _that = this;
switch (_that) {
case _Chunk() when $default != null:
return $default(_that.chunkX,_that.chunkY,_that.cells,_that.biomeZone,_that.isGenerated);case _:
  return null;

}
}

}

/// @nodoc


class _Chunk implements Chunk {
  const _Chunk({required this.chunkX, required this.chunkY, required final  List<List<Cell>> cells, required this.biomeZone, this.isGenerated = true}): _cells = cells;
  

@override final  int chunkX;
@override final  int chunkY;
 final  List<List<Cell>> _cells;
@override List<List<Cell>> get cells {
  if (_cells is EqualUnmodifiableListView) return _cells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cells);
}

@override final  int biomeZone;
@override@JsonKey() final  bool isGenerated;

/// Create a copy of Chunk
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChunkCopyWith<_Chunk> get copyWith => __$ChunkCopyWithImpl<_Chunk>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Chunk&&(identical(other.chunkX, chunkX) || other.chunkX == chunkX)&&(identical(other.chunkY, chunkY) || other.chunkY == chunkY)&&const DeepCollectionEquality().equals(other._cells, _cells)&&(identical(other.biomeZone, biomeZone) || other.biomeZone == biomeZone)&&(identical(other.isGenerated, isGenerated) || other.isGenerated == isGenerated));
}


@override
int get hashCode => Object.hash(runtimeType,chunkX,chunkY,const DeepCollectionEquality().hash(_cells),biomeZone,isGenerated);

@override
String toString() {
  return 'Chunk(chunkX: $chunkX, chunkY: $chunkY, cells: $cells, biomeZone: $biomeZone, isGenerated: $isGenerated)';
}


}

/// @nodoc
abstract mixin class _$ChunkCopyWith<$Res> implements $ChunkCopyWith<$Res> {
  factory _$ChunkCopyWith(_Chunk value, $Res Function(_Chunk) _then) = __$ChunkCopyWithImpl;
@override @useResult
$Res call({
 int chunkX, int chunkY, List<List<Cell>> cells, int biomeZone, bool isGenerated
});




}
/// @nodoc
class __$ChunkCopyWithImpl<$Res>
    implements _$ChunkCopyWith<$Res> {
  __$ChunkCopyWithImpl(this._self, this._then);

  final _Chunk _self;
  final $Res Function(_Chunk) _then;

/// Create a copy of Chunk
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chunkX = null,Object? chunkY = null,Object? cells = null,Object? biomeZone = null,Object? isGenerated = null,}) {
  return _then(_Chunk(
chunkX: null == chunkX ? _self.chunkX : chunkX // ignore: cast_nullable_to_non_nullable
as int,chunkY: null == chunkY ? _self.chunkY : chunkY // ignore: cast_nullable_to_non_nullable
as int,cells: null == cells ? _self._cells : cells // ignore: cast_nullable_to_non_nullable
as List<List<Cell>>,biomeZone: null == biomeZone ? _self.biomeZone : biomeZone // ignore: cast_nullable_to_non_nullable
as int,isGenerated: null == isGenerated ? _self.isGenerated : isGenerated // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
