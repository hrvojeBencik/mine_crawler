import 'dart:math';

import 'package:flutter/material.dart';
import '../../domain/entities/biome_config.dart';

class ZoneTransitionOverlay extends StatefulWidget {
  final int zone;

  const ZoneTransitionOverlay({super.key, required this.zone});

  @override
  State<ZoneTransitionOverlay> createState() => _ZoneTransitionOverlayState();
}

class _ZoneTransitionOverlayState extends State<ZoneTransitionOverlay>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeOut;
  late Animation<double> _flashAnim;
  late Animation<double> _expandAnim;

  late List<_Particle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Initial flash (quick bright burst)
    _flashAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.08, curve: Curves.easeOut),
      ),
    );

    // Expanding ring
    _expandAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    _fadeIn = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.05, 0.25, curve: Curves.easeOut),
      ),
    );
    _scaleAnim = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.05, 0.35, curve: Curves.elasticOut),
      ),
    );
    _fadeOut = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _particles = List.generate(20, (_) => _Particle(_random));

    _mainController.forward();
    _particleController.repeat();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final biome = BiomeConfig.forZone(widget.zone);
    final screenSize = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _particleController]),
      builder: (context, _) {
        final opacity = _fadeIn.value * _fadeOut.value;
        if (opacity <= 0) return const SizedBox.shrink();

        return IgnorePointer(
          child: Stack(
            children: [
              // Flash overlay (quick bright burst at start)
              if (_flashAnim.value > 0 && _fadeOut.value > 0.5)
                Positioned.fill(
                  child: Opacity(
                    opacity: (1.0 - _flashAnim.value) * 0.6,
                    child: Container(color: biome.primaryColor),
                  ),
                ),

              // Main gradient background
              Positioned.fill(
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          biome.primaryColor.withValues(alpha: 0.4),
                          biome.primaryColor.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.6),
                        ],
                        stops: const [0.0, 0.4, 1.0],
                        radius: 1.2,
                      ),
                    ),
                  ),
                ),
              ),

              // Expanding ring
              if (_expandAnim.value > 0)
                Positioned.fill(
                  child: Opacity(
                    opacity: opacity * (1.0 - _expandAnim.value),
                    child: Center(
                      child: Container(
                        width: screenSize.width * 2 * _expandAnim.value,
                        height: screenSize.width * 2 * _expandAnim.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: biome.primaryColor.withValues(alpha: 0.6),
                            width: 3.0 * (1.0 - _expandAnim.value),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Particles
              ...List.generate(_particles.length, (i) {
                final p = _particles[i];
                final t = (_particleController.value + p.delay) % 1.0;
                final pOpacity = opacity * (1.0 - t) * 0.8;
                if (pOpacity <= 0) return const SizedBox.shrink();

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
                        color: biome.primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: biome.primaryColor.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // Center content with dark backdrop for readability
              Positioned.fill(
                child: Opacity(
                  opacity: opacity,
                  child: Center(
                    child: Transform.scale(
                      scale: _scaleAnim.value,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: biome.primaryColor.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                            BoxShadow(
                              color: biome.primaryColor.withValues(alpha: 0.15),
                              blurRadius: 50,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Zone icon with enhanced glow
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: biome.primaryColor.withValues(
                                  alpha: 0.15,
                                ),
                                border: Border.all(
                                  color: biome.primaryColor.withValues(
                                    alpha: 0.6,
                                  ),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: biome.primaryColor.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 30,
                                    spreadRadius: 8,
                                  ),
                                ],
                              ),
                              child: Icon(
                                biome.icon,
                                size: 34,
                                color: biome.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 24),
                            // "ENTERING" label
                            Text(
                              'ENTERING',
                              style: TextStyle(
                                color: biome.primaryColor.withValues(
                                  alpha: 0.9,
                                ),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 6,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.8),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Zone name
                            Text(
                              biome.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.9),
                                    blurRadius: 4,
                                  ),
                                  Shadow(
                                    color: biome.primaryColor.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Zone stats
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: biome.primaryColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 14,
                                    color: biome.primaryColor.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Mines ${(biome.mineDensity * 100).toInt()}%',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 12,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: biome.primaryColor.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Score \u00d7${biome.scoreMultiplier}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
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
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Particle {
  final double angle;
  final double distance;
  final double size;
  final double delay;

  _Particle(Random random)
    : angle = random.nextDouble() * 2 * pi,
      distance = 80 + random.nextDouble() * 200,
      size = 2 + random.nextDouble() * 4,
      delay = random.nextDouble();
}
