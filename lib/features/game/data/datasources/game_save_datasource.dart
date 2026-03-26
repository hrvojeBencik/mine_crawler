import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/board.dart';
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
      'isHardcoreMode': isHardcoreMode,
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
        powerUps: powerUps,
      );

      final seed = data['seed'] as int;
      final savedGeneratorVersion = data['generatorVersion'] as int? ?? 1;

      // Restore removed mines BEFORE board creation so regenerated
      // chunks produce correct adjacent counts.
      final removedMines =
          (data['removedMines'] as List?)?.cast<String>() ?? [];
      var board = GameEngine.createBoard(seed, removedMines: removedMines);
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
        isHardcoreMode: data['isHardcoreMode'] as bool? ?? false,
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
  final bool isHardcoreMode;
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
    this.isHardcoreMode = false,
    this.generatorVersion = 1,
  });
}
