import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/streak_reward.dart';

class StreakRewardPopup extends StatefulWidget {
  final StreakReward reward;
  final VoidCallback onClaim;

  const StreakRewardPopup({
    super.key,
    required this.reward,
    required this.onClaim,
  });

  @override
  State<StreakRewardPopup> createState() => _StreakRewardPopupState();
}

class _StreakRewardPopupState extends State<StreakRewardPopup>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  late AnimationController _particleController;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();

    // Entry animation — matches LootPopup pattern
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    // Confetti particles
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _particles = _generateParticles(24);

    _entryController.forward();
    _particleController.forward();
    HapticFeedback.mediumImpact();
  }

  List<_Particle> _generateParticles(int count) {
    final rng = Random();
    final rewardColor = widget.reward.color;
    final palette = [
      rewardColor,
      rewardColor.withValues(alpha: 0.7),
      AppColors.secondary,
      AppColors.primary,
      Colors.white,
    ];
    return List.generate(count, (_) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 60.0 + rng.nextDouble() * 120.0;
      return _Particle(
        dx: cos(angle) * speed,
        dy: sin(angle) * speed,
        size: 4.0 + rng.nextDouble() * 4.0,
        color: palette[rng.nextInt(palette.length)],
      );
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rewardColor = widget.reward.color;

    return AnimatedBuilder(
      animation: Listenable.merge([_entryController, _particleController]),
      builder: (context, _) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {}, // absorb background taps
          child: Container(
            color: Colors.black.withValues(alpha: 0.55 * _fadeAnim.value),
            child: Center(
              child: Transform.scale(
                scale: _scaleAnim.value,
                child: Opacity(
                  opacity: _fadeAnim.value,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Confetti particles
                      if (_particleController.isAnimating)
                        ..._particles.map((p) {
                          final t = _particleController.value;
                          final opacity = (1.0 - t).clamp(0.0, 1.0);
                          final dx = p.dx * t;
                          final dy = p.dy * t;
                          return Transform.translate(
                            offset: Offset(dx, dy),
                            child: Opacity(
                              opacity: opacity,
                              child: Container(
                                width: p.size,
                                height: p.size,
                                decoration: BoxDecoration(
                                  color: p.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }),

                      // Card
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 48),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: rewardColor.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: rewardColor.withValues(alpha: 0.15),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Streak milestone label
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: rewardColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${widget.reward.requiredDays}-Day Streak!',
                                style: TextStyle(
                                  color: rewardColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Icon with glow ring
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: rewardColor.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: rewardColor.withValues(alpha: 0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: rewardColor.withValues(alpha: 0.2),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.reward.icon,
                                size: 34,
                                color: rewardColor,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Title
                            Text(
                              widget.reward.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Description
                            Text(
                              widget.reward.description,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.9,
                                ),
                                fontSize: 14,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Claim button
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  widget.onClaim();
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: rewardColor.withValues(
                                    alpha: 0.15,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: rewardColor.withValues(alpha: 0.3),
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Claim Reward',
                                  style: TextStyle(
                                    color: rewardColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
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

class _Particle {
  final double dx;
  final double dy;
  final double size;
  final Color color;

  const _Particle({
    required this.dx,
    required this.dy,
    required this.size,
    required this.color,
  });
}
