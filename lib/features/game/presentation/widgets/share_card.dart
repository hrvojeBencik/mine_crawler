import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../../daily_challenge/domain/daily_challenge_share.dart';
import '../../../daily_challenge/domain/weekly_challenge_pool.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/run_summary.dart';

/// Off-screen widget rendered as a PNG for social media sharing.
///
/// 1080x1080 (1:1 square) with rounded corners.
class ShareCard extends StatelessWidget {
  final RunSummary summary;
  final DailyChallengeGoal? dailyChallengeGoal;
  final int dailyStreak;

  const ShareCard({
    super.key,
    required this.summary,
    this.dailyChallengeGoal,
    this.dailyStreak = 0,
  });

  static const double cardSize = 1080;
  static const double _r = 48;

  bool get _isDailyChallenge =>
      summary.isDailyChallenge && dailyChallengeGoal != null;

  bool get _isWeeklyChallenge =>
      summary.isWeeklyChallenge && dailyChallengeGoal != null;

  bool get _isChallengeMode => _isDailyChallenge || _isWeeklyChallenge;

  @override
  Widget build(BuildContext context) {
    final biome = BiomeConfig.forZone(summary.deepestZone);
    final accentColor =
        _isChallengeMode ? dailyChallengeGoal!.type.color : biome.primaryColor;

    return SizedBox(
      width: cardSize,
      height: cardSize,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_r),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0D1228),
                Color.lerp(const Color(0xFF101830), accentColor, 0.12)!,
                const Color(0xFF080C1A),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Radial glow
              Positioned(
                top: 120,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 750,
                    height: 750,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accentColor.withAlpha(30),
                          accentColor.withAlpha(8),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Dot grid texture
              Positioned.fill(
                child: CustomPaint(painter: _GridPatternPainter()),
              ),
              // Border glow
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_r),
                    border: Border.all(
                      color: accentColor.withAlpha(18),
                      width: 2,
                    ),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(44, 40, 44, 36),
                child: Column(
                  children: [
                    _buildHeader(biome),
                    const SizedBox(height: 6),
                    _buildDivider(accentColor),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _isChallengeMode
                            ? _buildDailyChallengeCenter()
                            : _buildScoreCenter(biome),
                      ),
                    ),
                    _buildStatsRow(biome),
                    const SizedBox(height: 14),
                    _buildFooterRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────── Header ─────────

