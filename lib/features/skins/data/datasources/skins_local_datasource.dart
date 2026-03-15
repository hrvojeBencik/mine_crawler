import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../domain/entities/cell_skin.dart';

@lazySingleton
class SkinsLocalDataSource {
  final CoinsLocalDataSource _coinsSource;

  SkinsLocalDataSource(this._coinsSource);

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  CellSkinId getActiveSkin() {
    final name = _box.get('active_skin', defaultValue: 'classic') as String;
    return CellSkinId.values.firstWhere(
      (s) => s.name == name,
      orElse: () => CellSkinId.classic,
    );
  }

  Future<void> setActiveSkin(CellSkinId skin) async {
    await _box.put('active_skin', skin.name);
  }

  Set<CellSkinId> getUnlockedSkins() {
    final list = _box.get('unlocked_skins', defaultValue: <String>['classic']);
    return (list as List)
        .map(
          (name) => CellSkinId.values.firstWhere(
            (s) => s.name == (name as String),
            orElse: () => CellSkinId.classic,
          ),
        )
        .toSet();
  }

  Future<void> unlockSkin(CellSkinId skin) async {
    final current = getUnlockedSkins();
    current.add(skin);
    await _box.put('unlocked_skins', current.map((s) => s.name).toList());
  }

  /// Purchase a skin with coins. Returns true if successful.
  Future<bool> purchaseSkin(CellSkinId skinId) async {
    final skin = CellSkin.fromId(skinId);
    if (skin.price <= 0) return false;

    final unlocked = getUnlockedSkins();
    if (unlocked.contains(skinId)) return false;

    final spent = await _coinsSource.spendCoins(skin.price);
    if (!spent) return false;

    await unlockSkin(skinId);
    return true;
  }

  int get coinBalance => _coinsSource.getBalance();
}
