import 'dart:async';
import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/constants/store_links.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/share_image_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../daily_challenge/data/datasources/daily_challenge_local_datasource.dart';
import '../../../daily_challenge/data/datasources/weekly_challenge_local_datasource.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../../daily_challenge/domain/daily_challenge_share.dart';
import '../../../daily_challenge/domain/weekly_challenge_pool.dart';
import '../../../achievements/data/datasources/achievements_local_datasource.dart';
import '../../../statistics/data/datasources/statistics_local_datasource.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/friend_challenge.dart';
import '../../domain/entities/run_summary.dart';
import 'share_card.dart';

class RunOverSheet extends StatefulWidget {
  final RunSummary summary;
  final bool canContinue;
  final VoidCallback onContinue;
  final VoidCallback? onDoubleCoins;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const RunOverSheet({
    super.key,
    required this.summary,
    required this.canContinue,
    required this.onContinue,
    this.onDoubleCoins,
    required this.onRetry,
    required this.onHome,
  });

  @override
  State<RunOverSheet> createState() => _RunOverSheetState();
}

class _RunOverSheetState extends State<RunOverSheet>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _slideUp;
  bool _isLoadingAd = false;
  bool _isLoadingDoubleCoinsAd = false;
  bool _coinsDoubled = false;
  bool _otherButtonsEnabled = false;
  Timer? _buttonDelayTimer;

  // Pulse animation for the ad button
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Dev override for summary data
  RunSummary? _devSummaryOverride;
  RunSummary get _summary => _devSummaryOverride ?? widget.summary;

  bool get _showAdButton => widget.canContinue && !_summary.isCompleted;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _slideUp = Tween(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _controller.forward();

    // Pulse glow for the ad button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Delay other buttons by 3 seconds when the ad button is shown
    if (_showAdButton) {
      _buttonDelayTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _otherButtonsEnabled = true);
      });
    } else {
      _otherButtonsEnabled = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _buttonDelayTimer?.cancel();
    super.dispose();
  }

  bool get _isClassicFinite =>
      _summary.classicSize != null &&
      _summary.classicSize != ClassicSize.unlimited;

  String get _motivationalText {
    final s = _summary;

    // Hardcore messages
    if (s.isHardcoreMode) {
      if (s.finalScore > 5000) {
        return 'Legendary hardcore run! Only the elite survive that long.';
      }
      if (s.deepestZone >= 3) {
        return 'Zone ${s.deepestZone} in hardcore? You\'re built different.';
      }
      if (s.cellsRevealed >= 50) {
        return '${s.cellsRevealed} cells with 1 HP — impressive.';
      }
      return 'Hardcore is unforgiving. Every cell counts.';
    }

    // Classic finite board messages
    if (_isClassicFinite) {
      if (s.isCompleted) {
        final config = ClassicConfig.fromSize(s.classicSize!);
        return 'You cleared the ${config.label} board! Try a bigger one?';
      }
      return 'So close! Give it another shot.';
    }

    if (s.isNewBest) return 'New personal best! Can you beat it?';

    final random = Random(s.finalScore);
    final closeMessages = [
      'So close to your best! One more try?',
      'You\'re getting better every run!',
      'That was a solid run. Go again?',
    ];

    if (s.longestStreak >= 20) {
      return 'Incredible ${s.longestStreak}-cell streak! Keep that going next time.';
    }
    if (s.deepestZone >= 4) {
      return 'Zone ${s.deepestZone}! Most crawlers never make it that far.';
    }
    if (s.cellsRevealed >= 100) {
      return '${s.cellsRevealed} cells revealed — you\'re a true explorer.';
    }
    if (s.finalScore > 0) {
      return closeMessages[random.nextInt(closeMessages.length)];
    }

    return 'Every run teaches you something. Try again!';
  }

  String? get _teaserText {
    final s = _summary;

    // 1. Zone proximity
    if (s.cellsToNextZone > 0 && s.cellsToNextZone <= 15) {
      return 'Just ${s.cellsToNextZone} more cells to Zone ${s.nextZone} — you were so close!';
    }

    // 2. Streak record proximity
    try {
      final stats = getIt<StatisticsLocalDataSource>().getStats();
      final streakDiff = stats.longestStreak - s.longestStreak;
      if (streakDiff >= 1 && streakDiff <= 5) {
        return '$streakDiff more cells and you\'d have beaten your best streak!';
      }
    } catch (_) {}

    // 3. Score milestone proximity
    const milestones = [500, 1000, 2500, 5000, 10000, 25000, 50000];
    for (final milestone in milestones) {
      if (s.finalScore < milestone) {
        final diff = milestone - s.finalScore;
        if (diff <= milestone * 0.1) {
          return 'Only $diff points from $milestone — one more run!';
        }
        break;
      }
    }

    // 4. Achievement proximity
    try {
      final achievements = getIt<AchievementsLocalDataSource>().getAchievements();
      for (final a in achievements) {
        if (!a.isUnlocked && a.progressPercentage > 0.75) {
          final percent = (a.progressPercentage * 100).round();
          return '$percent% toward \'${a.title}\' — keep pushing!';
        }
      }
    } catch (_) {}

    // 5. No teaser
    return null;
  }

  Widget _buildChallengeProgress(DailyChallengeGoal goal) {
    final s = _summary;
    final progress = switch (goal.type) {
      DailyChallengeType.revealCells => s.cellsRevealed,
      DailyChallengeType.reachScore => s.finalScore,
      DailyChallengeType.achieveStreak => s.longestStreak,
      DailyChallengeType.reachZone => s.deepestZone,
      DailyChallengeType.correctFlags => s.correctFlags,
    };
    final fraction = (progress / goal.target).clamp(0.0, 1.0);
    final complete = s.isCompleted;
    final color = complete ? const Color(0xFF4CAF50) : goal.type.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(goal.type.icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  goal.goalLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(
                complete ? 'COMPLETE' : goal.formatProgress(progress),
                style: TextStyle(
                  color: complete ? color : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  void _watchAdToContinue() {
    final analytics = getIt<AnalyticsService>();
    setState(() => _isLoadingAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () {
        analytics.logRewardedAdCompleted(reward: 'continue');
        if (mounted) widget.onContinue();
      },
      onFailed: () {
        analytics.logRewardedAdFailed(placement: 'run_over_continue');
        if (mounted) {
          setState(() => _isLoadingAd = false);
          AppToast.info(
            context,
            'Ad not available right now. Try again.',
            icon: Icons.videocam_off_rounded,
          );
        }
      },
    );
  }

  void _watchAdToDoubleCoins() {
    if (_isLoadingDoubleCoinsAd || _coinsDoubled) return;
    final analytics = getIt<AnalyticsService>();
    setState(() => _isLoadingDoubleCoinsAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () {
        analytics.logRewardedAdCompleted(reward: 'double_run_coins');
        if (mounted) {
          setState(() {
            _isLoadingDoubleCoinsAd = false;
            _coinsDoubled = true;
          });
          widget.onDoubleCoins?.call();
        }
      },
      onFailed: () {
        analytics.logRewardedAdFailed(placement: 'run_over_double_coins');
        if (mounted) {
          setState(() => _isLoadingDoubleCoinsAd = false);
          AppToast.info(
            context,
            'Ad not available right now. Try again.',
            icon: Icons.videocam_off_rounded,
          );
        }
      },
    );
  }

  Future<void> _shareRun() async {
    final s = _summary;
    final analytics = getIt<AnalyticsService>();

    // Build share card and try image share first
    DailyChallengeGoal? shareGoal;
    int shareStreak = 0;
    if (s.isDailyChallenge) {
      shareGoal = getTodayChallenge(DateTime.now());
      shareStreak = getIt<DailyChallengeLocalDataSource>().getCurrentStreak();
    } else if (s.isWeeklyChallenge) {
      shareGoal = getThisWeekChallenge(DateTime.now());
      shareStreak = getIt<WeeklyChallengeLocalDataSource>().getCurrentStreak();
    }

    final shareCard = ShareCard(
      summary: s,
      dailyChallengeGoal: shareGoal,
      dailyStreak: shareStreak,
    );

    final shared = await ShareImageService.shareWidget(
      shareCard,
      text: StoreLinks.withLink(_shareLine(s)),
    );

    analytics.logRunShared(
      shareType: s.isDailyChallenge
          ? 'daily'
          : s.isWeeklyChallenge
          ? 'weekly'
          : 'run',
      shareFormat: shared ? 'image' : 'text',
    );

    if (shared) return;

    // Text fallback
    if (s.isDailyChallenge && s.isCompleted) {
      final now = DateTime.now();
      final goal = getTodayChallenge(now);
      final streak = getIt<DailyChallengeLocalDataSource>().getCurrentStreak();
      DailyChallengeShare.share(
        summary: s,
        goal: goal,
        date: now,
        streak: streak,
      );
      return;
    }

    final biome = BiomeConfig.forZone(s.deepestZone);
    final minutes = s.runDuration.inMinutes;
    final seconds = s.runDuration.inSeconds % 60;

    final text = StringBuffer()
      ..writeln('Mine Crawler${s.isHardcoreMode ? ' [HARDCORE]' : ''}')
      ..writeln('Score: ${s.finalScore}')
      ..writeln('Deepest: ${biome.name}')
      ..writeln('Streak: ${s.longestStreak}')
      ..writeln('Cells: ${s.cellsRevealed}')
      ..writeln('Time: ${minutes}m ${seconds}s')
      ..writeln()
      ..writeln('How deep can you crawl?');

    Share.share(StoreLinks.withLink(text.toString()), subject: 'Mine Crawler');
  }

  /// The one line of text sent along with the share picture.
  static String _shareLine(RunSummary s) {
    if (s.isDailyChallenge) return 'My Mine Crawler daily challenge. Can you beat it?';
    if (s.isWeeklyChallenge) return 'My Mine Crawler weekly challenge. Can you beat it?';
    return 'I scored ${s.finalScore} in Mine Crawler. How deep can you crawl?';
  }

  void _showDevSummaryEditor(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DevSummaryEditor(
        summary: _summary,
        onApply: (updated) {
          setState(() => _devSummaryOverride = updated);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final biome = BiomeConfig.forZone(_summary.deepestZone);
    final minutes = _summary.runDuration.inMinutes;
    final seconds = _summary.runDuration.inSeconds % 60;
    final isPremium = context.select<SubscriptionBloc, bool>(
      (bloc) => bloc.state.maybeWhen(
        loaded: (status, _) => status.isPremium,
        orElse: () => false,
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Opacity(
          opacity: _fadeIn.value,
          child: Container(
            color: Colors.black.withValues(alpha: 0.8),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Transform.translate(
                  offset: Offset(0, _slideUp.value),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icon
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: _summary.isCompleted
                                      ? AppColors.primary.withValues(alpha: 0.15)
                                      : AppColors.error.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _summary.isCompleted
                                      ? Icons.emoji_events_rounded
                                      : Icons.dangerous_rounded,
                                  size: 30,
                                  color: _summary.isCompleted
                                      ? AppColors.primary
                                      : AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    _summary.isCompleted
                                        ? (_isClassicFinite
                                            ? 'BOARD CLEARED!'
                                            : 'CHALLENGE COMPLETE!')
                                        : 'RUN OVER',
                                    style: TextStyle(
                                      color: _summary.isCompleted
                                          ? AppColors.primary
                                          : Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (kDebugMode)
                                    Positioned(
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () => _showDevSummaryEditor(context),
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.8),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.orange),
                                          ),
                                          child: const Icon(Icons.edit, size: 16, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (_summary.isHardcoreMode) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD32F2F).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFD32F2F).withValues(alpha: 0.4)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.dangerous_rounded, size: 14, color: const Color(0xFFEF5350)),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'HARDCORE',
                                        style: TextStyle(
                                          color: Color(0xFFEF5350),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (_summary.isNewBest) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'New Best!',
                                    style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  _motivationalText,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary.withValues(alpha: 0.9),
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              if (_teaserText != null) ...[
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    _teaserText!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.secondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                              if (_summary.isDailyChallenge) ...[
                                const SizedBox(height: 12),
                                _buildChallengeProgress(getTodayChallenge(DateTime.now())),
                                if (!_summary.isCompleted) ...[
                                  Builder(builder: (_) {
                                    final streak = getIt<DailyChallengeLocalDataSource>().getCurrentStreak();
                                    if (streak < 3) return const SizedBox.shrink();
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        'Your $streak-day streak depends on this — try again!',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFFF8F00),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ],
                              if (_summary.isWeeklyChallenge) ...[
                                const SizedBox(height: 12),
                                _buildChallengeProgress(getThisWeekChallenge(DateTime.now())),
                              ],
                              const SizedBox(height: 14),
                              _ExpandableStatsCard(
                                initiallyExpanded: !(_summary.isDailyChallenge || _summary.isWeeklyChallenge),
                                child: Column(
                                  children: [
                                    if (_isClassicFinite) ...[
                                      _StatRow(icon: Icons.grid_on, label: 'Board', value: ClassicConfig.fromSize(_summary.classicSize!).subtitle.split('\u00b7').first.trim(), valueColor: AppColors.primary),
                                      _StatRow(icon: Icons.check_box_outlined, label: 'Cells Revealed', value: '${_summary.cellsRevealed}'),
                                      _StatRow(icon: Icons.timer, label: 'Time', value: '${minutes}m ${seconds}s', isLast: true),
                                    ] else ...[
                                      _StatRow(icon: Icons.star, label: 'Final Score', value: '${_summary.finalScore}', valueColor: AppColors.primary),
                                      _StatRow(icon: Icons.grid_on, label: 'Cells Revealed', value: '${_summary.cellsRevealed}'),
                                      _StatRow(icon: Icons.explore, label: 'Deepest Zone', value: '\u2192 ${biome.name}', valueColor: biome.primaryColor),
                                      _StatRow(icon: Icons.local_fire_department, label: 'Longest Streak', value: '${_summary.longestStreak}', valueColor: AppColors.warning),
                                      _StatRow(icon: Icons.inventory_2, label: 'Loot Collected', value: '${_summary.lootCollected}'),
                                      _StatRow(icon: Icons.monetization_on_rounded, label: 'Coins Earned', value: '+${_summary.coinsEarned}', valueColor: const Color(0xFFFFD700)),
                                      _StatRow(icon: Icons.timer, label: 'Run Duration', value: '${minutes}m ${seconds}s', isLast: true),
                                    ],
                                  ],
                                ),
                              ),
                              // Continue via Pro free continue or rewarded ad
                              if (_showAdButton)
                                Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: AnimatedBuilder(
                                    animation: _pulseAnimation,
                                    builder: (context, child) {
                                      final glowAlpha = 0.25 + _pulseAnimation.value * 0.3;
                                      final scaleValue = 1.0 + _pulseAnimation.value * 0.015;
                                      return Transform.scale(
                                        scale: scaleValue,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(14),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.primary.withValues(alpha: glowAlpha),
                                                blurRadius: 16 + _pulseAnimation.value * 8,
                                                spreadRadius: -2,
                                              ),
                                            ],
                                          ),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF43A047), Color(0xFF66BB6A), Color(0xFF43A047)],
                                          ),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(14),
                                            onTap: isPremium
                                                ? widget.onContinue
                                                : (_isLoadingAd ? null : _watchAdToContinue),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  if (!isPremium && _isLoadingAd)
                                                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                                  else
                                                    Icon(
                                                      isPremium
                                                          ? Icons.favorite_rounded
                                                          : Icons.play_circle_filled_rounded,
                                                      color: Colors.white,
                                                      size: 22,
                                                    ),
                                                  const SizedBox(width: 10),
                                                  Text(
                                                    isPremium
                                                        ? 'Continue \u2014 Free (Pro)'
                                                        : (_isLoadingAd ? 'Loading...' : 'Continue \u2014 Watch Ad'),
                                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                                                  ),
                                                  if (!isPremium && !_isLoadingAd) ...[
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withValues(alpha: 0.2),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: const Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [Icon(Icons.videocam_rounded, color: Colors.white, size: 14)],
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              // 2x Coins via Rewarded Ad
                              if (!isPremium &&
                                  !_isClassicFinite &&
                                  _summary.coinsEarned > 0 &&
                                  !_coinsDoubled &&
                                  widget.onDoubleCoins != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: _isLoadingDoubleCoinsAd
                                          ? null
                                          : _watchAdToDoubleCoins,
                                      icon: _isLoadingDoubleCoinsAd
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Color(0xFFFFD700),
                                              ),
                                            )
                                          : const Icon(
                                              Icons.monetization_on_rounded,
                                              size: 18,
                                            ),
                                      label: Text(
                                        _isLoadingDoubleCoinsAd
                                            ? 'Loading...'
                                            : '2x Coins (+${_summary.coinsEarned}) \u2014 Watch Ad',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        side: BorderSide(
                                          color: const Color(0xFFFFD700)
                                              .withValues(alpha: 0.6),
                                        ),
                                        foregroundColor: const Color(0xFFFFD700),
                                      ),
                                    ),
                                  ),
                                ),
                              // Share button
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: AnimatedOpacity(
                                  opacity: _otherButtonsEnabled ? 1.0 : 0.35,
                                  duration: const Duration(milliseconds: 400),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: _otherButtonsEnabled ? _shareRun : null,
                                      icon: const Icon(Icons.share_rounded, size: 18),
                                      label: Text(
                                        (_summary.isDailyChallenge || _summary.isWeeklyChallenge) && _summary.isCompleted
                                            ? 'Share Challenge Results'
                                            : 'Share Run',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                                        foregroundColor: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Wordle-style Challenge a Friend (same seed)
                              if (!_isClassicFinite &&
                                  !_summary.isDailyChallenge &&
                                  !_summary.isWeeklyChallenge &&
                                  _summary.seed > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: AnimatedOpacity(
                                    opacity: _otherButtonsEnabled ? 1.0 : 0.35,
                                    duration: const Duration(milliseconds: 400),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: _otherButtonsEnabled
                                            ? () {
                                                Share.share(
                                                  FriendChallenge.buildChallengeText(
                                                    _summary,
                                                  ),
                                                  subject:
                                                      'Mine Crawler Challenge',
                                                );
                                                getIt<AnalyticsService>()
                                                    .logRunShared(
                                                  shareType: 'friend_seed',
                                                  shareFormat: 'emoji_text',
                                                );
                                              }
                                            : null,
                                        icon: const Icon(
                                          Icons.sports_esports_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          'Challenge a Friend (Seed #${_summary.seed})',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          side: BorderSide(
                                            color: const Color(0xFFE040FB)
                                                .withValues(alpha: 0.5),
                                          ),
                                          foregroundColor:
                                              const Color(0xFFE040FB),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              // Retry
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: AnimatedOpacity(
                                  opacity: _otherButtonsEnabled ? 1.0 : 0.35,
                                  duration: const Duration(milliseconds: 400),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _otherButtonsEnabled ? widget.onRetry : null,
                                      icon: const Icon(Icons.refresh_rounded, size: 20),
                                      label: const Text('Play Again'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _otherButtonsEnabled ? AppColors.primary : AppColors.surface,
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor: AppColors.surface,
                                        disabledForegroundColor: Colors.white.withValues(alpha: 0.35),
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Home
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: AnimatedOpacity(
                                  opacity: _otherButtonsEnabled ? 1.0 : 0.35,
                                  duration: const Duration(milliseconds: 400),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: _otherButtonsEnabled ? widget.onHome : null,
                                      icon: const Icon(Icons.home_rounded, size: 20),
                                      label: const Text('Home'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        side: const BorderSide(color: AppColors.cardBorder),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (!isPremium)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        context.router.push(const PaywallRoute()),
                                    icon: const Icon(
                                      Icons.workspace_premium_rounded,
                                      size: 16,
                                      color: Color(0xFFFFD700),
                                    ),
                                    label: const Text(
                                      'Remove Ads \u00b7 Go Pro',
                                      style: TextStyle(
                                        color: Color(0xFFFFD700),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableStatsCard extends StatefulWidget {
  final Widget child;
  final bool initiallyExpanded;

  const _ExpandableStatsCard({
    required this.child,
    this.initiallyExpanded = true,
  });

  @override
  State<_ExpandableStatsCard> createState() => _ExpandableStatsCardState();
}

class _ExpandableStatsCardState extends State<_ExpandableStatsCard>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late AnimationController _animController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: _expanded ? 1.0 : 0.0,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _toggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Run Stats',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _expandAnimation,
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class _DevSummaryEditor extends StatefulWidget {
  final RunSummary summary;
  final ValueChanged<RunSummary> onApply;

  const _DevSummaryEditor({required this.summary, required this.onApply});

  @override
  State<_DevSummaryEditor> createState() => _DevSummaryEditorState();
}

class _DevSummaryEditorState extends State<_DevSummaryEditor> {
  late final TextEditingController _scoreCtrl;
  late final TextEditingController _cellsCtrl;
  late final TextEditingController _zoneCtrl;
  late final TextEditingController _streakCtrl;
  late final TextEditingController _lootCtrl;
  late final TextEditingController _coinsCtrl;
  late final TextEditingController _minesCtrl;
  late final TextEditingController _durationCtrl;
  late bool _isNewBest;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    final s = widget.summary;
    _scoreCtrl = TextEditingController(text: '${s.finalScore}');
    _cellsCtrl = TextEditingController(text: '${s.cellsRevealed}');
    _zoneCtrl = TextEditingController(text: '${s.deepestZone}');
    _streakCtrl = TextEditingController(text: '${s.longestStreak}');
    _lootCtrl = TextEditingController(text: '${s.lootCollected}');
    _coinsCtrl = TextEditingController(text: '${s.coinsEarned}');
    _minesCtrl = TextEditingController(text: '${s.minesHit}');
    _durationCtrl = TextEditingController(text: '${s.runDuration.inSeconds}');
    _isNewBest = s.isNewBest;
    _isCompleted = s.isCompleted;
  }

  @override
  void dispose() {
    _scoreCtrl.dispose();
    _cellsCtrl.dispose();
    _zoneCtrl.dispose();
    _streakCtrl.dispose();
    _lootCtrl.dispose();
    _coinsCtrl.dispose();
    _minesCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _apply() {
    final updated = widget.summary.copyWith(
      finalScore: int.tryParse(_scoreCtrl.text) ?? widget.summary.finalScore,
      cellsRevealed:
          int.tryParse(_cellsCtrl.text) ?? widget.summary.cellsRevealed,
      deepestZone: int.tryParse(_zoneCtrl.text) ?? widget.summary.deepestZone,
      longestStreak:
          int.tryParse(_streakCtrl.text) ?? widget.summary.longestStreak,
      lootCollected:
          int.tryParse(_lootCtrl.text) ?? widget.summary.lootCollected,
      coinsEarned: int.tryParse(_coinsCtrl.text) ?? widget.summary.coinsEarned,
      minesHit: int.tryParse(_minesCtrl.text) ?? widget.summary.minesHit,
      runDuration: Duration(
        seconds:
            int.tryParse(_durationCtrl.text) ??
            widget.summary.runDuration.inSeconds,
      ),
      isNewBest: _isNewBest,
      isCompleted: _isCompleted,
    );
    widget.onApply(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'DEV: EDIT SUMMARY',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            _DevField(label: 'Final Score', controller: _scoreCtrl),
            _DevField(label: 'Cells Revealed', controller: _cellsCtrl),
            _DevField(label: 'Deepest Zone', controller: _zoneCtrl),
            _DevField(label: 'Longest Streak', controller: _streakCtrl),
            _DevField(label: 'Loot Collected', controller: _lootCtrl),
            _DevField(label: 'Coins Earned', controller: _coinsCtrl),
            _DevField(label: 'Mines Hit', controller: _minesCtrl),
            _DevField(label: 'Duration (seconds)', controller: _durationCtrl),
            const SizedBox(height: 8),
            Row(
              children: [
                _DevToggle(
                  label: 'New Best',
                  value: _isNewBest,
                  onChanged: (v) => setState(() => _isNewBest = v),
                ),
                const SizedBox(width: 16),
                _DevToggle(
                  label: 'Completed',
                  value: _isCompleted,
                  onChanged: (v) => setState(() => _isCompleted = v),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Apply',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DevField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _DevField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 13,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.orange),
          ),
        ),
      ),
    );
  }
}

class _DevToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DevToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: Colors.orange,
            side: BorderSide(color: Colors.orange.withValues(alpha: 0.5)),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
