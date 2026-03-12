import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/achievement.dart';

part 'achievements_state.freezed.dart';

@freezed
sealed class AchievementsState with _$AchievementsState {
  const factory AchievementsState.initial() = AchievementsInitial;
  const factory AchievementsState.loading() = AchievementsLoading;
  const factory AchievementsState.loaded(List<Achievement> achievements) =
      AchievementsLoaded;
  const factory AchievementsState.error(String message) = AchievementsError;
}
