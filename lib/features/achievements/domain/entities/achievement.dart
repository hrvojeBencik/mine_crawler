import 'package:freezed_annotation/freezed_annotation.dart';

part 'achievement.freezed.dart';
part 'achievement.g.dart';

enum AchievementCategory { progression, skill, collection, streak, exploration, challenge, hidden }

@freezed
abstract class Achievement with _$Achievement {
  const Achievement._();

  const factory Achievement({
    required String id,
    required String title,
    required String description,
    required AchievementCategory category,
    required String iconName,
    @Default(0) double progress,
    @Default(1) double targetValue,
    @Default(false) bool isUnlocked,
    DateTime? unlockedAt,
  }) = _Achievement;

  double get progressPercentage =>
      targetValue > 0 ? (progress / targetValue).clamp(0.0, 1.0) : 0.0;

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);
}
