import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/game_state.dart';
import '../../domain/entities/biome_config.dart';

class PauseDialog extends StatelessWidget {
  final GameState gameState;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onSettings;
  final VoidCallback onQuit;

  const PauseDialog({
    super.key,
    required this.gameState,
    required this.onResume,
    required this.onRestart,
    required this.onSettings,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    final player = gameState.player;
    final biome = BiomeConfig.forZone(player.deepestZone);

    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Paused',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Score: ${player.score} \u00b7 Zone: ${biome.name}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              // Resume button (green, prominent)
              _PauseButton(
                label: 'Resume',
                icon: Icons.play_arrow_rounded,
                color: AppColors.primary,
                filled: true,
                onTap: onResume,
              ),
              const SizedBox(height: 10),
              _PauseButton(
                label: 'Restart',
                icon: Icons.refresh_rounded,
                onTap: onRestart,
              ),
              const SizedBox(height: 10),
              _PauseButton(
                label: 'Settings',
                icon: Icons.settings_rounded,
                onTap: onSettings,
              ),
              const SizedBox(height: 10),
              _PauseButton(
                label: 'Quit Run',
                icon: Icons.close_rounded,
                color: AppColors.error,
                onTap: onQuit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PauseButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final bool filled;
  final VoidCallback onTap;

  const _PauseButton({
    required this.label,
    required this.icon,
    this.color,
    this.filled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: filled
              ? (color ?? AppColors.primary)
              : AppColors.surfaceLight,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: !filled && color != null
                ? BorderSide(color: color!.withValues(alpha: 0.5))
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: filled ? Colors.white : (color ?? Colors.white),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: filled ? Colors.white : (color ?? Colors.white),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
