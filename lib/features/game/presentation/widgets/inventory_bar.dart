import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';
import '../../domain/entities/power_up.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';

class InventoryBar extends StatelessWidget {
  const InventoryBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      buildWhen: (prev, curr) =>
          prev.player.powerUps != curr.player.powerUps ||
          prev.targetingPowerUp != curr.targetingPowerUp,
      builder: (context, state) {
        final slots = state.player.powerUps;
        final isPremium = context.select<SubscriptionBloc, bool>(
          (bloc) => bloc.state.maybeWhen(
            loaded: (status, _) => status.isPremium,
            orElse: () => false,
          ),
        );
        final maxSlots = isPremium ? 4 : 3;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.surface.withValues(alpha: 0.92),
                  AppColors.background.withValues(alpha: 0.96),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.12),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(maxSlots, (index) {
                    final hasPowerUp = index < slots.length;
                    final isTargetingThis = state.targetingSlotIndex == index;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: hasPowerUp
                              ? () {
                                  HapticFeedback.selectionClick();
                                  context.read<GameBloc>().add(
                                    ActivatePowerUp(slotIndex: index),
                                  );
                                }
                              : null,
                          onLongPress: hasPowerUp
                              ? () {
                                  HapticFeedback.mediumImpact();
                                  _showPowerUpInfo(
                                    context,
                                    slots[index].type,
                                  );
                                }
                              : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: hasPowerUp
                                  ? _powerUpColor(
                                      slots[index].type,
                                    ).withValues(alpha: 0.12)
                                  : Colors.white.withValues(alpha: 0.04),
                              border: Border.all(
                                color: isTargetingThis
                                    ? Colors.white
                                    : hasPowerUp
                                    ? _powerUpColor(
                                        slots[index].type,
                                      ).withValues(alpha: 0.5)
                                    : Colors.white.withValues(alpha: 0.06),
                                width: isTargetingThis ? 2 : 1,
                              ),
                              boxShadow: isTargetingThis
                                  ? [
                                      BoxShadow(
                                        color: _powerUpColor(
                                          slots[index].type,
                                        ).withValues(alpha: 0.4),
                                        blurRadius: 16,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : hasPowerUp
                                  ? [
                                      BoxShadow(
                                        color: _powerUpColor(
                                          slots[index].type,
                                        ).withValues(alpha: 0.2),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: hasPowerUp
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _powerUpColor(
                                            slots[index].type,
                                          ).withValues(alpha: 0.2),
                                        ),
                                        child: Icon(
                                          _powerUpIcon(slots[index].type),
                                          size: 18,
                                          color: _powerUpColor(
                                            slots[index].type,
                                          ),
                                          shadows: [
                                            Shadow(
                                              color: _powerUpColor(
                                                slots[index].type,
                                              ).withValues(alpha: 0.6),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _powerUpLabel(slots[index].type),
                                        style: TextStyle(
                                          color: _powerUpColor(
                                            slots[index].type,
                                          ).withValues(alpha: 0.95),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.08,
                                            ),
                                            width: 1.5,
                                            strokeAlign:
                                                BorderSide.strokeAlignInside,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add_rounded,
                                          size: 14,
                                          color: Colors.white.withValues(
                                            alpha: 0.15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
          ),
        );
      },
    );
  }

  static void _showPowerUpInfo(BuildContext context, PowerUpType type) {
    final name = _powerUpName(type);
    final description = _powerUpDescription(type);
    final color = _powerUpColor(type);
    final icon = _powerUpIcon(type);

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 48),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.15),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Icon(icon, size: 26, color: color),
              ),
              const SizedBox(height: 14),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _powerUpUsage(type),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _powerUpName(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => 'Scanner',
      PowerUpType.shield => 'Shield',
      PowerUpType.medkit => 'Medkit',
      PowerUpType.magnet => 'Magnet',
      PowerUpType.doubleScore => 'Double Score',
    };
  }

  static String _powerUpDescription(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => 'Reveals a 3\u00d73 area around the target cell and auto-flags any mines found.',
      PowerUpType.shield => 'Blocks the next mine hit, saving you a heart.',
      PowerUpType.medkit => 'Restores 1 heart (up to max).',
      PowerUpType.magnet => 'Highlights cells with loot in a 7\u00d77 area with a golden shimmer.',
      PowerUpType.doubleScore => 'Doubles your score for the next 15 cell reveals.',
    };
  }

  static String _powerUpUsage(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => 'Tap to activate, then tap a cell to scan',
      PowerUpType.shield => 'Tap to activate instantly',
      PowerUpType.medkit => 'Tap to heal instantly',
      PowerUpType.magnet => 'Tap to activate, then tap a cell to scan',
      PowerUpType.doubleScore => 'Tap to activate instantly',
    };
  }

  static IconData _powerUpIcon(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => Icons.radar_rounded,
      PowerUpType.shield => Icons.shield_rounded,
      PowerUpType.medkit => Icons.favorite_rounded,
      PowerUpType.magnet => Icons.attractions_rounded,
      PowerUpType.doubleScore => Icons.star_rounded,
    };
  }

  static String _powerUpLabel(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => 'SCAN',
      PowerUpType.shield => 'SHLD',
      PowerUpType.medkit => 'HEAL',
      PowerUpType.magnet => 'MAG',
      PowerUpType.doubleScore => '\u00d72',
    };
  }

  static Color _powerUpColor(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => const Color(0xFF00E5FF),
      PowerUpType.shield => const Color(0xFF448AFF),
      PowerUpType.medkit => const Color(0xFF69F0AE),
      PowerUpType.magnet => const Color(0xFFE040FB),
      PowerUpType.doubleScore => const Color(0xFFFFD740),
    };
  }
}
