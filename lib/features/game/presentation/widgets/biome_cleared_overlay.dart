import 'dart:math';

import 'package:flutter/material.dart';
import '../../domain/entities/biome_config.dart';

class BiomeClearedOverlay extends StatefulWidget {
  final int zone;
  final int cellsCleared;
  final int minesFound;
  final int timeSeconds;

  const BiomeClearedOverlay({
    super.key,
    required this.zone,
    this.cellsCleared = 0,
    this.minesFound = 0,
    this.timeSeconds = 0,
  });

  @override
  State<BiomeClearedOverlay> createState() => _BiomeClearedOverlayState();
}

class _BiomeClearedOverlayState extends State<BiomeClearedOverlay>
    with TickerProviderStateMixin {
  static const _flavorText = <int, String>{
    2: 'The Dustlands yield to your persistence.',
    3: 'The crystals no longer hold their secrets.',
    4: 'You walked through fire and came out whole.',
    5: 'The darkness blinked first.',
    6: 'Few reach this depth. Fewer leave it behind.',
  };

  static String _getFlavorText(int zone) {
    return _flavorText[zone] ?? 'Biome $zone cleared. The map expands.';
  }

  static String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  late AnimationController _mainController;
  late AnimationController _particleController;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeOut;
  late Animation<double> _checkAnim;

  late List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeIn = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );
    _scaleAnim = Tween(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );
    _checkAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.15, 0.45, curve: Curves.easeOutBack),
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
      duration: const Duration(milliseconds: 1800),
    );

    _particles = List.generate(30, (_) => _ConfettiParticle(_random));

    _mainController.forward();
    _particleController.forward();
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
              // Background dim
              Positioned.fill(
                child: Opacity(
                  opacity: opacity * 0.5,
                  child: Container(color: Colors.black),
                ),
              ),

              // Confetti particles
              ...List.generate(_particles.length, (i) {
                final p = _particles[i];
                final t = _particleController.value;
                final pOpacity = opacity * (1.0 - t * 0.7);
                if (pOpacity <= 0) return const SizedBox.shrink();

                final cx = screenSize.width / 2;
                final cy = screenSize.height / 2 - 40;
                final dx = cos(p.angle) * p.distance * t;
                final dy = sin(p.angle) * p.distance * t +
                    p.gravity * t * t * 100;

                return Positioned(
                  left: cx + dx - p.size / 2,
                  top: cy + dy - p.size / 2,
                  child: Opacity(
                    opacity: pOpacity.clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: t * p.spin,
                      child: Container(
                        width: p.size,
                        height: p.size * 0.6,
                        decoration: BoxDecoration(
                          color: p.color,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Center content
              Positioned.fill(
                child: Opacity(
                  opacity: opacity,
                  child: Center(
                    child: Transform.scale(
                      scale: _scaleAnim.value,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: biome.primaryColor.withValues(alpha: 0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: biome.primaryColor.withValues(alpha: 0.25),
                              blurRadius: 40,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Animated checkmark circle
                            Transform.scale(
                              scale: _checkAnim.value,
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: biome.primaryColor
                                      .withValues(alpha: 0.15),
                                  border: Border.all(
                                    color: biome.primaryColor
                                        .withValues(alpha: 0.7),
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: biome.primaryColor
                                          .withValues(alpha: 0.35),
                                      blurRadius: 20,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 34,
                                  color: biome.primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // "CLEARED" label
                            Text(
                              'CLEARED',
                              style: TextStyle(
                                color: biome.primaryColor
                                    .withValues(alpha: 0.9),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 6,
                                shadows: [
                                  Shadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.8),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Biome name
                            Text(
                              biome.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.9),
                                    blurRadius: 4,
                                  ),
                                  Shadow(
                                    color: biome.primaryColor
                                        .withValues(alpha: 0.5),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                            ),
                            // ── Phase 3: Flavor text ──
                            const SizedBox(height: 8),
                            Text(
                              _getFlavorText(widget.zone),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            // ── Phase 3: Stats row ──
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                              children: [
                                _StatChip(
                                  icon: Icons.grid_view_rounded,
                                  value: '${widget.cellsCleared}',
                                  label: 'Cells',
                                  color: biome.primaryColor,
                                ),
                                _StatChip(
                                  icon: Icons.dangerous_rounded,
                                  value: '${widget.minesFound}',
                                  label: 'Mines',
                                  color: biome.primaryColor,
                                ),
                                _StatChip(
                                  icon: Icons.timer_rounded,
                                  value: _formatTime(widget.timeSeconds),
                                  label: 'Time',
                                  color: biome.primaryColor,
                                ),
                              ],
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

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color.withValues(alpha: 0.8)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _ConfettiParticle {
  final double angle;
  final double distance;
  final double size;
  final double gravity;
  final double spin;
  final Color color;

  static const _confettiColors = [
    Color(0xFFFF5252),
    Color(0xFFFFD740),
    Color(0xFF69F0AE),
    Color(0xFF40C4FF),
    Color(0xFFE040FB),
    Color(0xFFFF6E40),
  ];

  _ConfettiParticle(Random random)
      : angle = random.nextDouble() * 2 * pi,
        distance = 60 + random.nextDouble() * 160,
        size = 4 + random.nextDouble() * 6,
        gravity = 0.3 + random.nextDouble() * 0.7,
        spin = (random.nextDouble() - 0.5) * 12,
        color = _confettiColors[random.nextInt(_confettiColors.length)];
}
