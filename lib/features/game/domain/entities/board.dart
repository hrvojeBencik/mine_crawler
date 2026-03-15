import 'package:freezed_annotation/freezed_annotation.dart';
import 'chunk.dart';

part 'board.freezed.dart';

@freezed
abstract class Board with _$Board {
  const factory Board({
    required Map<String, Chunk> chunks,
    @Default(0.0) double viewportX,
    @Default(0.0) double viewportY,
    @Default(1.0) double zoomLevel,
    @Default(0) int spawnRow,
    @Default(0) int spawnCol,
    @Default(0.0) double screenWidth,
    @Default(0.0) double screenHeight,
    // For finite classic boards: 0 means infinite
    @Default(0) int boardRows,
    @Default(0) int boardCols,
    // Mines removed by first-click safety (adjusts win condition)
    @Default(0) int minesRemoved,
  }) = _Board;
}
