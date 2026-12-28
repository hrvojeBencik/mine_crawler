import 'package:flutter_test/flutter_test.dart';
import 'package:mine_crawler/features/game/domain/engine/game_engine.dart';
import 'package:mine_crawler/features/game/domain/entities/board.dart';
import 'package:mine_crawler/features/game/domain/entities/cell.dart';
import 'package:mine_crawler/features/game/domain/entities/chunk.dart';
import 'package:mine_crawler/features/game/domain/entities/hardcore_biome.dart';
import 'package:mine_crawler/features/game/domain/entities/player_state.dart';
import 'package:mine_crawler/features/game/domain/entities/power_up.dart';

void main() {
  group('GameEngine core mechanics', () {
    test('first reveal is always safe and triggers a cascade', () {
      const seed = 42;
      final board = GameEngine.createBoard(seed);
      const player = PlayerState();

      final (newBoard, newPlayer, revealed, _) = GameEngine.revealCell(
        board,
        player,
        0,
        0,
        seed,
      );

      expect(newPlayer.hp, player.hp);
      expect(newPlayer.minesHit, 0);
      expect(revealed.length, greaterThan(1));
      expect(revealed.every((c) => c.state == CellState.revealed), isTrue);
      expect(newBoard.chunks, isNotEmpty);
    });

    test('hardcore mode spawns zero loot across generated chunks', () {
      const seed = 98765;
      final board = GameEngine.createBoard(
        seed,
        overrideBiomeResolver: HardcoreBiome.forZone,
      );

      for (final chunk in board.chunks.values) {
        for (final row in chunk.cells) {
          for (final cell in row) {
            expect(
              cell.loot,
              isNull,
              reason:
                  'Hardcore cell (${cell.row},${cell.col}) must not have loot',
            );
          }
        }
      }
    });

    test('score uses cellZone rather than viewport center zone', () {
      const seed = 1001;
      var board = GameEngine.createBoard(seed);
      // Pan viewport far away into Zone 5+ (distance > 80 cells)
      board = board.copyWith(
        viewportX: 4000,
        viewportY: 4000,
        screenWidth: 400,
        screenHeight: 800,
        zoomLevel: 1.0,
      );
      const player = PlayerState();

      final (_, pFarViewport, revealedFar, _) = GameEngine.revealCell(
        board,
        player,
        0,
        0,
        seed,
      );

      // Same click with viewport at spawn (Zone 1)
      final boardAtSpawn = GameEngine.createBoard(seed).copyWith(
        viewportX: 0,
        viewportY: 0,
        screenWidth: 400,
        screenHeight: 800,
        zoomLevel: 1.0,
      );
      final (_, pAtSpawn, revealedSpawn, _) = GameEngine.revealCell(
        boardAtSpawn,
        player,
        0,
        0,
        seed,
      );

      expect(revealedFar.length, revealedSpawn.length);
      expect(pFarViewport.score, pAtSpawn.score);
    });

    test('chordReveal stops immediately when player HP reaches 0', () {
      // Build a tiny 3x3 finite board where center (1,1) is revealed with
      // adjacentMines=1, (0,0) is falsely flagged, and (0,1) & (0,2) are mines.
      final cells = List.generate(
        GameEngine.chunkSize,
        (r) => List.generate(GameEngine.chunkSize, (c) {
          if (r == 1 && c == 1) {
            return const Cell(
              row: 1,
              col: 1,
              state: CellState.revealed,
              adjacentMines: 1,
            );
          }
          if (r == 0 && c == 0) {
            return const Cell(
              row: 0,
              col: 0,
              state: CellState.flagged,
              hasMine: false,
            );
          }
          if (r == 0 && (c == 1 || c == 2)) {
            return Cell(
              row: r,
              col: c,
              state: CellState.unrevealed,
              hasMine: true,
            );
          }
          return Cell(row: r, col: c);
        }),
      );
      final board = Board(
        chunks: {'0,0': Chunk(chunkX: 0, chunkY: 0, cells: cells, biomeZone: 1)},
        boardRows: 3,
        boardCols: 3,
      );
      const player = PlayerState(hp: 1, maxHp: 1, cellsRevealed: 1);

      final (_, afterPlayer, _, _) = GameEngine.chordReveal(
        board,
        player,
        1,
        1,
        1,
      );

      expect(afterPlayer.hp, 0, reason: 'HP must not drop below 0');
      expect(afterPlayer.minesHit, 1, reason: 'Should stop after lethal mine');
    });

    test('applyScannerPowerUp respects bounds, counts correctFlags and returns loot', () {
      final cells = List.generate(
        GameEngine.chunkSize,
        (r) => List.generate(GameEngine.chunkSize, (c) {
          if (r == 0 && c == 1) {
            return const Cell(row: 0, col: 1, hasMine: true);
          }
          if (r == 1 && c == 0) {
            return const Cell(row: 1, col: 0, loot: LootType.coins);
          }
          return Cell(row: r, col: c);
        }),
      );
      final board = Board(
        chunks: {'0,0': Chunk(chunkX: 0, chunkY: 0, cells: cells, biomeZone: 1)},
        boardRows: 2,
        boardCols: 2,
      );
      const player = PlayerState(
        powerUps: [PowerUp(type: PowerUpType.scanner)],
      );

      final (newBoard, newPlayer, affected, foundLoot) =
          GameEngine.applyScannerPowerUp(board, player, 0, 0, 1);

      // Only 4 cells are within the 2x2 finite board bounds
      expect(affected.length, 4);
      expect(newPlayer.correctFlags, 1);
      expect(newPlayer.flagsPlaced, 1);
      expect(newPlayer.cellsRevealed, 3);
      expect(newPlayer.powerUps, isEmpty);
      expect(foundLoot, [LootType.coins]);

      // Mine cell should be flagged
      final (_, mineCell) = GameEngine.getCell(newBoard, 0, 1, 1);
      expect(mineCell.state, CellState.flagged);
    });

    test('addLootToInventory respects maxSlots for Pro (4) vs Free (3)', () {
      var player = const PlayerState();
      player = GameEngine.addLootToInventory(player, LootType.scanner, maxSlots: 4);
      player = GameEngine.addLootToInventory(player, LootType.shield, maxSlots: 4);
      player = GameEngine.addLootToInventory(player, LootType.medkit, maxSlots: 4);
      player = GameEngine.addLootToInventory(player, LootType.magnet, maxSlots: 4);

      expect(player.powerUps.length, 4);

      var freePlayer = const PlayerState();
      freePlayer = GameEngine.addLootToInventory(freePlayer, LootType.scanner, maxSlots: 3);
      freePlayer = GameEngine.addLootToInventory(freePlayer, LootType.shield, maxSlots: 3);
      freePlayer = GameEngine.addLootToInventory(freePlayer, LootType.medkit, maxSlots: 3);
      freePlayer = GameEngine.addLootToInventory(freePlayer, LootType.magnet, maxSlots: 3);

      expect(freePlayer.powerUps.length, 3);
      expect(freePlayer.powerUps.first.type, PowerUpType.shield);
      expect(freePlayer.powerUps.last.type, PowerUpType.magnet);
    });

    test('classic finite board places exact mine count within bounds', () {
      final board = GameEngine.createClassicBoard(123, 9, 9, 10);
      int mines = 0;
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          final (_, cell) = GameEngine.getCell(board, r, c, 123);
          if (cell.hasMine) mines++;
        }
      }
      expect(mines, 10);
      expect(GameEngine.isInBounds(board, 0, 0), isTrue);
      expect(GameEngine.isInBounds(board, 8, 8), isTrue);
      expect(GameEngine.isInBounds(board, 9, 0), isFalse);
      expect(GameEngine.isInBounds(board, -1, 0), isFalse);
    });
  });
}
