import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../domain/entities/upgrade.dart';

@lazySingleton
class UpgradesLocalDataSource {
  final CoinsLocalDataSource _coinsSource;

  UpgradesLocalDataSource(this._coinsSource);

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  static String _key(UpgradeType type) => 'upgrade_level_${type.id}';

  int getLevel(UpgradeType type) {
    final raw = _box.get(_key(type), defaultValue: 0) as int;
    return raw.clamp(0, type.maxLevel);
  }

  Map<UpgradeType, int> getAllLevels() {
    return {for (final t in UpgradeType.values) t: getLevel(t)};
  }

  int get coinBalance => _coinsSource.getBalance();

  /// Attempts to buy the next level of [type]. Returns true if successful.
  Future<bool> purchaseUpgrade(UpgradeType type) async {
    final level = getLevel(type);
    if (level >= type.maxLevel) return false;
    final cost = type.costForNextLevel(level);
    final spent = await _coinsSource.spendCoins(cost);
    if (!spent) return false;
    await _box.put(_key(type), level + 1);
    return true;
  }

  // ─── Derived Gameplay Modifiers ──────────────────────────────

  /// Coin earnings multiplier (1.0 .. 1.5).
  double get coinBonusMultiplier => 1.0 + getLevel(UpgradeType.coinMagnet) * 0.10;

  /// Loot spawn rate multiplier (1.0 .. 1.6).
  double get lootChanceMultiplier =>
      1.0 + getLevel(UpgradeType.luckyFinder) * 0.12;

  /// Extra starting max HP for Endless runs (0, 1, or 2).
  int get bonusStartingHp {
    final lv = getLevel(UpgradeType.extraArmor);
    if (lv >= 5) return 2;
    if (lv >= 3) return 1;
    return 0;
  }

  /// Scanner sweep radius: 1 (3x3) or 2 (5x5 at Lv3+).
  int get scannerRadius => getLevel(UpgradeType.scannerBoost) >= 3 ? 2 : 1;

  /// Bonus score per cell revealed by Scanner.
  int get scannerBonusScorePerCell => getLevel(UpgradeType.scannerBoost) * 5;

  /// Total moves granted by a Double Score power-up (15 .. 30).
  int get doubleScoreMoves =>
      15 + getLevel(UpgradeType.doubleScoreMastery) * 3;
}
