// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cell.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Cell {

 int get row; int get col; CellState get state; bool get hasMine; int get adjacentMines; LootType? get loot; bool get hasShimmer; bool get isDimmed; bool get isHot; int get hotTimer; bool get isShadowMine; int get biomeZone;
/// Create a copy of Cell
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CellCopyWith<Cell> get copyWith => _$CellCopyWithImpl<Cell>(this as Cell, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Cell&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col)&&(identical(other.state, state) || other.state == state)&&(identical(other.hasMine, hasMine) || other.hasMine == hasMine)&&(identical(other.adjacentMines, adjacentMines) || other.adjacentMines == adjacentMines)&&(identical(other.loot, loot) || other.loot == loot)&&(identical(other.hasShimmer, hasShimmer) || other.hasShimmer == hasShimmer)&&(identical(other.isDimmed, isDimmed) || other.isDimmed == isDimmed)&&(identical(other.isHot, isHot) || other.isHot == isHot)&&(identical(other.hotTimer, hotTimer) || other.hotTimer == hotTimer)&&(identical(other.isShadowMine, isShadowMine) || other.isShadowMine == isShadowMine)&&(identical(other.biomeZone, biomeZone) || other.biomeZone == biomeZone));
}


@override
int get hashCode => Object.hash(runtimeType,row,col,state,hasMine,adjacentMines,loot,hasShimmer,isDimmed,isHot,hotTimer,isShadowMine,biomeZone);

@override
String toString() {
  return 'Cell(row: $row, col: $col, state: $state, hasMine: $hasMine, adjacentMines: $adjacentMines, loot: $loot, hasShimmer: $hasShimmer, isDimmed: $isDimmed, isHot: $isHot, hotTimer: $hotTimer, isShadowMine: $isShadowMine, biomeZone: $biomeZone)';
}


}

