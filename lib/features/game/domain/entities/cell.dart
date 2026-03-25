import 'package:freezed_annotation/freezed_annotation.dart';

part 'cell.freezed.dart';

enum CellState { unrevealed, revealed, flagged, detonated }

enum LootType { scanner, shield, medkit, magnet, doubleScore, scoreGem, coins }

@freezed
abstract class Cell with _$Cell {
  const factory Cell({
    required int row,
    required int col,
    @Default(CellState.unrevealed) CellState state,
    @Default(false) bool hasMine,
    @Default(0) int adjacentMines,
    LootType? loot,
    @Default(false) bool hasShimmer,
    @Default(false) bool isDimmed,
    @Default(false) bool isHot,
    @Default(0) int hotTimer,
    @Default(false) bool isShadowMine,
    @Default(0) int biomeZone,
  }) = _Cell;
}
