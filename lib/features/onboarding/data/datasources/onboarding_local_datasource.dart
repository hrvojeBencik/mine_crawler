import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';

@lazySingleton
class OnboardingLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  bool hasCompletedTutorial(int tutorialId) {
    return _box.get('tutorial_completed_$tutorialId', defaultValue: false)
        as bool;
  }

  Future<void> markTutorialCompleted(int tutorialId) async {
    await _box.put('tutorial_completed_$tutorialId', true);
  }

  bool hasSeenLoot(String lootName) {
    return _box.get('loot_seen_$lootName', defaultValue: false) as bool;
  }

  Future<void> markLootSeen(String lootName) async {
    await _box.put('loot_seen_$lootName', true);
  }

  Future<void> resetTutorials() async {
    final keys = _box.keys.where(
      (k) => k.toString().startsWith('tutorial_completed_'),
    );
    for (final key in keys) {
      await _box.delete(key);
    }
  }
}
