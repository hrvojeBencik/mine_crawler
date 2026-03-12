import 'package:injectable/injectable.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/repositories/achievements_repository.dart';
import '../datasources/achievements_local_datasource.dart';

@LazySingleton(as: AchievementsRepository)
class AchievementsRepositoryImpl implements AchievementsRepository {
  final AchievementsLocalDataSource localDataSource;

  AchievementsRepositoryImpl(this.localDataSource);

  @override
  Future<List<Achievement>> getAchievements() async {
    return localDataSource.getAchievements();
  }

  @override
  Future<void> updateAchievementProgress(
    String achievementId,
    double progress,
  ) async {
    await localDataSource.updateProgress(achievementId, progress);
  }

  @override
  Future<void> unlockAchievement(String achievementId) async {
    await localDataSource.unlockAchievement(achievementId);
  }
}
