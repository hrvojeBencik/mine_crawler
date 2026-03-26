import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';

@lazySingleton
class CoinsLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  static const String _coinStateKey = 'coin_state';
  // Legacy keys — kept for one-time migration read only
  static const String _balanceKey = 'coin_balance';
  static const String _totalEarnedKey = 'coins_total_earned';

  /// Read coin state from compound key, falling back to legacy keys on first access.
  Map<String, dynamic> _getCoinState() {
    final existing = _box.get(_coinStateKey);
    if (existing != null) {
      return Map<String, dynamic>.from(existing as Map);
    }
    // Migration: read legacy keys on first access
    return {
      'balance': _box.get(_balanceKey, defaultValue: 0) as int,
      'totalEarned': _box.get(_totalEarnedKey, defaultValue: 0) as int,
    };
  }

  int getBalance() => (_getCoinState()['balance'] as int?) ?? 0;

  int getTotalEarned() => (_getCoinState()['totalEarned'] as int?) ?? 0;

  Future<void> addCoins(int amount) async {
    if (amount <= 0) return;
    final state = _getCoinState();
    await _box.put(_coinStateKey, {
      'balance': (state['balance'] as int) + amount,
      'totalEarned': (state['totalEarned'] as int) + amount,
    });
  }

  Future<bool> spendCoins(int amount) async {
    if (amount <= 0) return false;
    final state = _getCoinState();
    final current = state['balance'] as int;
    if (current < amount) return false;
    await _box.put(_coinStateKey, {
      'balance': current - amount,
      'totalEarned': state['totalEarned'] as int,
    });
    return true;
  }
}
