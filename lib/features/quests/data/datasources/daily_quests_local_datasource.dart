import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../domain/entities/daily_quest.dart';

@lazySingleton
class DailyQuestsLocalDataSource {
  final CoinsLocalDataSource _coinsSource;

  DailyQuestsLocalDataSource(this._coinsSource);

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  String _dayKey([DateTime? now]) {
    final d = (now ?? DateTime.now()).toUtc();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  List<DailyQuest> getTodayQuests([DateTime? now]) {
    return DailyQuest.forDate((now ?? DateTime.now()).toUtc());
  }

  int getProgress(String questId, [DateTime? now]) {
    return _box.get('dq_${_dayKey(now)}_prog_$questId', defaultValue: 0) as int;
  }

  bool isClaimed(String questId, [DateTime? now]) {
    return _box.get('dq_${_dayKey(now)}_claimed_$questId', defaultValue: false)
        as bool;
  }

  bool isBonusChestClaimed([DateTime? now]) {
    return _box.get('dq_${_dayKey(now)}_chest', defaultValue: false) as bool;
  }

  int completedCount([DateTime? now]) {
    int count = 0;
    for (final q in getTodayQuests(now)) {
      if (getProgress(q.id, now) >= q.target) count++;
    }
    return count;
  }

  bool canClaimBonusChest([DateTime? now]) {
    return completedCount(now) >= 3 && !isBonusChestClaimed(now);
  }

  /// Records end-of-run stats against today's 3 quests.
  Future<void> recordRunStats({
    required int cellsRevealed,
    required int correctFlags,
    required int deepestZone,
    required int longestStreak,
    required int lootCollected,
    required int finalScore,
    DateTime? now,
  }) async {
    final key = _dayKey(now);
    for (final q in getTodayQuests(now)) {
      final cur = getProgress(q.id, now);
      int next = cur;
      switch (q.type) {
        case DailyQuestType.revealCells:
          next = cur + cellsRevealed;
        case DailyQuestType.flagMines:
          next = cur + correctFlags;
        case DailyQuestType.reachZone:
          next = max(cur, deepestZone);
        case DailyQuestType.hitStreak:
          next = max(cur, longestStreak);
        case DailyQuestType.collectLoot:
          next = cur + lootCollected;
        case DailyQuestType.scorePoints:
          next = max(cur, finalScore);
        case DailyQuestType.playRuns:
          next = cur + 1;
        case DailyQuestType.usePowerUps:
          break; // incremented live in recordPowerUpUsed()
      }
      if (next != cur) {
        await _box.put('dq_${key}_prog_${q.id}', next.clamp(0, q.target));
      }
    }
  }

  Future<void> recordPowerUpUsed([DateTime? now]) async {
    final key = _dayKey(now);
    for (final q in getTodayQuests(now)) {
      if (q.type == DailyQuestType.usePowerUps) {
        final cur = getProgress(q.id, now);
        if (cur < q.target) {
          await _box.put('dq_${key}_prog_${q.id}', cur + 1);
        }
      }
    }
  }

  Future<int> claimQuest(DailyQuest quest, [DateTime? now]) async {
    if (isClaimed(quest.id, now)) return 0;
    if (getProgress(quest.id, now) < quest.target) return 0;
    await _box.put('dq_${_dayKey(now)}_claimed_${quest.id}', true);
    await _coinsSource.addCoins(quest.rewardCoins);
    return quest.rewardCoins;
  }

  Future<int> claimBonusChest([DateTime? now]) async {
    if (!canClaimBonusChest(now)) return 0;
    await _box.put('dq_${_dayKey(now)}_chest', true);
    await _coinsSource.addCoins(DailyQuest.bonusChestReward);
    return DailyQuest.bonusChestReward;
  }
}
