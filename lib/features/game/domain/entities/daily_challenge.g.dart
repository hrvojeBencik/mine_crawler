// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_challenge.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyChallenge _$DailyChallengeFromJson(Map<String, dynamic> json) =>
    _DailyChallenge(
      date: DateTime.parse(json['date'] as String),
      seed: (json['seed'] as num).toInt(),
      startingZone: (json['startingZone'] as num?)?.toInt() ?? 1,
      bestScore: (json['bestScore'] as num?)?.toInt(),
      isCompleted: json['isCompleted'] as bool? ?? false,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DailyChallengeToJson(_DailyChallenge instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'seed': instance.seed,
      'startingZone': instance.startingZone,
      'bestScore': instance.bestScore,
      'isCompleted': instance.isCompleted,
      'attempts': instance.attempts,
    };
