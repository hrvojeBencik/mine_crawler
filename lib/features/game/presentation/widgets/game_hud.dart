import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../domain/engine/game_engine.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/player_state.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';

class GameHud extends StatelessWidget {
  const GameHud({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      buildWhen: (prev, curr) =>
          prev.player != curr.player ||
          prev.classicSize != curr.classicSize ||
          prev.isDailyChallenge != curr.isDailyChallenge ||
          prev.dailyChallengeGoal != curr.dailyChallengeGoal ||
          prev.isWeeklyChallenge != curr.isWeeklyChallenge ||
          prev.weeklyChallengeGoal != curr.weeklyChallengeGoal ||
          prev.board?.boardRows != curr.board?.boardRows ||
          prev.board?.minesRemoved != curr.board?.minesRemoved ||
          prev.board?.spawnRow != curr.board?.spawnRow ||
          prev.board?.spawnCol != curr.board?.spawnCol ||
          prev.board?.viewportX != curr.board?.viewportX ||
          prev.board?.viewportY != curr.board?.viewportY ||
          prev.board?.zoomLevel != curr.board?.zoomLevel,
      builder: (context, state) {
        final player = state.player;
        final zone = state.board != null
            ? GameEngine.getViewportCenterZone(state.board!)
            : player.deepestZone;
        final biome = BiomeConfig.forZone(zone);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main HUD bar with frosted glass effect
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.7),
                    border: Border(
                      bottom: BorderSide(
                        color: biome.primaryColor.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        // HP Hearts
                        _HpHearts(
                          hp: player.hp,
                          maxHp: player.maxHp,
                          shieldActive: player.shieldActive,
                        ),
                        const SizedBox(width: 8),
                        // Score (flexible to prevent overflow)
                        Flexible(
                          child: Center(
                            child: _ScoreDisplay(
                              score: player.score,
                              doubleActive:
                                  player.doubleScoreRemaining > 0,
                              doubleRemaining:
                                  player.doubleScoreRemaining,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Coins + Streak
                        _RightInfo(
                          coins: player.coinsEarned,
                          streak: player.streak,
                        ),
                        const SizedBox(width: 10),
                        // Pause button
                        GestureDetector(
                          onTap: () => context.read<GameBloc>().add(
                            const PauseGame(),
                          ),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Icon(
                              Icons.pause_rounded,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Mines remaining counter for finite classic boards
            if (state.isFiniteBoard && state.classicConfig != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFF5252).withValues(alpha: 0.5),
                      const Color(0xFFFF5252).withValues(alpha: 0.25),
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.dangerous_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'MINES LEFT: ${(state.classicConfig!.mineCount - (state.board?.minesRemoved ?? 0) - player.flagsPlaced).clamp(0, state.classicConfig!.mineCount)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            // Zone indicator pill — hide for finite classic boards
            if (!state.isFiniteBoard)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      biome.primaryColor.withValues(alpha: 0.7),
                      biome.primaryColor.withValues(alpha: 0.4),
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      biome.icon,
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      biome.name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '\u00d7${biome.scoreMultiplier}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Challenge goal progress (compact pill) — daily or weekly
                    if (_activeChallengeGoal(state) != null) ...[
                      const SizedBox(width: 10),
                      Builder(builder: (_) {
                        final goal = _activeChallengeGoal(state)!;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: goal.type.color.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: goal.type.color.withValues(alpha: 0.4),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                goal.type.icon,
                                size: 10,
                                color: Colors.white.withValues(alpha: 0.95),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                goal.formatProgress(
                                  _goalProgress(state, player),
                                ),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            // Challenge goal banner — daily or weekly
            if (_activeChallengeGoal(state) != null)
              _DailyChallengeGoalBanner(
                goal: _activeChallengeGoal(state)!,
                progress: _goalProgress(state, player),
              ),
          ],
        );
      },
    );
  }

  /// Returns the active challenge goal (daily or weekly), or null.
  static DailyChallengeGoal? _activeChallengeGoal(GameState state) {
    if (state.isDailyChallenge && state.dailyChallengeGoal != null) {
      return state.dailyChallengeGoal;
    }
    if (state.isWeeklyChallenge && state.weeklyChallengeGoal != null) {
      return state.weeklyChallengeGoal;
    }
    return null;
  }

  static int _goalProgress(GameState state, PlayerState player) {
    final goal = _activeChallengeGoal(state);
    if (goal == null) return player.cellsRevealed;
    return switch (goal.type) {
      DailyChallengeType.revealCells => player.cellsRevealed,
      DailyChallengeType.reachScore => player.score,
      DailyChallengeType.achieveStreak => player.longestStreak,
      DailyChallengeType.reachZone => player.deepestZone,
      DailyChallengeType.correctFlags => player.correctFlags,
    };
  }
}

class _HpHearts extends StatelessWidget {
  final int hp;
  final int maxHp;
  final bool shieldActive;

  const _HpHearts({
    required this.hp,
    required this.maxHp,
    required this.shieldActive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < maxHp; i++)
          Padding(
            padding: const EdgeInsets.only(right: 3),
            child: Icon(
              i < hp ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 22,
              color: i < hp
                  ? const Color(0xFFFF5252)
                  : AppColors.textTertiary.withValues(alpha: 0.5),
              shadows: i < hp
                  ? [
                      Shadow(
                        color: const Color(0xFFFF5252).withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          ),
        if (shieldActive) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFF42A5F5).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shield_rounded,
              size: 16,
              color: const Color(0xFF42A5F5),
              shadows: [
                Shadow(
                  color: const Color(0xFF42A5F5).withValues(alpha: 0.4),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ScoreDisplay extends StatelessWidget {
  final int score;
  final bool doubleActive;
  final int doubleRemaining;

  const _ScoreDisplay({
    required this.score,
    required this.doubleActive,
    required this.doubleRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (doubleActive) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Text(
                '\u00d72 ($doubleRemaining)',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          Text(
            _formatScore(score),
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              shadows: [
                Shadow(
                  color: Colors.white.withValues(alpha: 0.15),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 10000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _RightInfo extends StatelessWidget {
  final int coins;
  final int streak;

  const _RightInfo({
    required this.coins,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Coin counter
        if (coins > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.monetization_on_rounded,
                  size: 13,
                  color: const Color(0xFFFFD700),
                ),
                const SizedBox(width: 3),
                Text(
                  '$coins',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        // Streak indicator
        if (streak >= 5) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.warning.withValues(alpha: 0.25),
                  AppColors.warning.withValues(alpha: 0.15),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 13,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 2),
                Text(
                  '$streak',
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DailyChallengeGoalBanner extends StatelessWidget {
  final DailyChallengeGoal goal;
  final int progress;

  const _DailyChallengeGoalBanner({
    required this.goal,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final color = goal.type.color;
    final fraction = (progress / goal.target).clamp(0.0, 1.0);
    final complete = goal.isComplete(progress);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border(
          bottom: BorderSide(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(goal.type.icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  goal.goalLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                complete ? 'DONE!' : goal.formatProgress(progress),
                style: TextStyle(
                  color: complete ? const Color(0xFF4CAF50) : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                complete ? const Color(0xFF4CAF50) : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
