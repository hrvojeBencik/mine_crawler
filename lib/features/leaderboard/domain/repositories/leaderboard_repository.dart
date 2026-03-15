import '../entities/leaderboard_entry.dart';

abstract class LeaderboardRepository {
  /// Submits a score to the leaderboard.
  Future<void> submitScore(LeaderboardEntry entry);

  /// Fetches the top scores for a given mode.
  /// [mode] is either 'endless' or 'classic'.
  /// [classicSize] filters classic entries by size (small/medium/large/unlimited).
  Future<List<LeaderboardEntry>> getTopScores({
    required String mode,
    String? classicSize,
    int limit = 50,
  });

  /// Fetches a specific user's best scores.
  Future<List<LeaderboardEntry>> getUserBestScores({
    required String uid,
    int limit = 10,
  });

  /// Updates the username on all leaderboard entries for a given user.
  Future<void> updateUsername({
    required String uid,
    required String newUsername,
  });
}
