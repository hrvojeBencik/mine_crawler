import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_entry.freezed.dart';
part 'leaderboard_entry.g.dart';

@freezed
abstract class LeaderboardEntry with _$LeaderboardEntry {
  const LeaderboardEntry._();

  const factory LeaderboardEntry({
    required String uid,
    required String username,
    required int score,
    required String mode,
    String? classicSize,
    required DateTime timestamp,
  }) = _LeaderboardEntry;

  /// Deterministic document ID: one entry per user per mode/size.
  String get docId {
    if (classicSize != null) return '${uid}_${mode}_$classicSize';
    return '${uid}_$mode';
  }

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardEntryFromJson(json);
}
