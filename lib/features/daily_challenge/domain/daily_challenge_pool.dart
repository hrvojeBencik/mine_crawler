import 'package:flutter/material.dart';

/// A daily challenge definition with a specific goal the player must achieve.
class DailyChallengeGoal {
  final String title;
  final String description;
  final DailyChallengeType type;
  final int target;

  const DailyChallengeGoal({
    required this.title,
    required this.description,
    required this.type,
    required this.target,
  });

  /// Format the progress string for the HUD (e.g. "42/100").
  String formatProgress(int current) => '$current/$target';

  bool isComplete(int current) => current >= target;

  /// Short, action-oriented label for the HUD (e.g. "REVEAL 200 CELLS").
  String get goalLabel => switch (type) {
    DailyChallengeType.revealCells => 'REVEAL $target CELLS',
    DailyChallengeType.reachScore => 'REACH ${_formatNumber(target)} SCORE',
    DailyChallengeType.achieveStreak => 'GET $target STREAK',
    DailyChallengeType.reachZone => 'REACH ZONE $target',
    DailyChallengeType.correctFlags => 'FLAG $target MINES',
  };

  static String _formatNumber(int value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}K';
    return value.toString();
  }
}

enum DailyChallengeType {
  /// Reveal at least [target] cells.
  revealCells,

  /// Reach a score of at least [target].
  reachScore,

  /// Achieve a streak of at least [target] in a single run.
  achieveStreak,

  /// Reach zone [target] (1-based zone number).
  reachZone,

  /// Place at least [target] correct flags (on actual mines).
  correctFlags;

  IconData get icon => switch (this) {
    DailyChallengeType.revealCells => Icons.grid_on_rounded,
    DailyChallengeType.reachScore => Icons.star_rounded,
    DailyChallengeType.achieveStreak => Icons.local_fire_department_rounded,
    DailyChallengeType.reachZone => Icons.explore_rounded,
    DailyChallengeType.correctFlags => Icons.flag_rounded,
  };

  Color get color => switch (this) {
    DailyChallengeType.revealCells => const Color(0xFF42A5F5),
    DailyChallengeType.reachScore => const Color(0xFFFFD740),
    DailyChallengeType.achieveStreak => const Color(0xFFFF7043),
    DailyChallengeType.reachZone => const Color(0xFF66BB6A),
    DailyChallengeType.correctFlags => const Color(0xFFAB47BC),
  };
}

