import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/leaderboard_entry.dart';

part 'leaderboard_state.freezed.dart';

enum LeaderboardStatus { initial, loading, loaded, error }

@freezed
abstract class LeaderboardState with _$LeaderboardState {
  const factory LeaderboardState({
    @Default(LeaderboardStatus.initial) LeaderboardStatus status,
    @Default([]) List<LeaderboardEntry> topScores,
    @Default([]) List<LeaderboardEntry> userScores,
    @Default('endless') String selectedMode,
    String? selectedClassicSize,
    String? errorMessage,
  }) = _LeaderboardState;
}