/// @nodoc
abstract mixin class $CellCopyWith<$Res>  {
  factory $CellCopyWith(Cell value, $Res Function(Cell) _then) = _$CellCopyWithImpl;
@useResult
$Res call({
 int row, int col, CellState state, bool hasMine, int adjacentMines, LootType? loot, bool hasShimmer, bool isDimmed, bool isHot, int hotTimer, bool isShadowMine, int biomeZone
});




}
/// @nodoc
class _$CellCopyWithImpl<$Res>
    implements $CellCopyWith<$Res> {
  _$CellCopyWithImpl(this._self, this._then);

  final Cell _self;
  final $Res Function(Cell) _then;

/// Create a copy of Cell
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? row = null,Object? col = null,Object? state = null,Object? hasMine = null,Object? adjacentMines = null,Object? loot = freezed,Object? hasShimmer = null,Object? isDimmed = null,Object? isHot = null,Object? hotTimer = null,Object? isShadowMine = null,Object? biomeZone = null,}) {
  return _then(_self.copyWith(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as CellState,hasMine: null == hasMine ? _self.hasMine : hasMine // ignore: cast_nullable_to_non_nullable
as bool,adjacentMines: null == adjacentMines ? _self.adjacentMines : adjacentMines // ignore: cast_nullable_to_non_nullable
as int,loot: freezed == loot ? _self.loot : loot // ignore: cast_nullable_to_non_nullable
as LootType?,hasShimmer: null == hasShimmer ? _self.hasShimmer : hasShimmer // ignore: cast_nullable_to_non_nullable
as bool,isDimmed: null == isDimmed ? _self.isDimmed : isDimmed // ignore: cast_nullable_to_non_nullable
as bool,isHot: null == isHot ? _self.isHot : isHot // ignore: cast_nullable_to_non_nullable
as bool,hotTimer: null == hotTimer ? _self.hotTimer : hotTimer // ignore: cast_nullable_to_non_nullable
as int,isShadowMine: null == isShadowMine ? _self.isShadowMine : isShadowMine // ignore: cast_nullable_to_non_nullable
as bool,biomeZone: null == biomeZone ? _self.biomeZone : biomeZone // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Cell].
extension CellPatterns on Cell {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Cell value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Cell() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Cell value)  $default,){
final _that = this;
switch (_that) {
case _Cell():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Cell value)?  $default,){
final _that = this;
switch (_that) {
case _Cell() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int row,  int col,  CellState state,  bool hasMine,  int adjacentMines,  LootType? loot,  bool hasShimmer,  bool isDimmed,  bool isHot,  int hotTimer,  bool isShadowMine,  int biomeZone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Cell() when $default != null:
return $default(_that.row,_that.col,_that.state,_that.hasMine,_that.adjacentMines,_that.loot,_that.hasShimmer,_that.isDimmed,_that.isHot,_that.hotTimer,_that.isShadowMine,_that.biomeZone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int row,  int col,  CellState state,  bool hasMine,  int adjacentMines,  LootType? loot,  bool hasShimmer,  bool isDimmed,  bool isHot,  int hotTimer,  bool isShadowMine,  int biomeZone)  $default,) {final _that = this;
switch (_that) {
case _Cell():
return $default(_that.row,_that.col,_that.state,_that.hasMine,_that.adjacentMines,_that.loot,_that.hasShimmer,_that.isDimmed,_that.isHot,_that.hotTimer,_that.isShadowMine,_that.biomeZone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int row,  int col,  CellState state,  bool hasMine,  int adjacentMines,  LootType? loot,  bool hasShimmer,  bool isDimmed,  bool isHot,  int hotTimer,  bool isShadowMine,  int biomeZone)?  $default,) {final _that = this;
switch (_that) {
case _Cell() when $default != null:
return $default(_that.row,_that.col,_that.state,_that.hasMine,_that.adjacentMines,_that.loot,_that.hasShimmer,_that.isDimmed,_that.isHot,_that.hotTimer,_that.isShadowMine,_that.biomeZone);case _:
  return null;

}
}

}

/// @nodoc


class _Cell implements Cell {
  const _Cell({required this.row, required this.col, this.state = CellState.unrevealed, this.hasMine = false, this.adjacentMines = 0, this.loot, this.hasShimmer = false, this.isDimmed = false, this.isHot = false, this.hotTimer = 0, this.isShadowMine = false, this.biomeZone = 0});
  

@override final  int row;
@override final  int col;
@override@JsonKey() final  CellState state;
@override@JsonKey() final  bool hasMine;
@override@JsonKey() final  int adjacentMines;
@override final  LootType? loot;
@override@JsonKey() final  bool hasShimmer;
@override@JsonKey() final  bool isDimmed;
@override@JsonKey() final  bool isHot;
@override@JsonKey() final  int hotTimer;
@override@JsonKey() final  bool isShadowMine;
@override@JsonKey() final  int biomeZone;

/// Create a copy of Cell
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CellCopyWith<_Cell> get copyWith => __$CellCopyWithImpl<_Cell>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Cell&&(identical(other.row, row) || other.row == row)&&(identical(other.col, col) || other.col == col)&&(identical(other.state, state) || other.state == state)&&(identical(other.hasMine, hasMine) || other.hasMine == hasMine)&&(identical(other.adjacentMines, adjacentMines) || other.adjacentMines == adjacentMines)&&(identical(other.loot, loot) || other.loot == loot)&&(identical(other.hasShimmer, hasShimmer) || other.hasShimmer == hasShimmer)&&(identical(other.isDimmed, isDimmed) || other.isDimmed == isDimmed)&&(identical(other.isHot, isHot) || other.isHot == isHot)&&(identical(other.hotTimer, hotTimer) || other.hotTimer == hotTimer)&&(identical(other.isShadowMine, isShadowMine) || other.isShadowMine == isShadowMine)&&(identical(other.biomeZone, biomeZone) || other.biomeZone == biomeZone));
}


@override
int get hashCode => Object.hash(runtimeType,row,col,state,hasMine,adjacentMines,loot,hasShimmer,isDimmed,isHot,hotTimer,isShadowMine,biomeZone);

@override
String toString() {
  return 'Cell(row: $row, col: $col, state: $state, hasMine: $hasMine, adjacentMines: $adjacentMines, loot: $loot, hasShimmer: $hasShimmer, isDimmed: $isDimmed, isHot: $isHot, hotTimer: $hotTimer, isShadowMine: $isShadowMine, biomeZone: $biomeZone)';
}


}

/// @nodoc
abstract mixin class _$CellCopyWith<$Res> implements $CellCopyWith<$Res> {
  factory _$CellCopyWith(_Cell value, $Res Function(_Cell) _then) = __$CellCopyWithImpl;
@override @useResult
$Res call({
 int row, int col, CellState state, bool hasMine, int adjacentMines, LootType? loot, bool hasShimmer, bool isDimmed, bool isHot, int hotTimer, bool isShadowMine, int biomeZone
});




}
/// @nodoc
class __$CellCopyWithImpl<$Res>
    implements _$CellCopyWith<$Res> {
  __$CellCopyWithImpl(this._self, this._then);

  final _Cell _self;
  final $Res Function(_Cell) _then;

/// Create a copy of Cell
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? row = null,Object? col = null,Object? state = null,Object? hasMine = null,Object? adjacentMines = null,Object? loot = freezed,Object? hasShimmer = null,Object? isDimmed = null,Object? isHot = null,Object? hotTimer = null,Object? isShadowMine = null,Object? biomeZone = null,}) {
  return _then(_Cell(
row: null == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as int,col: null == col ? _self.col : col // ignore: cast_nullable_to_non_nullable
as int,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as CellState,hasMine: null == hasMine ? _self.hasMine : hasMine // ignore: cast_nullable_to_non_nullable
as bool,adjacentMines: null == adjacentMines ? _self.adjacentMines : adjacentMines // ignore: cast_nullable_to_non_nullable
as int,loot: freezed == loot ? _self.loot : loot // ignore: cast_nullable_to_non_nullable
as LootType?,hasShimmer: null == hasShimmer ? _self.hasShimmer : hasShimmer // ignore: cast_nullable_to_non_nullable
as bool,isDimmed: null == isDimmed ? _self.isDimmed : isDimmed // ignore: cast_nullable_to_non_nullable
as bool,isHot: null == isHot ? _self.isHot : isHot // ignore: cast_nullable_to_non_nullable
as bool,hotTimer: null == hotTimer ? _self.hotTimer : hotTimer // ignore: cast_nullable_to_non_nullable
as int,isShadowMine: null == isShadowMine ? _self.isShadowMine : isShadowMine // ignore: cast_nullable_to_non_nullable
as bool,biomeZone: null == biomeZone ? _self.biomeZone : biomeZone // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
