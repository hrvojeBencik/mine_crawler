import 'package:freezed_annotation/freezed_annotation.dart';
import 'cell.dart';

part 'chunk.freezed.dart';

@freezed
abstract class Chunk with _$Chunk {
  const factory Chunk({
    required int chunkX,
    required int chunkY,
    required List<List<Cell>> cells,
    required int biomeZone,
    @Default(true) bool isGenerated,
  }) = _Chunk;
}
