import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../app/di.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/share_image_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../game/domain/entities/run_summary.dart';
import '../../../game/presentation/widgets/share_card.dart';
import '../../../game/domain/engine/game_engine.dart';
import '../../data/datasources/daily_challenge_local_datasource.dart';
import '../../domain/daily_challenge_pool.dart';
import '../../domain/daily_challenge_share.dart';

@RoutePage()
class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  late final DailyChallengeLocalDataSource _dataSource;
  late bool _hasAttempted;
  late bool _hasCompleted;
  late int _bestScore;
  late int _currentStreak;
  late int _bestStreak;
  late List<LeaderboardEntry> _leaderboard;

  final DateTime _today = DateTime.now();

  int get _todaySeed => GameEngine.dailySeed(_today);

  DailyChallengeGoal get _todayGoal => getTodayChallenge(_today);

  String get _todayFormatted =>
      '${_today.year}-${_today.month.toString().padLeft(2, '0')}-${_today.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _dataSource = getIt<DailyChallengeLocalDataSource>();
    _loadData();
  }

  void _loadData() {
    _hasAttempted = _dataSource.hasAttemptedToday();
    _hasCompleted = _dataSource.hasCompletedToday();
    _bestScore = _dataSource.getTodayBestScore();
    _currentStreak = _dataSource.getCurrentStreak();
    _bestStreak = _dataSource.getBestStreak();
    _leaderboard = _dataSource.getLeaderboard();
  }

  bool get _isInfiniteDaily =>
      kDebugMode &&
      Hive.box(AppConstants.hiveSettingsBox)
              .get('dev_infinite_daily', defaultValue: false)
          as bool;

  void _playChallenge() {
    // Block replay if today's challenge is already completed
    // (unless infinite daily mode is enabled in dev options)
    if (_hasCompleted && !_isInfiniteDaily) return;

    context.router
        .push(GameRoute(isDailyChallenge: true, dailyChallengeDate: _today))
        .then((_) {
          // Refresh data when returning from game
          if (mounted) setState(() => _loadData());
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daily Challenge'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTodayCard(),
          const SizedBox(height: 16),
          _buildStreakCard(),
          const SizedBox(height: 16),
          _buildPlayButton(),
          const SizedBox(height: 24),
          _buildLeaderboardHeader(),
          const SizedBox(height: 12),
          _buildLeaderboard(),
        ],
      ),
    );
  }

  Widget _buildTodayCard() {
    final goal = _todayGoal;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderColor: _hasCompleted ? const Color(0xFF4CAF50).withAlpha(80) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _hasCompleted
                    ? Icons.check_circle_rounded
                    : Icons.calendar_today_rounded,
                color: _hasCompleted
                    ? const Color(0xFF4CAF50)
                    : AppColors.secondary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _hasCompleted ? 'Challenge Complete!' : 'Today\'s Challenge',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _hasCompleted
                        ? const Color(0xFF4CAF50)
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_hasCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withAlpha(30),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'DONE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF4CAF50),
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Goal objective — prominent display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  goal.type.color.withAlpha(_hasCompleted ? 15 : 25),
                  goal.type.color.withAlpha(_hasCompleted ? 8 : 12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _hasCompleted
                    ? const Color(0xFF4CAF50).withAlpha(50)
                    : goal.type.color.withAlpha(60),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Goal type badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: goal.type.color.withAlpha(30),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        goal.type.icon,
                        color: goal.type.color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            goal.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Large goal label
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: goal.type.color.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      goal.goalLabel,
                      style: TextStyle(
                        color: _hasCompleted
                            ? const Color(0xFF4CAF50)
                            : goal.type.color,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _todayFormatted,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
              ),
              const Spacer(),
              Text(
                'Seed: $_todaySeed',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
          if (_hasAttempted) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Best Score: $_bestScore',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(height: 8),
                Text(
                  '$_currentStreak',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Current Streak',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: GlassCard(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.secondary,
                  size: 20,
                ),
                const SizedBox(height: 8),
                Text(
                  '$_bestStreak',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Best Streak',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _shareDailyResult() async {
    final analytics = getIt<AnalyticsService>();

    final shareCard = ShareCard(
      summary: RunSummary(
        finalScore: _bestScore,
        cellsRevealed: 0,
        minesHit: 0,
        longestStreak: 0,
        deepestZone: 1,
        lootCollected: 0,
        runDuration: Duration.zero,
        timestamp: _today,
        seed: _todaySeed,
        isDailyChallenge: true,
        isCompleted: _hasCompleted,
      ),
      dailyChallengeGoal: _todayGoal,
      dailyStreak: _currentStreak,
    );

    final shared = await ShareImageService.shareWidget(
      shareCard,
      subject: 'Mine Crawler Daily',
    );

    analytics.logRunShared(
      shareType: 'daily',
      shareFormat: shared ? 'image' : 'text',
    );

    if (shared) return;

    // Text fallback
    DailyChallengeShare.shareFromPage(
      goal: _todayGoal,
      date: _today,
      streak: _currentStreak,
      score: _bestScore,
    );
  }

  Widget _buildPlayButton() {
    if (_hasCompleted) {
      final infinite = _isInfiniteDaily;
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withAlpha(20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF4CAF50).withAlpha(50)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF4CAF50),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Completed — come back tomorrow!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF4CAF50),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _shareDailyResult,
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('Share Results'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: const Color(0xFF4CAF50).withAlpha(100)),
                foregroundColor: const Color(0xFF4CAF50),
              ),
            ),
          ),
          if (infinite) ...[
            const SizedBox(height: 10),
            AnimatedButton(
              onPressed: _playChallenge,
              backgroundColor: AppColors.warning.withAlpha(30),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.all_inclusive_rounded,
                      color: AppColors.warning,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Play Another (Dev)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }

    return AnimatedButton(
      onPressed: _playChallenge,
      gradient: _hasAttempted ? null : AppColors.primaryGradient,
      backgroundColor: _hasAttempted ? AppColors.surfaceLight : null,
      child: Center(
        child: Text(
          _hasAttempted ? 'Try Again' : 'Play Today\'s Challenge',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardHeader() {
    return Row(
      children: [
        const Icon(
          Icons.leaderboard_rounded,
          color: AppColors.secondary,
          size: 22,
        ),
        const SizedBox(width: 8),
        Text(
          'Leaderboard',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        Text(
          '${_leaderboard.length} entries',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
        ),
      ],
    );
  }

  Widget _buildLeaderboard() {
    if (_leaderboard.isEmpty) {
      return GlassCard(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.textTertiary,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'No entries yet',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Complete a daily challenge to get on the board!',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_leaderboard.length, (index) {
        final entry = _leaderboard[index];
        final rank = index + 1;
        final isToday = entry.date == _todayFormatted;

        return _buildLeaderboardTile(rank, entry, isToday);
      }),
    );
  }

  Widget _buildLeaderboardTile(int rank, LeaderboardEntry entry, bool isToday) {
    final rankColor = switch (rank) {
      1 => const Color(0xFFFFD700), // Gold
      2 => const Color(0xFFC0C0C0), // Silver
      3 => const Color(0xFFCD7F32), // Bronze
      _ => AppColors.textTertiary,
    };

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderColor: isToday ? AppColors.primary.withAlpha(120) : null,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: rank <= 3
                ? Icon(Icons.emoji_events_rounded, color: rankColor, size: 22)
                : Text(
                    '#$rank',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.date,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isToday
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(30),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'TODAY',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${entry.score}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: rank <= 3 ? rankColor : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
