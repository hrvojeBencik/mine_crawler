import 'package:flutter_test/flutter_test.dart';
import 'package:mine_crawler/features/game/domain/engine/game_engine.dart';
import 'package:mine_crawler/features/game/domain/entities/board.dart';
import 'package:mine_crawler/features/game/domain/entities/cell.dart';
import 'package:mine_crawler/features/game/domain/entities/chunk.dart';
import 'package:mine_crawler/features/game/domain/entities/friend_challenge.dart';
import 'package:mine_crawler/features/game/domain/entities/player_state.dart';
import 'package:mine_crawler/features/game/domain/entities/power_up.dart';
import 'package:mine_crawler/features/game/domain/entities/run_summary.dart';
import 'package:mine_crawler/features/quests/domain/entities/daily_quest.dart';
import 'package:mine_crawler/features/upgrades/domain/entities/upgrade.dart';

void main() {
  group('v1.5.0 Permanent Upgrades', () {
    test('UpgradeType cost scales monotonically and stops at maxLevel', () {
      for (final type in UpgradeType.values) {
        int prev = 0;
        for (int lv = 0; lv < type.maxLevel; lv++) {
          final cost = type.costForNextLevel(lv);
          expect(cost, greaterThan(prev));
          prev = cost;
        }
        expect(type.costForNextLevel(type.maxLevel), 0);
      }
    });

    test('Wide Scanner (radius=2) sweeps 5x5 and awards bonus score', () {
      final cells = List.generate(
        GameEngine.chunkSize,
        (r) => List.generate(
          GameEngine.chunkSize,
          (c) => Cell(row: r, col: c),
        ),
      );
      final board = Board(
        chunks: {'0,0': Chunk(chunkX: 0, chunkY: 0, cells: cells, biomeZone: 1)},
        boardRows: 8,
        boardCols: 8,
      );
      const player = PlayerState(
        powerUps: [PowerUp(type: PowerUpType.scanner)],
      );

      final (_, updated, affected, _) = GameEngine.applyScannerPowerUp(
        board,
        player,
        4,
        4,
        1,
        radius: 2,
        bonusScorePerCell: 15,
      );

      expect(affected.length, 25);
      expect(updated.cellsRevealed, 25);
      expect(updated.score, 25 * 15);
    });

    test('activateDoubleScore respects upgraded moves count', () {
      const player = PlayerState(
        powerUps: [PowerUp(type: PowerUpType.doubleScore)],
      );
      final upgraded = GameEngine.activateDoubleScore(player, moves: 27);
      expect(upgraded.doubleScoreRemaining, 27);
      expect(upgraded.powerUps, isEmpty);
    });
  });

  group('v1.5.0 Daily Quests', () {
    test('forDate returns 3 distinct-type quests deterministically', () {
      final d = DateTime.utc(2026, 12, 28);
      final q1 = DailyQuest.forDate(d);
      final q2 = DailyQuest.forDate(d);

      expect(q1.length, 3);
      expect(q1.map((q) => q.id).toList(), q2.map((q) => q.id).toList());
      expect(q1.map((q) => q.type).toSet().length, 3);
    });
  });

  group('v1.5.0 Friend Challenge (Wordle-style)', () {
    test('biomeEmojiBar scales with deepestZone', () {
      expect(FriendChallenge.biomeEmojiBar(1), '🟩⬜⬜⬜⬜');
      expect(FriendChallenge.biomeEmojiBar(3), '🟩🟧🟪⬜⬜');
      expect(FriendChallenge.biomeEmojiBar(6), '🟩🟧🟪🟥⬛🔥');
    });

    test('buildChallengeText includes emoji bar, seed, and store link', () {
      final summary = RunSummary(
        finalScore: 14250,
        cellsRevealed: 220,
        minesHit: 3,
        longestStreak: 28,
        deepestZone: 4,
        lootCollected: 7,
        runDuration: const Duration(minutes: 4, seconds: 12),
        timestamp: DateTime.utc(2026, 12, 28),
        seed: 482910,
      );

      final text = FriendChallenge.buildChallengeText(summary);
      expect(text, contains('🟩🟧🟪🟥⬜'));
      expect(text, contains('Seed: #482910'));
      expect(text, contains('14,250'));
      expect(text, contains('hrvojebencik.github.io/mine-crawler'));

      // Round-trip seed parsing from full pasted message
      expect(FriendChallenge.parseSeed(text), 482910);
    });

    test('parseSeed handles raw digits, hash-prefixed, and invalid inputs', () {
      expect(FriendChallenge.parseSeed('482910'), 482910);
      expect(FriendChallenge.parseSeed('#482910'), 482910);
      expect(FriendChallenge.parseSeed('Seed: #99123'), 99123);
      expect(FriendChallenge.parseSeed('hello world'), isNull);
      expect(FriendChallenge.parseSeed(''), isNull);
    });
  });
}
