// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeaderboardEntry _$LeaderboardEntryFromJson(Map<String, dynamic> json) =>
    _LeaderboardEntry(
      uid: json['uid'] as String,
      username: json['username'] as String,
      score: (json['score'] as num).toInt(),
      mode: json['mode'] as String,
      classicSize: json['classicSize'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$LeaderboardEntryToJson(_LeaderboardEntry instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'username': instance.username,
      'score': instance.score,
      'mode': instance.mode,
      'classicSize': instance.classicSize,
      'timestamp': instance.timestamp.toIso8601String(),
    };
