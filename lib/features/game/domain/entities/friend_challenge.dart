import '../../../../core/constants/store_links.dart';
import 'biome_config.dart';
import 'run_summary.dart';

/// Builds Wordle-style spoiler-free share cards and parses friend seed codes.
class FriendChallenge {
  FriendChallenge._();

  /// Builds a 5-tile biome progression emoji bar (e.g. 🟩🟧🟪🟥⬛️).
  static String biomeEmojiBar(int deepestZone) {
    const zoneEmojis = ['🟩', '🟧', '🟪', '🟥', '⬛'];
    final reached = deepestZone.clamp(1, 6);
    final buf = StringBuffer();
    for (int i = 0; i < zoneEmojis.length; i++) {
      buf.write(i < reached ? zoneEmojis[i] : '⬜');
    }
    if (deepestZone >= 6) {
      buf.write('🔥');
    }
    return buf.toString();
  }

  /// Generates a viral, spoiler-free Friend Challenge share message with seed.
  static String buildChallengeText(RunSummary summary) {
    final biome = BiomeConfig.forZone(summary.deepestZone);
    final bar = biomeEmojiBar(summary.deepestZone);
    final modeTag = summary.isHardcoreMode ? ' [HARDCORE]' : '';
    final scoreStr = _formatScore(summary.finalScore);

    final body = StringBuffer()
      ..writeln('Mine Crawler$modeTag ⛏️')
      ..writeln('$bar ${biome.name} (Zone ${summary.deepestZone})')
      ..writeln(
        'Score: $scoreStr · Streak: ${summary.longestStreak} · Seed: #${summary.seed}',
      )
      ..writeln()
      ..writeln('Can you beat me on the exact same minefield?');

    return StoreLinks.withLink(body.toString());
  }

  /// Extracts a numeric seed from raw user input or a pasted share message.
  /// Returns null if no valid positive integer seed is found.
  static int? parseSeed(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    // First look for explicit "Seed: #12345" pattern in pasted share text
    final tagged = RegExp(r'seed[:\s#]+(\d{1,9})', caseSensitive: false)
        .firstMatch(trimmed);
    if (tagged != null) {
      return int.tryParse(tagged.group(1)!);
    }

    // Otherwise accept plain digits (optional leading #)
    final digits = trimmed.replaceFirst(RegExp(r'^#'), '');
    if (RegExp(r'^\d{1,9}$').hasMatch(digits)) {
      return int.tryParse(digits);
    }
    return null;
  }

  static String _formatScore(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}
