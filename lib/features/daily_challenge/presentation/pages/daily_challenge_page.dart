import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../app/di.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/share_image_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';
import '../../../game/domain/entities/run_summary.dart';
import '../../../game/presentation/widgets/share_card.dart';
import '../../../game/domain/engine/game_engine.dart';
import '../../data/datasources/daily_challenge_local_datasource.dart';
import '../../data/datasources/weekly_challenge_local_datasource.dart';
import '../../domain/daily_challenge_pool.dart';
import '../../domain/daily_challenge_share.dart';
import '../../domain/weekly_challenge_pool.dart';

@RoutePage()
class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Daily
  late final DailyChallengeLocalDataSource _dailySource;
  late bool _dailyHasAttempted;
  late bool _dailyHasCompleted;
  late int _dailyBestScore;
  late int _dailyCurrentStreak;
  late int _dailyBestStreak;
  late bool _canRepairStreak;
  bool _isLoadingRepairAd = false;
  late List<LeaderboardEntry> _dailyLeaderboard;

  // Weekly
  late final WeeklyChallengeLocalDataSource _weeklySource;
  late bool _weeklyHasAttempted;
  late bool _weeklyHasCompleted;
  late int _weeklyBestScore;
  late int _weeklyCurrentStreak;
  late int _weeklyBestStreak;
  late List<WeeklyLeaderboardEntry> _weeklyLeaderboard;

  final DateTime _today = DateTime.now();

  int get _todaySeed => GameEngine.dailySeed(_today);

  DailyChallengeGoal get _todayGoal => getTodayChallenge(_today);
  DailyChallengeGoal get _weekGoal => getThisWeekChallenge(_today);

  String get _todayFormatted =>
      '${_today.year}-${_today.month.toString().padLeft(2, '0')}-${_today.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        getIt<AnalyticsService>().logTabSwitched(
          tab: _tabController.index == 0 ? 'daily' : 'weekly',
        );
      }
    });
    _dailySource = getIt<DailyChallengeLocalDataSource>();
    _weeklySource = getIt<WeeklyChallengeLocalDataSource>();
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() {
    // Daily
    _dailyHasAttempted = _dailySource.hasAttemptedToday();
    _dailyHasCompleted = _dailySource.hasCompletedToday();
    _dailyBestScore = _dailySource.getTodayBestScore();
    _dailyCurrentStreak = _dailySource.getCurrentStreak();
    _dailyBestStreak = _dailySource.getBestStreak();
    _canRepairStreak = _dailySource.canRepairStreak();
    _dailyLeaderboard = _dailySource.getLeaderboard();

    // Weekly
    _weeklyHasAttempted = _weeklySource.hasAttemptedThisWeek();
    _weeklyHasCompleted = _weeklySource.hasCompletedThisWeek();
    _weeklyBestScore = _weeklySource.getThisWeekBestScore();
    _weeklyCurrentStreak = _weeklySource.getCurrentStreak();
    _weeklyBestStreak = _weeklySource.getBestStreak();
    _weeklyLeaderboard = _weeklySource.getLeaderboard();
  }

  bool get _isInfiniteDaily =>
      kDebugMode &&
      Hive.box(AppConstants.hiveSettingsBox)
              .get('dev_infinite_daily', defaultValue: false)
          as bool;

  void _playDailyChallenge() {
    if (_dailyHasCompleted && !_isInfiniteDaily) return;

    context.router
        .push(GameRoute(isDailyChallenge: true, dailyChallengeDate: _today))
        .then((_) {
          if (mounted) setState(() => _loadData());
        });
  }

  void _playWeeklyChallenge() {
    if (_weeklyHasCompleted) return;

    context.router
        .push(GameRoute(
          isWeeklyChallenge: true,
          weeklyChallengeDate: weekStart(_today),
        ))
        .then((_) {
          if (mounted) setState(() => _loadData());
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Challenges'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textTertiary,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 16),
                  const SizedBox(width: 6),
                  const Text('Daily'),
                  if (_dailyHasCompleted) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.date_range_rounded, size: 16),
                  const SizedBox(width: 6),
                  const Text('Weekly'),
                  if (_weeklyHasCompleted) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailyTab(),
          _buildWeeklyTab(),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  DAILY TAB
  // ═══════════════════════════════════════════════════════════════

  void _repairDailyStreak({required bool isPremium}) {
    if (isPremium) {
      _dailySource.repairStreak().then((_) {
        if (mounted) {
          setState(() => _loadData());
          AppToast.success(context, 'Streak repaired! Complete today to keep it alive.');
        }
      });
      return;
    }
    if (_isLoadingRepairAd) return;
    setState(() => _isLoadingRepairAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () async {
        await _dailySource.repairStreak();
        getIt<AnalyticsService>().logRewardedAdCompleted(reward: 'streak_repair');
        if (mounted) {
          setState(() {
            _isLoadingRepairAd = false;
            _loadData();
          });
          AppToast.success(context, 'Streak repaired! Complete today to keep it alive.');
        }
      },
      onFailed: () {
        getIt<AnalyticsService>().logRewardedAdFailed(placement: 'daily_streak_repair');
        if (mounted) {
          setState(() => _isLoadingRepairAd = false);
          AppToast.info(
            context,
            'Ad not available right now. Try again.',
            icon: Icons.videocam_off_rounded,
          );
        }
      },
    );
  }

  Widget _buildDailyTab() {
    final isPremium = context.select<SubscriptionBloc, bool>(
      (bloc) => bloc.state.maybeWhen(
        loaded: (status, _) => status.isPremium,
        orElse: () => false,
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_canRepairStreak)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: _isLoadingRepairAd
                  ? null
                  : () => _repairDailyStreak(isPremium: isPremium),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8F00).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFF8F00).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    if (_isLoadingRepairAd)
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFFB74D),
                        ),
                      )
                    else
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: Color(0xFFFF8F00),
                        size: 24,
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Repair Your $_dailyCurrentStreak-Day Streak',
                            style: const TextStyle(
                              color: Color(0xFFFFB74D),
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isPremium
                                ? 'Missed yesterday? Tap to restore for free (Pro)'
                                : 'Missed yesterday? Watch a short ad to save it',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isPremium
                          ? Icons.favorite_rounded
                          : Icons.play_circle_filled_rounded,
                      color: const Color(0xFFFFB74D),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        _buildChallengeCard(
          goal: _todayGoal,
          hasCompleted: _dailyHasCompleted,
          hasAttempted: _dailyHasAttempted,
          bestScore: _dailyBestScore,
          dateLabel: _todayFormatted,
          seedLabel: 'Seed: $_todaySeed',
        ),
        const SizedBox(height: 16),
        _buildStreakCards(
          currentStreak: _dailyCurrentStreak,
          bestStreak: _dailyBestStreak,
        ),
        const SizedBox(height: 16),
        _buildDailyPlayButton(),
        const SizedBox(height: 24),
        _buildLeaderboardHeader(_dailyLeaderboard.length),
        const SizedBox(height: 12),
        _buildDailyLeaderboard(),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  WEEKLY TAB
  // ═══════════════════════════════════════════════════════════════

  Widget _buildWeeklyTab() {
    final daysLeft = daysRemainingInWeek(_today);
    final wLabel = weekLabel(_today);
    final wSeed = weeklySeed(_today);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildChallengeCard(
          goal: _weekGoal,
          hasCompleted: _weeklyHasCompleted,
          hasAttempted: _weeklyHasAttempted,
          bestScore: _weeklyBestScore,
          dateLabel: '$wLabel · ${_today.year}',
          seedLabel: 'Seed: $wSeed',
          isWeekly: true,
          daysRemaining: daysLeft,
        ),
        const SizedBox(height: 16),
        _buildStreakCards(
          currentStreak: _weeklyCurrentStreak,
          bestStreak: _weeklyBestStreak,
          label: 'weeks',
        ),
        const SizedBox(height: 16),
        _buildWeeklyPlayButton(),
        const SizedBox(height: 24),
        _buildLeaderboardHeader(_weeklyLeaderboard.length),
        const SizedBox(height: 12),
        _buildWeeklyLeaderboard(),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  SHARED WIDGETS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildChallengeCard({
    required DailyChallengeGoal goal,
    required bool hasCompleted,
    required bool hasAttempted,
    required int bestScore,
    required String dateLabel,
    required String seedLabel,
    bool isWeekly = false,
    int? daysRemaining,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderColor: hasCompleted ? const Color(0xFF4CAF50).withAlpha(80) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasCompleted
                    ? Icons.check_circle_rounded
                    : isWeekly
                        ? Icons.date_range_rounded
                        : Icons.calendar_today_rounded,
                color: hasCompleted
                    ? const Color(0xFF4CAF50)
                    : AppColors.secondary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasCompleted
                      ? 'Challenge Complete!'
                      : isWeekly
                          ? 'This Week\'s Challenge'
                          : 'Today\'s Challenge',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: hasCompleted
                        ? const Color(0xFF4CAF50)
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (hasCompleted)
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
                  goal.type.color.withAlpha(hasCompleted ? 15 : 25),
                  goal.type.color.withAlpha(hasCompleted ? 8 : 12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasCompleted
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
                        color: hasCompleted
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
                dateLabel,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textTertiary),
              ),
              if (daysRemaining != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withAlpha(20),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    daysRemaining == 0
                        ? 'Last day!'
                        : '$daysRemaining day${daysRemaining == 1 ? '' : 's'} left',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                seedLabel,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
          if (hasAttempted) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Best Score: $bestScore',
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

  Widget _buildStreakCards({
    required int currentStreak,
    required int bestStreak,
    String label = 'days',
  }) {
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
                  '$currentStreak',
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
                  '$bestStreak',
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

  Widget _buildLeaderboardHeader(int count) {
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
          '$count entries',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textTertiary),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  DAILY PLAY BUTTON
  // ═══════════════════════════════════════════════════════════════

  Future<void> _shareDailyResult() async {
    final analytics = getIt<AnalyticsService>();

    final shareCard = ShareCard(
      summary: RunSummary(
        finalScore: _dailyBestScore,
        cellsRevealed: 0,
        minesHit: 0,
        longestStreak: 0,
        deepestZone: 1,
        lootCollected: 0,
        runDuration: Duration.zero,
        timestamp: _today,
        seed: _todaySeed,
        isDailyChallenge: true,
        isCompleted: _dailyHasCompleted,
      ),
      dailyChallengeGoal: _todayGoal,
      dailyStreak: _dailyCurrentStreak,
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
      streak: _dailyCurrentStreak,
      score: _dailyBestScore,
    );
  }

  Widget _buildDailyPlayButton() {
    if (_dailyHasCompleted) {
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
              onPressed: _playDailyChallenge,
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
      onPressed: _playDailyChallenge,
      gradient: _dailyHasAttempted ? null : AppColors.primaryGradient,
      backgroundColor: _dailyHasAttempted ? AppColors.surfaceLight : null,
      child: Center(
        child: Text(
          _dailyHasAttempted ? 'Try Again' : 'Play Today\'s Challenge',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  WEEKLY PLAY BUTTON
  // ═══════════════════════════════════════════════════════════════

  Widget _buildWeeklyPlayButton() {
    if (_weeklyHasCompleted) {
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
                  'Completed — come back next week!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF4CAF50),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return AnimatedButton(
      onPressed: _playWeeklyChallenge,
      gradient: _weeklyHasAttempted ? null : AppColors.primaryGradient,
      backgroundColor: _weeklyHasAttempted ? AppColors.surfaceLight : null,
      child: Center(
        child: Text(
          _weeklyHasAttempted ? 'Try Again' : 'Play This Week\'s Challenge',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  DAILY LEADERBOARD
  // ═══════════════════════════════════════════════════════════════

  Widget _buildDailyLeaderboard() {
    if (_dailyLeaderboard.isEmpty) {
      return _buildEmptyLeaderboard('Complete a daily challenge to get on the board!');
    }

    return Column(
      children: List.generate(_dailyLeaderboard.length, (index) {
        final entry = _dailyLeaderboard[index];
        final rank = index + 1;
        final isToday = entry.date == _todayFormatted;

        return _buildLeaderboardTile(
          rank: rank,
          label: entry.date,
          score: entry.score,
          isHighlighted: isToday,
          highlightLabel: 'TODAY',
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  WEEKLY LEADERBOARD
  // ═══════════════════════════════════════════════════════════════

  Widget _buildWeeklyLeaderboard() {
    if (_weeklyLeaderboard.isEmpty) {
      return _buildEmptyLeaderboard('Complete a weekly challenge to get on the board!');
    }

    final thisWeekKey =
        '${_today.year}-W${weekNumber(_today).toString().padLeft(2, '0')}';

    return Column(
      children: List.generate(_weeklyLeaderboard.length, (index) {
        final entry = _weeklyLeaderboard[index];
        final rank = index + 1;
        final isThisWeek = entry.week == thisWeekKey;

        return _buildLeaderboardTile(
          rank: rank,
          label: entry.week,
          score: entry.score,
          isHighlighted: isThisWeek,
          highlightLabel: 'THIS WEEK',
        );
      }),
    );
  }

  Widget _buildEmptyLeaderboard(String message) {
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
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.textTertiary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardTile({
    required int rank,
    required String label,
    required int score,
    required bool isHighlighted,
    required String highlightLabel,
  }) {
    final rankColor = switch (rank) {
      1 => const Color(0xFFFFD700), // Gold
      2 => const Color(0xFFC0C0C0), // Silver
      3 => const Color(0xFFCD7F32), // Bronze
      _ => AppColors.textTertiary,
    };

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderColor: isHighlighted ? AppColors.primary.withAlpha(120) : null,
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
                      label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isHighlighted
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isHighlighted) ...[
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
                          highlightLabel,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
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
            '$score',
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
