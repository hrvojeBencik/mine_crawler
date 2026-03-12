import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';

@lazySingleton
class StreakRewardsLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveSettingsBox);

  Set<int> getClaimedRewards() {
    final list = _box.get('claimed_streak_rewards', defaultValue: <int>[]);
    return (list as List).cast<int>().toSet();
  }

  Future<void> claimReward(int requiredDays) async {
    final claimed = getClaimedRewards();
    claimed.add(requiredDays);
    await _box.put('claimed_streak_rewards', claimed.toList());
  }

  bool isRewardClaimed(int requiredDays) {
    return getClaimedRewards().contains(requiredDays);
  }
}
