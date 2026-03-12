import '../entities/achievement.dart';

abstract class AchievementsRepository {
  Future<List<Achievement>> getAchievements();
  Future<void> updateAchievementProgress(String achievementId, double progress);
  Future<void> unlockAchievement(String achievementId);
}
