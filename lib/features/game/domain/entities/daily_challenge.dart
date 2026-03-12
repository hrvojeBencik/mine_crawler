import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_challenge.freezed.dart';
part 'daily_challenge.g.dart';

@freezed
abstract class DailyChallenge with _$DailyChallenge {
  const factory DailyChallenge({
    required DateTime date,
    required int seed,
    @Default(1) int startingZone,
    int? bestScore,
    @Default(false) bool isCompleted,
    @Default(0) int attempts,
  }) = _DailyChallenge;

  factory DailyChallenge.fromJson(Map<String, dynamic> json) =>
      _$DailyChallengeFromJson(json);
}
