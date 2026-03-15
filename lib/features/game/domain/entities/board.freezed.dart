// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'board.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Board {

 Map<String, Chunk> get chunks; double get viewportX; double get viewportY; double get zoomLevel; int get spawnRow; int get spawnCol; double get screenWidth; double get screenHeight;// For finite classic boards: 0 means infinite
 int get boardRows; int get boardCols;// Mines removed by first-click safety (adjusts win condition)
 int get minesRemoved;
/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoardCopyWith<Board> get copyWith => _$BoardCopyWithImpl<Board>(this as Board, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Board&&const DeepCollectionEquality().equals(other.chunks, chunks)&&(identical(other.viewportX, viewportX) || other.viewportX == viewportX)&&(identical(other.viewportY, viewportY) || other.viewportY == viewportY)&&(identical(other.zoomLevel, zoomLevel) || other.zoomLevel == zoomLevel)&&(identical(other.spawnRow, spawnRow) || other.spawnRow == spawnRow)&&(identical(other.spawnCol, spawnCol) || other.spawnCol == spawnCol)&&(identical(other.screenWidth, screenWidth) || other.screenWidth == screenWidth)&&(identical(other.screenHeight, screenHeight) || other.screenHeight == screenHeight)&&(identical(other.boardRows, boardRows) || other.boardRows == boardRows)&&(identical(other.boardCols, boardCols) || other.boardCols == boardCols)&&(identical(other.minesRemoved, minesRemoved) || other.minesRemoved == minesRemoved));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(chunks),viewportX,viewportY,zoomLevel,spawnRow,spawnCol,screenWidth,screenHeight,boardRows,boardCols,minesRemoved);

@override
String toString() {
  return 'Board(chunks: $chunks, viewportX: $viewportX, viewportY: $viewportY, zoomLevel: $zoomLevel, spawnRow: $spawnRow, spawnCol: $spawnCol, screenWidth: $screenWidth, screenHeight: $screenHeight, boardRows: $boardRows, boardCols: $boardCols, minesRemoved: $minesRemoved)';
}


}

/// @nodoc
abstract mixin class $BoardCopyWith<$Res>  {
  factory $BoardCopyWith(Board value, $Res Function(Board) _then) = _$BoardCopyWithImpl;
@useResult
$Res call({
 Map<String, Chunk> chunks, double viewportX, double viewportY, double zoomLevel, int spawnRow, int spawnCol, double screenWidth, double screenHeight, int boardRows, int boardCols, int minesRemoved
});




}
/// @nodoc
class _$BoardCopyWithImpl<$Res>
    implements $BoardCopyWith<$Res> {
  _$BoardCopyWithImpl(this._self, this._then);

  final Board _self;
  final $Res Function(Board) _then;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chunks = null,Object? viewportX = null,Object? viewportY = null,Object? zoomLevel = null,Object? spawnRow = null,Object? spawnCol = null,Object? screenWidth = null,Object? screenHeight = null,Object? boardRows = null,Object? boardCols = null,Object? minesRemoved = null,}) {
  return _then(_self.copyWith(
chunks: null == chunks ? _self.chunks : chunks // ignore: cast_nullable_to_non_nullable
as Map<String, Chunk>,viewportX: null == viewportX ? _self.viewportX : viewportX // ignore: cast_nullable_to_non_nullable
as double,viewportY: null == viewportY ? _self.viewportY : viewportY // ignore: cast_nullable_to_non_nullable
as double,zoomLevel: null == zoomLevel ? _self.zoomLevel : zoomLevel // ignore: cast_nullable_to_non_nullable
as double,spawnRow: null == spawnRow ? _self.spawnRow : spawnRow // ignore: cast_nullable_to_non_nullable
as int,spawnCol: null == spawnCol ? _self.spawnCol : spawnCol // ignore: cast_nullable_to_non_nullable
as int,screenWidth: null == screenWidth ? _self.screenWidth : screenWidth // ignore: cast_nullable_to_non_nullable
as double,screenHeight: null == screenHeight ? _self.screenHeight : screenHeight // ignore: cast_nullable_to_non_nullable
as double,boardRows: null == boardRows ? _self.boardRows : boardRows // ignore: cast_nullable_to_non_nullable
as int,boardCols: null == boardCols ? _self.boardCols : boardCols // ignore: cast_nullable_to_non_nullable
as int,minesRemoved: null == minesRemoved ? _self.minesRemoved : minesRemoved // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Board].
extension BoardPatterns on Board {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Board value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Board() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Board value)  $default,){
final _that = this;
switch (_that) {
case _Board():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Board value)?  $default,){
final _that = this;
switch (_that) {
case _Board() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, Chunk> chunks,  double viewportX,  double viewportY,  double zoomLevel,  int spawnRow,  int spawnCol,  double screenWidth,  double screenHeight,  int boardRows,  int boardCols,  int minesRemoved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that.chunks,_that.viewportX,_that.viewportY,_that.zoomLevel,_that.spawnRow,_that.spawnCol,_that.screenWidth,_that.screenHeight,_that.boardRows,_that.boardCols,_that.minesRemoved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, Chunk> chunks,  double viewportX,  double viewportY,  double zoomLevel,  int spawnRow,  int spawnCol,  double screenWidth,  double screenHeight,  int boardRows,  int boardCols,  int minesRemoved)  $default,) {final _that = this;
switch (_that) {
case _Board():
return $default(_that.chunks,_that.viewportX,_that.viewportY,_that.zoomLevel,_that.spawnRow,_that.spawnCol,_that.screenWidth,_that.screenHeight,_that.boardRows,_that.boardCols,_that.minesRemoved);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, Chunk> chunks,  double viewportX,  double viewportY,  double zoomLevel,  int spawnRow,  int spawnCol,  double screenWidth,  double screenHeight,  int boardRows,  int boardCols,  int minesRemoved)?  $default,) {final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that.chunks,_that.viewportX,_that.viewportY,_that.zoomLevel,_that.spawnRow,_that.spawnCol,_that.screenWidth,_that.screenHeight,_that.boardRows,_that.boardCols,_that.minesRemoved);case _:
  return null;

}
}

}

