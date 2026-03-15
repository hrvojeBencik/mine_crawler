import 'dart:math';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../daily_challenge/data/datasources/daily_challenge_local_datasource.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../../daily_challenge/domain/daily_challenge_share.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/run_summary.dart';

class RunOverSheet extends StatefulWidget {
  final RunSummary summary;
  final bool canContinue;
  final VoidCallback onContinue;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  const RunOverSheet({
    super.key,
    required this.summary,
    required this.canContinue,
    required this.onContinue,
    required this.onRetry,
    required this.onHome,
  });

  @override
  State<RunOverSheet> createState() => _RunOverSheetState();
}

class _RunOverSheetState extends State<RunOverSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _slideUp;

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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isClassicFinite =>
      widget.summary.classicSize != null &&
      widget.summary.classicSize != ClassicSize.unlimited;

  String get _motivationalText {
    final s = widget.summary;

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

  Widget _buildDailyChallengeProgress() {
    final goal = getTodayChallenge(DateTime.now());
    final s = widget.summary;
    final progress = switch (goal.type) {
      DailyChallengeType.revealCells => s.cellsRevealed,
      DailyChallengeType.reachScore => s.finalScore,
      DailyChallengeType.achieveStreak => s.longestStreak,
      DailyChallengeType.reachZone => s.deepestZone,
      DailyChallengeType.correctFlags => 0, // not stored in summary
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

  void _shareRun() {
    final s = widget.summary;

    // Use daily challenge share format if this was a completed daily challenge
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
      ..writeln('Mine Crawler')
      ..writeln('Score: ${s.finalScore}')
      ..writeln('Deepest: ${biome.name}')
      ..writeln('Streak: ${s.longestStreak}')
      ..writeln('Cells: ${s.cellsRevealed}')
      ..writeln('Time: ${minutes}m ${seconds}s')
      ..writeln()
      ..writeln('How deep can you crawl?');

    Share.share(text.toString(), subject: 'Mine Crawler');
  }

  @override
  Widget build(BuildContext context) {
    final biome = BiomeConfig.forZone(widget.summary.deepestZone);
    final minutes = widget.summary.runDuration.inMinutes;
    final seconds = widget.summary.runDuration.inSeconds % 60;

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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon — trophy for completed daily, skull for run over
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: widget.summary.isCompleted
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : AppColors.error.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.summary.isCompleted
                              ? Icons.emoji_events_rounded
                              : Icons.dangerous_rounded,
                          size: 36,
                          color: widget.summary.isCompleted
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.summary.isCompleted
                            ? (_isClassicFinite
                                  ? 'BOARD CLEARED!'
                                  : 'CHALLENGE COMPLETE!')
                            : 'RUN OVER',
                        style: TextStyle(
                          color: widget.summary.isCompleted
                              ? AppColors.primary
                              : Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (widget.summary.isNewBest) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'New Best!',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],

                      // Motivational hook
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          _motivationalText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.9,
                            ),
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            height: 1.3,
                          ),
                        ),
                      ),

                      // Daily challenge goal progress card
                      if (widget.summary.isDailyChallenge) ...[
                        const SizedBox(height: 16),
                        _buildDailyChallengeProgress(),
                      ],

                      const SizedBox(height: 20),
                      // Stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          children: [
                            if (_isClassicFinite) ...[
                              _StatRow(
                                icon: Icons.grid_on,
                                label: 'Board',
                                value: ClassicConfig.fromSize(
                                  widget.summary.classicSize!,
                                ).subtitle.split('\u00b7').first.trim(),
                                valueColor: AppColors.primary,
                              ),
                              _StatRow(
                                icon: Icons.check_box_outlined,
                                label: 'Cells Revealed',
                                value: '${widget.summary.cellsRevealed}',
                              ),
                              _StatRow(
                                icon: Icons.timer,
                                label: 'Time',
                                value: '${minutes}m ${seconds}s',
                                isLast: true,
                              ),
                            ] else ...[
                              _StatRow(
                                icon: Icons.star,
                                label: 'Final Score',
                                value: '${widget.summary.finalScore}',
                                valueColor: AppColors.primary,
                              ),
                              _StatRow(
                                icon: Icons.grid_on,
                                label: 'Cells Revealed',
                                value: '${widget.summary.cellsRevealed}',
                              ),
                              _StatRow(
                                icon: Icons.explore,
                                label: 'Deepest Zone',
                                value: '\u2192 ${biome.name}',
                                valueColor: biome.primaryColor,
                              ),
                              _StatRow(
                                icon: Icons.local_fire_department,
                                label: 'Longest Streak',
                                value: '${widget.summary.longestStreak}',
                                valueColor: AppColors.warning,
                              ),
                              _StatRow(
                                icon: Icons.inventory_2,
                                label: 'Loot Collected',
                                value: '${widget.summary.lootCollected}',
                              ),
                              _StatRow(
                                icon: Icons.monetization_on_rounded,
                                label: 'Coins Earned',
                                value: '+${widget.summary.coinsEarned}',
                                valueColor: const Color(0xFFFFD700),
                              ),
                              _StatRow(
                                icon: Icons.timer,
                                label: 'Run Duration',
                                value: '${minutes}m ${seconds}s',
                                isLast: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Share button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _shareRun,
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: Text(
                            widget.summary.isDailyChallenge &&
                                    widget.summary.isCompleted
                                ? 'Share Challenge Results'
                                : 'Share Run',
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.5),
                            ),
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Continue button (premium — temporarily disabled)
                      // if (canContinue)
                      //   SizedBox(
                      //     width: double.infinity,
                      //     child: ElevatedButton.icon(
                      //       onPressed: onContinue,
                      //       icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      //       label: const Text('Continue \u2014 Watch Ad'),
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: AppColors.primary,
                      //         padding: const EdgeInsets.symmetric(vertical: 14),
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(12),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // if (canContinue) const SizedBox(height: 10),

                      // Retry
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: widget.onRetry,
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          label: const Text('Play Again'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Home
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: widget.onHome,
                          icon: const Icon(Icons.home_rounded, size: 20),
                          label: const Text('Home'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(color: AppColors.cardBorder),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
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
