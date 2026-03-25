// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'achievement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Achievement _$AchievementFromJson(Map<String, dynamic> json) => _Achievement(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  category: $enumDecode(_$AchievementCategoryEnumMap, json['category']),
  iconName: json['iconName'] as String,
  progress: (json['progress'] as num?)?.toDouble() ?? 0,
  targetValue: (json['targetValue'] as num?)?.toDouble() ?? 1,
  isUnlocked: json['isUnlocked'] as bool? ?? false,
  unlockedAt: json['unlockedAt'] == null
      ? null
      : DateTime.parse(json['unlockedAt'] as String),
);

Map<String, dynamic> _$AchievementToJson(_Achievement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'category': _$AchievementCategoryEnumMap[instance.category]!,
      'iconName': instance.iconName,
      'progress': instance.progress,
      'targetValue': instance.targetValue,
      'isUnlocked': instance.isUnlocked,
      'unlockedAt': instance.unlockedAt?.toIso8601String(),
    };

const _$AchievementCategoryEnumMap = {
  AchievementCategory.progression: 'progression',
  AchievementCategory.skill: 'skill',
  AchievementCategory.collection: 'collection',
  AchievementCategory.streak: 'streak',
  AchievementCategory.exploration: 'exploration',
  AchievementCategory.challenge: 'challenge',
  AchievementCategory.hidden: 'hidden',
};