  Widget _buildHeader(BiomeConfig biome) {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withAlpha(22),
            border: Border.all(color: AppColors.primary.withAlpha(55), width: 1.5),
          ),
          child: const Icon(
            Icons.bug_report_rounded,
            color: AppColors.primary,
            size: 30,
          ),
        ),
        const SizedBox(width: 16),
        const Text(
          'MINE CRAWLER',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 42,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
            decoration: TextDecoration.none,
          ),
        ),
        const Spacer(),
        if (_isDailyChallenge)
          _buildBadge(
            'DAILY #${DailyChallengeShare.dayNumber(summary.timestamp)}',
            dailyChallengeGoal!.type.color,
          )
        else if (_isWeeklyChallenge)
          _buildBadge(
            'WEEKLY ${weekLabel(summary.timestamp)}',
            dailyChallengeGoal!.type.color,
          )
        else
          _buildBadge(
            biome.name.toUpperCase(),
            biome.primaryColor,
            icon: biome.icon,
          ),
      ],
    );
  }

  Widget _buildBadge(String text, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withAlpha(45), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 10),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(Color color) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, color.withAlpha(45)],
              ),
            ),
          ),
        ),
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withAlpha(70),
          ),
        ),
        Expanded(
          child: Container(
            height: 1.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withAlpha(45), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ───────── Score center ─────────

  Widget _buildScoreCenter(BiomeConfig biome) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (summary.isNewBest)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.secondary.withAlpha(15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.secondary.withAlpha(40)),
              ),
              child: Text(
                'NEW PERSONAL BEST',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 5,
                  decoration: TextDecoration.none,
                  shadows: [
                    Shadow(
                      color: AppColors.secondary.withAlpha(80),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formatScore(summary.finalScore),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 220,
              fontWeight: FontWeight.w900,
              height: 1.0,
              decoration: TextDecoration.none,
              shadows: [
                Shadow(
                  color: biome.primaryColor.withAlpha(60),
                  blurRadius: 56,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'SCORE',
          style: TextStyle(
            color: AppColors.textSecondary.withAlpha(140),
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: 12,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  // ───────── Daily challenge center ─────────

  Widget _buildDailyChallengeCenter() {
    final goal = dailyChallengeGoal!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          goal.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 58,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.none,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          decoration: BoxDecoration(
            color: goal.type.color.withAlpha(20),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: goal.type.color.withAlpha(40), width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(goal.type.icon, color: goal.type.color, size: 30),
              const SizedBox(width: 12),
              Text(
                goal.goalLabel,
                style: TextStyle(
                  color: goal.type.color,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        if (summary.isCompleted) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.primary.withAlpha(50), width: 1.5),
            ),
            child: Text(
              'COMPLETE',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
                decoration: TextDecoration.none,
                shadows: [
                  Shadow(
                    color: AppColors.primary.withAlpha(60),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _formatScore(summary.finalScore),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 150,
              fontWeight: FontWeight.w900,
              height: 1.0,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'SCORE',
          style: TextStyle(
            color: AppColors.textSecondary.withAlpha(140),
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: 10,
            decoration: TextDecoration.none,
          ),
        ),
        if (dailyStreak > 1) ...[
          const SizedBox(height: 16),
          _buildPill(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.secondary,
            text: '$dailyStreak DAY STREAK',
          ),
        ],
      ],
    );
  }

  // ───────── Stats row ─────────

  Widget _buildStatsRow(BiomeConfig biome) {
    final minutes = summary.runDuration.inMinutes;
    final seconds = summary.runDuration.inSeconds % 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(6),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withAlpha(12), width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatCell(
              icon: Icons.grid_on_rounded,
              iconColor: const Color(0xFF42A5F5),
              value: '${summary.cellsRevealed}',
              label: 'CELLS',
            ),
          ),
          _statDivider(),
          Expanded(
            child: _StatCell(
              icon: Icons.local_fire_department_rounded,
              iconColor: AppColors.warning,
              value: '${summary.longestStreak}',
              label: 'STREAK',
              valueColor: AppColors.warning,
            ),
          ),
          _statDivider(),
          Expanded(
            child: _StatCell(
              icon: Icons.explore_rounded,
              iconColor: biome.primaryColor,
              value: biome.name,
              label: 'ZONE',
              valueColor: biome.primaryColor,
            ),
          ),
          _statDivider(),
          Expanded(
            child: _StatCell(
              icon: Icons.timer_rounded,
              iconColor: const Color(0xFF80CBC4),
              value: '${minutes}m ${seconds}s',
              label: 'TIME',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1.5,
      height: 64,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      color: Colors.white.withAlpha(10),
    );
  }

  // ───────── Footer row ─────────

  Widget _buildFooterRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (summary.coinsEarned > 0) ...[
          _buildPill(
            icon: Icons.monetization_on_rounded,
            color: const Color(0xFFFFD700),
            text: '+${summary.coinsEarned}',
          ),
          const SizedBox(width: 14),
        ],
        if (summary.lootCollected > 0) ...[
          _buildPill(
            icon: Icons.inventory_2_rounded,
            color: const Color(0xFF80CBC4),
            text: '${summary.lootCollected} loot',
          ),
        ],
        const Spacer(),
        Text(
          'How deep can you crawl?',
          style: TextStyle(
            color: AppColors.textTertiary.withAlpha(140),
            fontSize: 26,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }

  // ───────── Shared ─────────

  Widget _buildPill({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(14),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withAlpha(32), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int score) {
    if (score >= 100000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    final str = score.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
      buf.write(str[i]);
    }
    return buf.toString();
  }
}

// ───────── Stat cell ─────────

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor.withAlpha(180), size: 36),
        const SizedBox(height: 10),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 38,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.none,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textTertiary.withAlpha(180),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }
}

// ───────── Background texture ─────────

class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withAlpha(5)
      ..strokeCap = StrokeCap.round;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
