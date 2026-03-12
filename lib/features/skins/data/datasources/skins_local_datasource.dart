import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/cell_skin.dart';

@lazySingleton
class SkinsLocalDataSource {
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
}
