import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';

@lazySingleton
class CoinsLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  static const String _balanceKey = 'coin_balance';
  static const String _totalEarnedKey = 'coins_total_earned';

  int getBalance() {
    return _box.get(_balanceKey, defaultValue: 0) as int;
  }

  int getTotalEarned() {
    return _box.get(_totalEarnedKey, defaultValue: 0) as int;
  }

  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    final current = getBalance();
    final totalEarned = getTotalEarned();
    await _box.put(_balanceKey, current + amount);
    await _box.put(_totalEarnedKey, totalEarned + amount);
  }

  Future<bool> spendCoins(int amount) async {
    if (amount <= 0) return false;
    final current = getBalance();
    if (current < amount) return false;
    await _box.put(_balanceKey, current - amount);
    return true;
  }
}
