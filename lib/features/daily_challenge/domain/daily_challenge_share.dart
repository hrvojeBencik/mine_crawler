import '../../../core/constants/store_links.dart';
import 'package:share_plus/share_plus.dart';

import '../../game/domain/entities/run_summary.dart';
import 'daily_challenge_pool.dart';

/// Generates and shares a spoiler-free daily challenge result card,
/// similar to Wordle's shareable grid.
class DailyChallengeShare {
  DailyChallengeShare._();

  /// Day number since a fixed epoch (2025-01-01) for a clean "#N" label.
  static int dayNumber(DateTime date) {
    final epoch = DateTime(2025, 1, 1);
    return date.difference(epoch).inDays + 1;
  }

  /// Build the shareable text for a completed daily challenge.
  static String buildShareText({
    required RunSummary summary,
    required DailyChallengeGoal goal,
    required DateTime date,
    required int streak,
  }) {
    final dayNum = dayNumber(date);
    final minutes = summary.runDuration.inMinutes;
    final seconds = summary.runDuration.inSeconds % 60;

    final buf = StringBuffer()
      ..writeln('Mine Crawler Daily #$dayNum')
      ..writeln()
      ..writeln('${goal.title} — Completed!')
      ..writeln('Score: ${summary.finalScore}')
      ..writeln('Time: ${minutes}m ${seconds}s')
      ..writeln(
        'Cells: ${summary.cellsRevealed} | Streak: ${summary.longestStreak}',
      );

    if (streak > 1) {
      buf.writeln('Daily streak: $streak days');
    }

    buf.writeln();
    buf.write('How deep can you crawl?');

    return StoreLinks.withLink(buf.toString());
  }

  /// Share the daily challenge result via the system share sheet.
  static Future<void> share({
    required RunSummary summary,
    required DailyChallengeGoal goal,
    required DateTime date,
    required int streak,
  }) async {
    final text = buildShareText(
      summary: summary,
      goal: goal,
      date: date,
      streak: streak,
    );
    await Share.share(text, subject: 'Mine Crawler Daily');
  }

  /// Share from the daily challenge page (no full RunSummary available).
  static Future<void> shareFromPage({
    required DailyChallengeGoal goal,
    required DateTime date,
    required int streak,
    required int score,
  }) async {
    final dayNum = dayNumber(date);

    final buf = StringBuffer()
      ..writeln('Mine Crawler Daily #$dayNum')
      ..writeln()
      ..writeln('${goal.title} — Completed!')
      ..writeln('Score: $score');

    if (streak > 1) {
      buf.writeln('Daily streak: $streak days');
    }

    buf.writeln();
    buf.write('How deep can you crawl?');

    await Share.share(
      StoreLinks.withLink(buf.toString()),
      subject: 'Mine Crawler Daily',
    );
  }
}
