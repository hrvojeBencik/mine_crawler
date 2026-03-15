import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cell.dart';

class LootPopup extends StatefulWidget {
  final LootType loot;
  final VoidCallback onDismiss;
  final int coinAmount;

  const LootPopup({
    super.key,
    required this.loot,
    required this.onDismiss,
    this.coinAmount = 0,
  });

  @override
  State<LootPopup> createState() => _LootPopupState();
}

class _LootPopupState extends State<LootPopup> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _particleController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _bounceAnim;

  // Dismiss animation
  bool _isDismissing = false;
  late AnimationController _dismissController;
  late Animation<double> _flyUpAnim;
  late Animation<double> _shrinkAnim;

  // Particles
  late List<_LootParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = Tween(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _fadeAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    _bounceAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.6, curve: Curves.bounceOut),
      ),
    );

    // Dismiss fly-to-inventory animation
    _dismissController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flyUpAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _dismissController, curve: Curves.easeInBack),
    );
    _shrinkAnim = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _dismissController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _dismissController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onDismiss();
      }
    });

    // Particle system
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _particles = List.generate(12, (_) => _LootParticle(_random));

    _controller.forward();
    _particleController.forward();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    _dismissController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_isDismissing) return;
    setState(() => _isDismissing = true);
    HapticFeedback.lightImpact();
    _dismissController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _controller,
        _dismissController,
        _particleController,
      ]),
      builder: (context, _) {
        // During dismiss: fly toward bottom (inventory bar)
        final dismissOffset = _isDismissing
            ? Offset(0, screenSize.height * 0.3 * _flyUpAnim.value)
            : Offset.zero;
        final dismissScale = _isDismissing ? _shrinkAnim.value : 1.0;
        final bgOpacity = _isDismissing
            ? (1.0 - _flyUpAnim.value) * 0.55
            : 0.55 * _fadeAnim.value;

        return GestureDetector(
          onTap: _dismiss,
          child: Container(
            color: Colors.black.withValues(alpha: bgOpacity),
            child: Stack(
              children: [
                // Particles (behind the card)
                ...List.generate(_particles.length, (i) {
                  final p = _particles[i];
                  final t = _particleController.value;
                  final pOpacity = (1.0 - t) * 0.8 * _fadeAnim.value;
                  if (pOpacity <= 0 || _isDismissing) {
                    return const SizedBox.shrink();
                  }

                  final cx = screenSize.width / 2;
                  final cy = screenSize.height / 2;
                  final dx = cos(p.angle) * p.distance * t;
                  final dy = sin(p.angle) * p.distance * t;

                  return Positioned(
                    left: cx + dx - p.size / 2,
                    top: cy + dy - p.size / 2,
                    child: Opacity(
                      opacity: pOpacity.clamp(0.0, 1.0),
                      child: Container(
                        width: p.size,
                        height: p.size,
                        decoration: BoxDecoration(
                          color: _lootColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _lootColor.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                // Main popup
                Center(
                  child: Transform.translate(
                    offset: dismissOffset,
                    child: Transform.scale(
                      scale: _scaleAnim.value * dismissScale,
                      child: Opacity(
                        opacity:
                            (_fadeAnim.value * (dismissScale.clamp(0.3, 1.0)))
                                .clamp(0.0, 1.0),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 48),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _lootColor.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _lootColor.withValues(alpha: 0.15),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Animated icon with glow ring
                              Transform.scale(
                                scale: 1.0 + _bounceAnim.value * 0.1,
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: _lootColor.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _lootColor.withValues(alpha: 0.3),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _lootColor.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 20,
                                        spreadRadius: 3,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _lootIcon,
                                    size: 30,
                                    color: _lootColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _lootName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _lootDescription,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary.withValues(
                                    alpha: 0.9,
                                  ),
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _lootColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  widget.loot == LootType.scoreGem
                                      ? '+100 Score!'
                                      : widget.loot == LootType.coins
                                          ? '+${widget.coinAmount} Coins!'
                                          : 'Added to inventory',
                                  style: TextStyle(
                                    color: _lootColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: _dismiss,
                                  style: TextButton.styleFrom(
                                    backgroundColor: _lootColor.withValues(
                                      alpha: 0.12,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: _lootColor.withValues(
                                          alpha: 0.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'Tap to collect',
                                    style: TextStyle(
                                      color: _lootColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String get _lootName => switch (widget.loot) {
    LootType.scanner => 'Scanner',
    LootType.shield => 'Shield',
    LootType.medkit => 'Medkit',
    LootType.magnet => 'Magnet',
    LootType.doubleScore => 'Double Score',
    LootType.scoreGem => 'Score Gem',
    LootType.coins => 'Coins',
  };

  String get _lootDescription => switch (widget.loot) {
    LootType.scanner => 'Reveals a 3\u00d73 area and auto-flags mines',
    LootType.shield => 'Blocks the next mine hit',
    LootType.medkit => 'Restores 1 heart',
    LootType.magnet => 'Shows loot shimmer in a 7\u00d77 area',
    LootType.doubleScore => 'Doubles score for 15 reveals',
    LootType.scoreGem => 'Instant score bonus!',
    LootType.coins => 'Coins to spend in the shop!',
  };

  IconData get _lootIcon => switch (widget.loot) {
    LootType.scanner => Icons.radar_rounded,
    LootType.shield => Icons.shield_rounded,
    LootType.medkit => Icons.favorite_rounded,
    LootType.magnet => Icons.attractions_rounded,
    LootType.doubleScore => Icons.star_rounded,
    LootType.scoreGem => Icons.diamond_rounded,
    LootType.coins => Icons.monetization_on_rounded,
  };

  Color get _lootColor => switch (widget.loot) {
    LootType.scanner => const Color(0xFF00E5FF),
    LootType.shield => const Color(0xFF448AFF),
    LootType.medkit => const Color(0xFF69F0AE),
    LootType.magnet => const Color(0xFFE040FB),
    LootType.doubleScore => const Color(0xFFFFD740),
    LootType.scoreGem => const Color(0xFFFFAB00),
    LootType.coins => const Color(0xFFFFD700),
  };
}

class _LootParticle {
  final double angle;
  final double distance;
  final double size;

  _LootParticle(Random random)
    : angle = random.nextDouble() * 2 * pi,
      distance = 60 + random.nextDouble() * 120,
      size = 2 + random.nextDouble() * 3;
}
