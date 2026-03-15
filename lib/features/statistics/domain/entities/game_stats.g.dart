// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GameStats _$GameStatsFromJson(Map<String, dynamic> json) => _GameStats(
  totalRunsPlayed: (json['totalRunsPlayed'] as num?)?.toInt() ?? 0,
  totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
  highestScore: (json['highestScore'] as num?)?.toInt() ?? 0,
  totalTimePlayed: (json['totalTimePlayed'] as num?)?.toInt() ?? 0,
  totalCellsRevealed: (json['totalCellsRevealed'] as num?)?.toInt() ?? 0,
  totalMinesHit: (json['totalMinesHit'] as num?)?.toInt() ?? 0,
  totalFlagsPlaced: (json['totalFlagsPlaced'] as num?)?.toInt() ?? 0,
  correctFlags: (json['correctFlags'] as num?)?.toInt() ?? 0,
  longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
  totalStreakResets: (json['totalStreakResets'] as num?)?.toInt() ?? 0,
  deepestZoneReached: (json['deepestZoneReached'] as num?)?.toInt() ?? 1,
  runsReachingZone2: (json['runsReachingZone2'] as num?)?.toInt() ?? 0,
  runsReachingZone3: (json['runsReachingZone3'] as num?)?.toInt() ?? 0,
  runsReachingZone4: (json['runsReachingZone4'] as num?)?.toInt() ?? 0,
  runsReachingZone5: (json['runsReachingZone5'] as num?)?.toInt() ?? 0,
  totalLootCollected: (json['totalLootCollected'] as num?)?.toInt() ?? 0,
  scannersUsed: (json['scannersUsed'] as num?)?.toInt() ?? 0,
  shieldsUsed: (json['shieldsUsed'] as num?)?.toInt() ?? 0,
  medkitsUsed: (json['medkitsUsed'] as num?)?.toInt() ?? 0,
  magnetsUsed: (json['magnetsUsed'] as num?)?.toInt() ?? 0,
  doubleScoresUsed: (json['doubleScoresUsed'] as num?)?.toInt() ?? 0,
  shieldMinesAbsorbed: (json['shieldMinesAbsorbed'] as num?)?.toInt() ?? 0,
  totalCoinsEarned: (json['totalCoinsEarned'] as num?)?.toInt() ?? 0,
  dailyChallengesCompleted:
      (json['dailyChallengesCompleted'] as num?)?.toInt() ?? 0,
  dailyChallengeCurrentStreak:
      (json['dailyChallengeCurrentStreak'] as num?)?.toInt() ?? 0,
  dailyChallengeBestStreak:
      (json['dailyChallengeBestStreak'] as num?)?.toInt() ?? 0,
  dailyChallengeBestScore:
      (json['dailyChallengeBestScore'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$GameStatsToJson(_GameStats instance) =>
    <String, dynamic>{
      'totalRunsPlayed': instance.totalRunsPlayed,
      'totalScore': instance.totalScore,
      'highestScore': instance.highestScore,
      'totalTimePlayed': instance.totalTimePlayed,
      'totalCellsRevealed': instance.totalCellsRevealed,
      'totalMinesHit': instance.totalMinesHit,
      'totalFlagsPlaced': instance.totalFlagsPlaced,
      'correctFlags': instance.correctFlags,
      'longestStreak': instance.longestStreak,
      'totalStreakResets': instance.totalStreakResets,
      'deepestZoneReached': instance.deepestZoneReached,
      'runsReachingZone2': instance.runsReachingZone2,
      'runsReachingZone3': instance.runsReachingZone3,
      'runsReachingZone4': instance.runsReachingZone4,
      'runsReachingZone5': instance.runsReachingZone5,
      'totalLootCollected': instance.totalLootCollected,
      'scannersUsed': instance.scannersUsed,
      'shieldsUsed': instance.shieldsUsed,
      'medkitsUsed': instance.medkitsUsed,
      'magnetsUsed': instance.magnetsUsed,
      'doubleScoresUsed': instance.doubleScoresUsed,
      'shieldMinesAbsorbed': instance.shieldMinesAbsorbed,
      'totalCoinsEarned': instance.totalCoinsEarned,
      'dailyChallengesCompleted': instance.dailyChallengesCompleted,
      'dailyChallengeCurrentStreak': instance.dailyChallengeCurrentStreak,
      'dailyChallengeBestStreak': instance.dailyChallengeBestStreak,
      'dailyChallengeBestScore': instance.dailyChallengeBestScore,
    };
