import 'daily_challenge_pool.dart';

/// Pool of 50 weekly challenges. Significantly harder targets than daily.
///
/// Each week one is selected deterministically based on year + ISO week number.
const List<DailyChallengeGoal> weeklyChallengePool = [
  // --- Reveal Cells (15 challenges) ---
  DailyChallengeGoal(
    title: 'Marathon Explorer',
    description: 'Reveal 800 cells',
    type: DailyChallengeType.revealCells,
    target: 800,
  ),
  DailyChallengeGoal(
    title: 'Thousand Steps',
    description: 'Reveal 1,000 cells',
    type: DailyChallengeType.revealCells,
    target: 1000,
  ),
  DailyChallengeGoal(
    title: 'Mass Excavator',
    description: 'Reveal 1,200 cells',
    type: DailyChallengeType.revealCells,
    target: 1200,
  ),
  DailyChallengeGoal(
    title: 'Relentless Digger',
    description: 'Reveal 1,500 cells',
    type: DailyChallengeType.revealCells,
    target: 1500,
  ),
  DailyChallengeGoal(
    title: 'Terrain Dominator',
    description: 'Reveal 1,800 cells',
    type: DailyChallengeType.revealCells,
    target: 1800,
  ),
  DailyChallengeGoal(
    title: 'Two Thousand',
    description: 'Reveal 2,000 cells',
    type: DailyChallengeType.revealCells,
    target: 2000,
  ),
  DailyChallengeGoal(
    title: 'Surface Eater',
    description: 'Reveal 2,200 cells',
    type: DailyChallengeType.revealCells,
    target: 2200,
  ),
  DailyChallengeGoal(
    title: 'Deep Cartographer',
    description: 'Reveal 2,500 cells',
    type: DailyChallengeType.revealCells,
    target: 2500,
  ),
  DailyChallengeGoal(
    title: 'Tunnel Vision',
    description: 'Reveal 2,800 cells',
    type: DailyChallengeType.revealCells,
    target: 2800,
  ),
  DailyChallengeGoal(
    title: 'Three Thousand',
    description: 'Reveal 3,000 cells',
    type: DailyChallengeType.revealCells,
    target: 3000,
  ),
  DailyChallengeGoal(
    title: 'Grand Explorer',
    description: 'Reveal 3,500 cells',
    type: DailyChallengeType.revealCells,
    target: 3500,
  ),
  DailyChallengeGoal(
    title: 'Legendary Miner',
    description: 'Reveal 4,000 cells',
    type: DailyChallengeType.revealCells,
    target: 4000,
  ),
  DailyChallengeGoal(
    title: 'Absolute Unit',
    description: 'Reveal 4,500 cells',
    type: DailyChallengeType.revealCells,
    target: 4500,
  ),
  DailyChallengeGoal(
    title: 'Five Thousand',
    description: 'Reveal 5,000 cells',
    type: DailyChallengeType.revealCells,
    target: 5000,
  ),
  DailyChallengeGoal(
    title: 'The Excavation',
    description: 'Reveal 6,000 cells',
    type: DailyChallengeType.revealCells,
    target: 6000,
  ),

  // --- Reach Score (12 challenges) ---
  DailyChallengeGoal(
    title: 'Score Hunter',
    description: 'Reach a score of 20,000',
    type: DailyChallengeType.reachScore,
    target: 20000,
  ),
  DailyChallengeGoal(
    title: 'Quarter Century',
    description: 'Reach a score of 25,000',
    type: DailyChallengeType.reachScore,
    target: 25000,
  ),
  DailyChallengeGoal(
    title: 'Score Crusher',
    description: 'Reach a score of 30,000',
    type: DailyChallengeType.reachScore,
    target: 30000,
  ),
  DailyChallengeGoal(
    title: 'Point Hoarder',
    description: 'Reach a score of 35,000',
    type: DailyChallengeType.reachScore,
    target: 35000,
  ),
  DailyChallengeGoal(
    title: 'Forty Grand',
    description: 'Reach a score of 40,000',
    type: DailyChallengeType.reachScore,
    target: 40000,
  ),
  DailyChallengeGoal(
    title: 'Score Titan',
    description: 'Reach a score of 45,000',
    type: DailyChallengeType.reachScore,
    target: 45000,
  ),
  DailyChallengeGoal(
    title: 'Half Century',
    description: 'Reach a score of 50,000',
    type: DailyChallengeType.reachScore,
    target: 50000,
  ),
  DailyChallengeGoal(
    title: 'Score Overlord',
    description: 'Reach a score of 60,000',
    type: DailyChallengeType.reachScore,
    target: 60000,
  ),
  DailyChallengeGoal(
    title: 'Seventy K',
    description: 'Reach a score of 70,000',
    type: DailyChallengeType.reachScore,
    target: 70000,
  ),
  DailyChallengeGoal(
    title: 'Score Emperor',
    description: 'Reach a score of 80,000',
    type: DailyChallengeType.reachScore,
    target: 80000,
  ),
  DailyChallengeGoal(
    title: 'Ninety Thousand',
    description: 'Reach a score of 90,000',
    type: DailyChallengeType.reachScore,
    target: 90000,
  ),
  DailyChallengeGoal(
    title: 'One Hundred K',
    description: 'Reach a score of 100,000',
    type: DailyChallengeType.reachScore,
    target: 100000,
  ),

  // --- Achieve Streak (10 challenges) ---
  DailyChallengeGoal(
    title: 'Endurance Run',
    description: 'Achieve a 60-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 60,
  ),
  DailyChallengeGoal(
    title: 'Iron Nerves',
    description: 'Achieve a 70-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 70,
  ),
  DailyChallengeGoal(
    title: 'Steady Hand',
    description: 'Achieve an 80-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 80,
  ),
  DailyChallengeGoal(
    title: 'Near Perfection',
    description: 'Achieve a 90-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 90,
  ),
  DailyChallengeGoal(
    title: 'Century Streak',
    description: 'Achieve a 100-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 100,
  ),
  DailyChallengeGoal(
    title: 'Streak Demon',
    description: 'Achieve a 120-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 120,
  ),
  DailyChallengeGoal(
    title: 'Untouchable Legend',
    description: 'Achieve a 140-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 140,
  ),
  DailyChallengeGoal(
    title: 'Streak God',
    description: 'Achieve a 160-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 160,
  ),
  DailyChallengeGoal(
    title: 'Inhuman Precision',
    description: 'Achieve a 180-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 180,
  ),
  DailyChallengeGoal(
    title: 'Two Hundred',
    description: 'Achieve a 200-cell streak',
    type: DailyChallengeType.achieveStreak,
    target: 200,
  ),

  // --- Reach Zone (8 challenges) ---
  DailyChallengeGoal(
    title: 'Crystal Explorer',
    description: 'Reach Zone 4',
    type: DailyChallengeType.reachZone,
    target: 4,
  ),
  DailyChallengeGoal(
    title: 'Crystal Veteran',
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
    title: 'Abyss Pioneer',
    description: 'Reach Zone 5',
    type: DailyChallengeType.reachZone,
    target: 5,
  ),
  DailyChallengeGoal(
    title: 'The Deep End',
    description: 'Reach Zone 5',
    type: DailyChallengeType.reachZone,
    target: 5,
  ),
  DailyChallengeGoal(
    title: 'Void Walker',
    description: 'Reach Zone 6',
    type: DailyChallengeType.reachZone,
    target: 6,
  ),
  DailyChallengeGoal(
    title: 'Abyssal Depths',
    description: 'Reach Zone 6',
    type: DailyChallengeType.reachZone,
    target: 6,
  ),
  DailyChallengeGoal(
    title: 'The Final Frontier',
    description: 'Reach Zone 7',
    type: DailyChallengeType.reachZone,
    target: 7,
  ),

  // --- Correct Flags (5 challenges) ---
  DailyChallengeGoal(
    title: 'Flag Master',
    description: 'Correctly flag 25 mines',
    type: DailyChallengeType.correctFlags,
    target: 25,
  ),
  DailyChallengeGoal(
    title: 'Precision Expert',
    description: 'Correctly flag 30 mines',
    type: DailyChallengeType.correctFlags,
    target: 30,
  ),
  DailyChallengeGoal(
    title: 'Mine Radar',
    description: 'Correctly flag 35 mines',
    type: DailyChallengeType.correctFlags,
    target: 35,
  ),
  DailyChallengeGoal(
    title: 'Flag Surgeon',
    description: 'Correctly flag 40 mines',
    type: DailyChallengeType.correctFlags,
    target: 40,
  ),
  DailyChallengeGoal(
    title: 'Absolute Precision',
    description: 'Correctly flag 50 mines',
    type: DailyChallengeType.correctFlags,
    target: 50,
  ),
];

