import 'package:freezed_annotation/freezed_annotation.dart';

part 'achievements_event.freezed.dart';

@freezed
sealed class AchievementsEvent with _$AchievementsEvent {
  const factory AchievementsEvent.load() = LoadAchievements;
  const factory AchievementsEvent.trackProgress({
    required String achievementId,
    required double progress,
  }) = TrackAchievementProgress;
}