/// Pool of 50 daily challenges. Each day one is selected deterministically.
///
/// Targets are calibrated for 3–7 minutes of gameplay.
/// Cascade reveals can uncover many cells at once in low-density zones,
/// so cell/score targets are set high enough to require sustained play.
const List<DailyChallengeGoal> dailyChallengePool = [
  // --- Reveal Cells (15 challenges) ---
  // In Zone 1 (12% mines) cascades can reveal 20-40 cells per click.
  // 3 min ≈ 200-300 cells, 7 min ≈ 500-700 cells.
  DailyChallengeGoal(
    title: 'Steady Explorer',
    description: 'Reveal 200 cells',
    type: DailyChallengeType.revealCells,
    target: 200,
  ),
  DailyChallengeGoal(
    title: 'Field Scout',
    description: 'Reveal 250 cells',
    type: DailyChallengeType.revealCells,
    target: 250,
  ),
  DailyChallengeGoal(
    title: 'Ground Breaker',
    description: 'Reveal 300 cells',
    type: DailyChallengeType.revealCells,
    target: 300,
  ),
  DailyChallengeGoal(
    title: 'Terrain Mapper',
    description: 'Reveal 350 cells',
    type: DailyChallengeType.revealCells,
    target: 350,
  ),
  DailyChallengeGoal(
    title: 'Trailblazer',
    description: 'Reveal 400 cells',
    type: DailyChallengeType.revealCells,
    target: 400,
  ),
  DailyChallengeGoal(
    title: 'Mass Excavation',
    description: 'Reveal 450 cells',
    type: DailyChallengeType.revealCells,
    target: 450,
  ),
  DailyChallengeGoal(
    title: 'Deep Dig',
    description: 'Reveal 500 cells',
    type: DailyChallengeType.revealCells,
    target: 500,
  ),
  DailyChallengeGoal(
    title: 'Relentless Crawler',
    description: 'Reveal 550 cells',
    type: DailyChallengeType.revealCells,
    target: 550,
  ),
  DailyChallengeGoal(
    title: 'Marathon Miner',
    description: 'Reveal 600 cells',
    type: DailyChallengeType.revealCells,
    target: 600,
  ),
  DailyChallengeGoal(
    title: 'Iron Will',
    description: 'Reveal 650 cells',
    type: DailyChallengeType.revealCells,
    target: 650,
  ),
  DailyChallengeGoal(
    title: 'Half a Thousand',
    description: 'Reveal 700 cells',
    type: DailyChallengeType.revealCells,
    target: 700,
  ),
  DailyChallengeGoal(
    title: 'Sprint Sweep',
    description: 'Reveal 225 cells',
    type: DailyChallengeType.revealCells,
    target: 225,
  ),
  DailyChallengeGoal(
    title: 'Measured Advance',
    description: 'Reveal 275 cells',
    type: DailyChallengeType.revealCells,
    target: 275,
  ),
  DailyChallengeGoal(
    title: 'Unstoppable Force',
    description: 'Reveal 500 cells',
    type: DailyChallengeType.revealCells,
    target: 500,
  ),
  DailyChallengeGoal(
    title: 'Epic Excavation',
    description: 'Reveal 750 cells',
    type: DailyChallengeType.revealCells,
    target: 750,
  ),

  // --- Reach Score (12 challenges) ---
  // Score = cells * zone multiplier. Zone 1 = 1x, Zone 2 = 2x, etc.
  // Reaching score 3000 requires ~300 cells in Zone 1 or ~150 in Zone 2.
  // 3 min ≈ 3000-5000, 7 min ≈ 8000-15000.
  DailyChallengeGoal(
    title: 'Score Chaser',
    description: 'Reach a score of 3,000',
    type: DailyChallengeType.reachScore,
    target: 3000,
  ),
  DailyChallengeGoal(
    title: 'Point Collector',
    description: 'Reach a score of 4,000',
    type: DailyChallengeType.reachScore,
    target: 4000,
  ),
  DailyChallengeGoal(
    title: 'Score Hound',
    description: 'Reach a score of 5,000',
    type: DailyChallengeType.reachScore,
    target: 5000,
  ),
  DailyChallengeGoal(
    title: 'Point Machine',
    description: 'Reach a score of 6,000',
    type: DailyChallengeType.reachScore,
    target: 6000,
  ),
  DailyChallengeGoal(
    title: 'High Roller',
    description: 'Reach a score of 7,500',
    type: DailyChallengeType.reachScore,
    target: 7500,
  ),
  DailyChallengeGoal(
    title: 'Score Master',
    description: 'Reach a score of 9,000',
    type: DailyChallengeType.reachScore,
    target: 9000,
  ),
  DailyChallengeGoal(
    title: 'Grand Total',
    description: 'Reach a score of 10,000',
    type: DailyChallengeType.reachScore,
    target: 10000,
  ),
  DailyChallengeGoal(
    title: 'Elite Score',
    description: 'Reach a score of 12,000',
    type: DailyChallengeType.reachScore,
    target: 12000,
  ),
  DailyChallengeGoal(
    title: 'Score Legend',
    description: 'Reach a score of 15,000',
    type: DailyChallengeType.reachScore,
    target: 15000,
  ),
  DailyChallengeGoal(
    title: 'Modest Goal',
    description: 'Reach a score of 3,500',
    type: DailyChallengeType.reachScore,
    target: 3500,
  ),
  DailyChallengeGoal(
    title: 'Warm Up',
    description: 'Reach a score of 2,500',
    type: DailyChallengeType.reachScore,
    target: 2500,
  ),
  DailyChallengeGoal(
    title: 'Ambitious Target',
    description: 'Reach a score of 8,000',
    type: DailyChallengeType.reachScore,
    target: 8000,
  ),

  // --- Achieve Streak (10 challenges) ---
  // Streaks are hard: each cell must be safe, no mine hits.
  // In Zone 1 (12% mines), expected safe streak before hit ≈ 7-8 cells.
  // Reaching 20+ streak requires careful play over several minutes.
  DailyChallengeGoal(
    title: 'Getting Warmed Up',
    description: 'Achieve a 15-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 15,
  ),
  DailyChallengeGoal(
    title: 'On a Roll',
    description: 'Achieve a 20-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 20,
  ),
  DailyChallengeGoal(
    title: 'Hot Streak',
    description: 'Achieve a 25-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 25,
  ),
  DailyChallengeGoal(
    title: 'Streak Hunter',
    description: 'Achieve a 30-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 30,
  ),
  DailyChallengeGoal(
    title: 'Untouchable',
    description: 'Achieve a 35-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 35,
  ),
  DailyChallengeGoal(
    title: 'Streak Master',
    description: 'Achieve a 40-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 40,
  ),
  DailyChallengeGoal(
    title: 'Perfect Run',
    description: 'Achieve a 50-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 50,
  ),
  DailyChallengeGoal(
    title: 'Flawless',
    description: 'Achieve a 60-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 60,
  ),
  DailyChallengeGoal(
    title: 'Lucky Seven',
    description: 'Achieve a 18-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 18,
  ),
  DailyChallengeGoal(
    title: 'Dozen Dash',
    description: 'Achieve a 22-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 22,
  ),

  // --- Reach Zone (8 challenges) ---
  // Zone 2 starts at distance 16, Zone 3 at 31, Zone 4 at 51, Zone 5 at 76.
  // Reaching Zone 3+ requires navigating through higher mine densities.
  // Zone 3 ≈ 3-4 min, Zone 4 ≈ 5-6 min, Zone 5 ≈ 7+ min.
  DailyChallengeGoal(
    title: 'Into the Dust',
    description: 'Reach Zone 3',
    type: DailyChallengeType.reachZone,
    target: 3,
  ),
  DailyChallengeGoal(
    title: 'Crystal Bound',
    description: 'Reach Zone 4',
    type: DailyChallengeType.reachZone,
    target: 4,
  ),
  DailyChallengeGoal(
    title: 'Deep Diver',
    description: 'Reach Zone 5',
    type: DailyChallengeType.reachZone,
    target: 5,
  ),
  DailyChallengeGoal(
    title: 'Abyss Walker',
    description: 'Reach Zone 4',
    type: DailyChallengeType.reachZone,
    target: 4,
  ),
  DailyChallengeGoal(
    title: 'Beyond the Grasslands',
    description: 'Reach Zone 3',
    type: DailyChallengeType.reachZone,
    target: 3,
  ),
  DailyChallengeGoal(
    title: 'Cave Explorer',
    description: 'Reach Zone 4',
    type: DailyChallengeType.reachZone,
    target: 4,
  ),
  DailyChallengeGoal(
    title: 'Danger Zone',
    description: 'Reach Zone 5',
    type: DailyChallengeType.reachZone,
    target: 5,
  ),
  DailyChallengeGoal(
    title: 'The Final Frontier',
    description: 'Reach Zone 5',
    type: DailyChallengeType.reachZone,
    target: 5,
  ),

  // --- Correct Flags (5 challenges) ---
  // Flagging requires identifying mines via number clues.
  // Each correct flag takes ~20-30 seconds of analysis.
  // 8 flags ≈ 3 min, 15 flags ≈ 5-6 min, 20 flags ≈ 7 min.
  DailyChallengeGoal(
    title: 'Mine Spotter',
    description: 'Correctly flag 8 mines',
    type: DailyChallengeType.correctFlags,
    target: 8,
  ),
  DailyChallengeGoal(
    title: 'Flag Expert',
    description: 'Correctly flag 12 mines',
    type: DailyChallengeType.correctFlags,
    target: 12,
  ),
  DailyChallengeGoal(
    title: 'Sharpshooter',
    description: 'Correctly flag 15 mines',
    type: DailyChallengeType.correctFlags,
    target: 15,
  ),
  DailyChallengeGoal(
    title: 'Mine Whisperer',
    description: 'Correctly flag 18 mines',
    type: DailyChallengeType.correctFlags,
    target: 18,
  ),
  DailyChallengeGoal(
    title: 'Precision Flagger',
    description: 'Correctly flag 22 mines',
    type: DailyChallengeType.correctFlags,
    target: 22,
  ),
];

/// Get today's challenge deterministically from the pool.
DailyChallengeGoal getTodayChallenge(DateTime date) {
  // Use a simple hash of the date to pick from the pool
  final dayHash = date.year * 10000 + date.month * 100 + date.day;
  // Multiply by a prime to spread distribution, then mod by pool size
  final index = (dayHash * 7919) % dailyChallengePool.length;
  return dailyChallengePool[index];
}