/// @nodoc


class _Board implements Board {
  const _Board({required final  Map<String, Chunk> chunks, this.viewportX = 0.0, this.viewportY = 0.0, this.zoomLevel = 1.0, this.spawnRow = 0, this.spawnCol = 0, this.screenWidth = 0.0, this.screenHeight = 0.0, this.boardRows = 0, this.boardCols = 0, this.minesRemoved = 0}): _chunks = chunks;
  

 final  Map<String, Chunk> _chunks;
@override Map<String, Chunk> get chunks {
  if (_chunks is EqualUnmodifiableMapView) return _chunks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_chunks);
}

@override@JsonKey() final  double viewportX;
@override@JsonKey() final  double viewportY;
@override@JsonKey() final  double zoomLevel;
@override@JsonKey() final  int spawnRow;
@override@JsonKey() final  int spawnCol;
@override@JsonKey() final  double screenWidth;
@override@JsonKey() final  double screenHeight;
// For finite classic boards: 0 means infinite
@override@JsonKey() final  int boardRows;
@override@JsonKey() final  int boardCols;
// Mines removed by first-click safety (adjusts win condition)
@override@JsonKey() final  int minesRemoved;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoardCopyWith<_Board> get copyWith => __$BoardCopyWithImpl<_Board>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Board&&const DeepCollectionEquality().equals(other._chunks, _chunks)&&(identical(other.viewportX, viewportX) || other.viewportX == viewportX)&&(identical(other.viewportY, viewportY) || other.viewportY == viewportY)&&(identical(other.zoomLevel, zoomLevel) || other.zoomLevel == zoomLevel)&&(identical(other.spawnRow, spawnRow) || other.spawnRow == spawnRow)&&(identical(other.spawnCol, spawnCol) || other.spawnCol == spawnCol)&&(identical(other.screenWidth, screenWidth) || other.screenWidth == screenWidth)&&(identical(other.screenHeight, screenHeight) || other.screenHeight == screenHeight)&&(identical(other.boardRows, boardRows) || other.boardRows == boardRows)&&(identical(other.boardCols, boardCols) || other.boardCols == boardCols)&&(identical(other.minesRemoved, minesRemoved) || other.minesRemoved == minesRemoved));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_chunks),viewportX,viewportY,zoomLevel,spawnRow,spawnCol,screenWidth,screenHeight,boardRows,boardCols,minesRemoved);

@override
String toString() {
  return 'Board(chunks: $chunks, viewportX: $viewportX, viewportY: $viewportY, zoomLevel: $zoomLevel, spawnRow: $spawnRow, spawnCol: $spawnCol, screenWidth: $screenWidth, screenHeight: $screenHeight, boardRows: $boardRows, boardCols: $boardCols, minesRemoved: $minesRemoved)';
}


}

/// @nodoc
abstract mixin class _$BoardCopyWith<$Res> implements $BoardCopyWith<$Res> {
  factory _$BoardCopyWith(_Board value, $Res Function(_Board) _then) = __$BoardCopyWithImpl;
@override @useResult
$Res call({
 Map<String, Chunk> chunks, double viewportX, double viewportY, double zoomLevel, int spawnRow, int spawnCol, double screenWidth, double screenHeight, int boardRows, int boardCols, int minesRemoved
});




}
/// @nodoc
class __$BoardCopyWithImpl<$Res>
    implements _$BoardCopyWith<$Res> {
  __$BoardCopyWithImpl(this._self, this._then);

  final _Board _self;
  final $Res Function(_Board) _then;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chunks = null,Object? viewportX = null,Object? viewportY = null,Object? zoomLevel = null,Object? spawnRow = null,Object? spawnCol = null,Object? screenWidth = null,Object? screenHeight = null,Object? boardRows = null,Object? boardCols = null,Object? minesRemoved = null,}) {
  return _then(_Board(
chunks: null == chunks ? _self._chunks : chunks // ignore: cast_nullable_to_non_nullable
as Map<String, Chunk>,viewportX: null == viewportX ? _self.viewportX : viewportX // ignore: cast_nullable_to_non_nullable
as double,viewportY: null == viewportY ? _self.viewportY : viewportY // ignore: cast_nullable_to_non_nullable
as double,zoomLevel: null == zoomLevel ? _self.zoomLevel : zoomLevel // ignore: cast_nullable_to_non_nullable
as double,spawnRow: null == spawnRow ? _self.spawnRow : spawnRow // ignore: cast_nullable_to_non_nullable
as int,spawnCol: null == spawnCol ? _self.spawnCol : spawnCol // ignore: cast_nullable_to_non_nullable
as int,screenWidth: null == screenWidth ? _self.screenWidth : screenWidth // ignore: cast_nullable_to_non_nullable
as double,screenHeight: null == screenHeight ? _self.screenHeight : screenHeight // ignore: cast_nullable_to_non_nullable
as double,boardRows: null == boardRows ? _self.boardRows : boardRows // ignore: cast_nullable_to_non_nullable
as int,boardCols: null == boardCols ? _self.boardCols : boardCols // ignore: cast_nullable_to_non_nullable
as int,minesRemoved: null == minesRemoved ? _self.minesRemoved : minesRemoved // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