/// Get this week's challenge deterministically from the pool.
DailyChallengeGoal getThisWeekChallenge(DateTime date) {
  final wn = weekNumber(date);
  final weekHash = date.year * 100 + wn;
  final index = (weekHash * 104729) % weeklyChallengePool.length;
  return weeklyChallengePool[index];
}

/// ISO week number for a given date.
int weekNumber(DateTime date) {
  // ISO 8601: Week 1 is the week containing the first Thursday of the year.
  final jan4 = DateTime(date.year, 1, 4);
  final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
  return ((dayOfYear + jan4.weekday) / 7).ceil();
}

/// Monday 00:00:00 of the week containing [date].
DateTime weekStart(DateTime date) {
  final monday = date.subtract(Duration(days: date.weekday - 1));
  return DateTime(monday.year, monday.month, monday.day);
}

/// Sunday 23:59:59 of the week containing [date].
DateTime weekEnd(DateTime date) {
  final sunday = date.add(Duration(days: 7 - date.weekday));
  return DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59);
}

/// Days remaining until the week ends (Sunday 23:59).
int daysRemainingInWeek(DateTime date) {
  return 7 - date.weekday;
}

/// Week key for display: "W12" or "W01".
String weekLabel(DateTime date) {
  return 'W${weekNumber(date).toString().padLeft(2, '0')}';
}

/// Seed for the weekly challenge board.
int weeklySeed(DateTime date) {
  return date.year * 100 + weekNumber(date);
}
