import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_event.freezed.dart';

@freezed
abstract class LeaderboardEvent with _$LeaderboardEvent {
  const factory LeaderboardEvent.loadTopScores({
    required String mode,
    String? classicSize,
  }) = LoadTopScores;
  const factory LeaderboardEvent.loadUserScores({required String uid}) =
      LoadUserScores;
}
