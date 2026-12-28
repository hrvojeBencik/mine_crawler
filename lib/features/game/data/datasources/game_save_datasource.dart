import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/hardcore_biome.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/power_up.dart';
import '../../domain/engine/game_engine.dart';

class SaveIncompatibleException implements Exception {
  final String message;
  const SaveIncompatibleException(this.message);
  @override
  String toString() => 'SaveIncompatibleException: $message';
}

@lazySingleton
class GameSaveDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const String _saveKey = 'saved_game';

  bool hasSavedGame() {
    return _box.containsKey(_saveKey);
  }

  bool isSavedGameHardcore() {
    final raw = _box.get(_saveKey);
    if (raw == null) return false;
    try {
      final data = jsonDecode(raw as String) as Map<String, dynamic>;
      return data['isHardcoreMode'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveGame({
    required int seed,
    required bool isDailyChallenge,
    required bool isHardcoreMode,
    bool isWeeklyChallenge = false,
    ClassicSize? classicSize,
    required DateTime runStartTime,
    required bool canContinue,
    required int continueCount,
    required PlayerState player,
    required Board board,
  }) async {
    // Collect changed cells (revealed, flagged, detonated)
    final changedCells = <Map<String, dynamic>>[];
    for (final chunk in board.chunks.values) {
      for (final row in chunk.cells) {
        for (final cell in row) {
          if (cell.state != CellState.unrevealed) {
            changedCells.add({
              'r': cell.row,
              'c': cell.col,
              's': cell.state.index,
            });
          }
        }
      }
    }

    final saveData = {
      'seed': seed,
      'generatorVersion': GameEngine.generatorVersion,
      'isDailyChallenge': isDailyChallenge,
      'isWeeklyChallenge': isWeeklyChallenge,
      'isHardcoreMode': isHardcoreMode,
      'classicSize': classicSize?.index,
      'minesRemoved': board.minesRemoved,
      'runStartTime': runStartTime.toIso8601String(),
      'canContinue': canContinue,
      'continueCount': continueCount,
      'viewportX': board.viewportX,
      'viewportY': board.viewportY,
      'zoomLevel': board.zoomLevel,
      'player': {
        'hp': player.hp,
        'maxHp': player.maxHp,
        'score': player.score,
        'streak': player.streak,
        'longestStreak': player.longestStreak,
        'deepestZone': player.deepestZone,
        'cellsRevealed': player.cellsRevealed,
        'minesHit': player.minesHit,
        'flagsPlaced': player.flagsPlaced,
        'correctFlags': player.correctFlags,
        'lootCollected': player.lootCollected,
        'doubleScoreRemaining': player.doubleScoreRemaining,
        'shieldActive': player.shieldActive,
        'coinsEarned': player.coinsEarned,
        'coinMultiplier': player.coinMultiplier,
        'powerUps': player.powerUps
            .map((p) => {'type': p.type.index, 'uses': p.uses})
            .toList(),
      },
      'changedCells': changedCells,
      'removedMines': GameEngine.removedMinePositions,
    };

    await _box.put(_saveKey, jsonEncode(saveData));
  }

  /// Restores a saved game. Returns null if no save exists or it's corrupted.
  GameSaveState? loadGame() {
    final raw = _box.get(_saveKey);
    if (raw == null) return null;

    try {
      final data = jsonDecode(raw as String) as Map<String, dynamic>;
      final playerData = data['player'] as Map<String, dynamic>;
      final powerUpsData = playerData['powerUps'] as List;

      final powerUps = powerUpsData.map((p) {
        final map = p as Map<String, dynamic>;
        final typeIndex = map['type'] as int;
        if (typeIndex < 0 || typeIndex >= PowerUpType.values.length) {
          throw SaveIncompatibleException('invalid PowerUpType index: $typeIndex');
        }
        return PowerUp(
          type: PowerUpType.values[typeIndex],
          uses: map['uses'] as int? ?? 1,
        );
      }).toList();

      final player = PlayerState(
        hp: playerData['hp'] as int,
        maxHp: playerData['maxHp'] as int,
        score: playerData['score'] as int,
        streak: playerData['streak'] as int,
        longestStreak: playerData['longestStreak'] as int,
        deepestZone: playerData['deepestZone'] as int,
        cellsRevealed: playerData['cellsRevealed'] as int,
        minesHit: playerData['minesHit'] as int,
        flagsPlaced: playerData['flagsPlaced'] as int,
        correctFlags: playerData['correctFlags'] as int,
        lootCollected: playerData['lootCollected'] as int,
        doubleScoreRemaining: playerData['doubleScoreRemaining'] as int,
        shieldActive: playerData['shieldActive'] as bool,
        coinsEarned: playerData['coinsEarned'] as int? ?? 0,
        coinMultiplier: playerData['coinMultiplier'] as int? ?? 1,
        powerUps: powerUps,
      );

      final seed = data['seed'] as int;
      final savedGeneratorVersion = data['generatorVersion'] as int? ?? 1;
      final isHardcoreMode = data['isHardcoreMode'] as bool? ?? false;
      final isWeeklyChallenge = data['isWeeklyChallenge'] as bool? ?? false;
      final classicSizeIndex = data['classicSize'] as int?;
      ClassicSize? classicSize;
      if (classicSizeIndex != null) {
        if (classicSizeIndex < 0 ||
            classicSizeIndex >= ClassicSize.values.length) {
          throw SaveIncompatibleException(
            'invalid ClassicSize index: $classicSizeIndex',
          );
        }
        classicSize = ClassicSize.values[classicSizeIndex];
      }

      // Restore removed mines BEFORE board creation so regenerated
      // chunks produce correct adjacent counts.
      final removedMines =
          (data['removedMines'] as List?)?.cast<String>() ?? [];
      Board board;
      if (classicSize != null && classicSize != ClassicSize.unlimited) {
        final config = ClassicConfig.fromSize(classicSize);
        board = GameEngine.createClassicBoard(
          seed,
          config.rows,
          config.cols,
          config.mineCount,
        );
        // Re-apply first-click mine removals on finite board
        if (removedMines.isNotEmpty) {
          GameEngine.setRemovedMinePositions(removedMines);
          for (final pos in removedMines) {
            final parts = pos.split(',');
            if (parts.length == 2) {
              final r = int.tryParse(parts[0]);
              final c = int.tryParse(parts[1]);
              if (r != null && c != null && GameEngine.isInBounds(board, r, c)) {
                var (b, cell) = GameEngine.getCell(board, r, c, seed);
                board = GameEngine.updateCell(
                  b,
                  cell.copyWith(hasMine: false, isShadowMine: false),
                );
              }
            }
          }
          // Recalculate adjacent counts across finite board after removals
          for (int r = 0; r < config.rows; r++) {
            for (int c = 0; c < config.cols; c++) {
              int count = 0;
              for (int dr = -1; dr <= 1; dr++) {
                for (int dc = -1; dc <= 1; dc++) {
                  if (dr == 0 && dc == 0) continue;
                  final nr = r + dr;
                  final nc = c + dc;
                  if (GameEngine.isInBounds(board, nr, nc)) {
                    final (b2, neighbor) = GameEngine.getCell(board, nr, nc, seed);
                    board = b2;
                    if (neighbor.hasMine && !neighbor.isShadowMine) count++;
                  }
                }
              }
              final (b3, cell) = GameEngine.getCell(board, r, c, seed);
              board = b3;
              if (cell.adjacentMines != count) {
                board = GameEngine.updateCell(
                  board,
                  cell.copyWith(adjacentMines: count),
                );
              }
            }
          }
        }
        board = board.copyWith(
          minesRemoved: data['minesRemoved'] as int? ?? removedMines.length,
        );
      } else {
        board = GameEngine.createBoard(
          seed,
          removedMines: removedMines,
          overrideBiomeResolver: isHardcoreMode ? HardcoreBiome.forZone : null,
        );
      }

      board = board.copyWith(
        viewportX: (data['viewportX'] as num).toDouble(),
        viewportY: (data['viewportY'] as num).toDouble(),
        zoomLevel: (data['zoomLevel'] as num).toDouble(),
      );

      // Apply changed cell states
      final changedCells = data['changedCells'] as List;
      for (final cellData in changedCells) {
        final map = cellData as Map<String, dynamic>;
        final row = map['r'] as int;
        final col = map['c'] as int;
        final stateIndex = map['s'] as int;
        if (stateIndex < 0 || stateIndex >= CellState.values.length) {
          throw SaveIncompatibleException('invalid CellState index: $stateIndex');
        }
        final cellState = CellState.values[stateIndex];

        var (updatedBoard, cell) = GameEngine.getCell(board, row, col, seed);
        board = updatedBoard;
        board = GameEngine.updateCell(board, cell.copyWith(state: cellState));
      }

      return GameSaveState(
        seed: seed,
        isDailyChallenge: data['isDailyChallenge'] as bool,
        isWeeklyChallenge: isWeeklyChallenge,
        isHardcoreMode: isHardcoreMode,
        classicSize: classicSize,
        runStartTime: DateTime.parse(data['runStartTime'] as String),
        canContinue: data['canContinue'] as bool,
        continueCount: data['continueCount'] as int,
        player: player,
        board: board,
        generatorVersion: savedGeneratorVersion,
      );
    } on SaveIncompatibleException {
      // Rethrow — BLoC handles this; save is preserved (D-10)
      rethrow;
    } catch (_) {
      // Corrupted save (non-enum issue), delete it
      _box.delete(_saveKey);
      return null;
    }
  }

  Future<void> deleteSave() async {
    await _box.delete(_saveKey);
  }
}

class GameSaveState {
  final int seed;
  final bool isDailyChallenge;
  final bool isWeeklyChallenge;
  final bool isHardcoreMode;
  final ClassicSize? classicSize;
  final DateTime runStartTime;
  final bool canContinue;
  final int continueCount;
  final PlayerState player;
  final Board board;
  final int generatorVersion;

  const GameSaveState({
    required this.seed,
    required this.isDailyChallenge,
    required this.runStartTime,
    required this.canContinue,
    required this.continueCount,
    required this.player,
    required this.board,
    this.isWeeklyChallenge = false,
    this.isHardcoreMode = false,
    this.classicSize,
    this.generatorVersion = 1,
  });
}
