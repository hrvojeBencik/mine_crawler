import 'package:flutter/material.dart';
import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../data/datasources/onboarding_local_datasource.dart';

class TutorialOverlay extends StatefulWidget {
  final int tutorialId;
  final VoidCallback onComplete;

  const TutorialOverlay({
    super.key,
    required this.tutorialId,
    required this.onComplete,
  });

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  int _currentStep = 0;

  /// Tutorial steps keyed by tutorial ID (from game spec)
  static const Map<int, List<_TutorialStep>> _stepsByTutorial = {
    // Run 1: Core minesweeper
    1: [
      _TutorialStep(
        text:
            'Tap cells to reveal them. Numbers show how many mines are nearby.',
        icon: Icons.touch_app_rounded,
      ),
      _TutorialStep(
        text: 'Long-press to flag a cell you think is a mine.',
        icon: Icons.flag_rounded,
      ),
      _TutorialStep(
        text:
            'Hitting a mine costs 1 heart — but doesn\'t end your run. You have 3 hearts.',
        icon: Icons.favorite_rounded,
      ),
    ],

    // First streak of 5
    2: [
      _TutorialStep(
        text:
            'You\'re on a streak! Every 5 safe reveals increases your score multiplier.',
        icon: Icons.local_fire_department_rounded,
      ),
      _TutorialStep(
        text:
            'Hitting a mine resets your streak. Keep it going for massive scores!',
        icon: Icons.trending_up_rounded,
      ),
    ],

    // First loot shimmer
    3: [
      _TutorialStep(
        text:
            'See that shimmer? That cell contains loot. Reveal it to collect!',
        icon: Icons.auto_awesome_rounded,
      ),
      _TutorialStep(
        text:
            'Loot gives you power-ups. Tap the power-up bar at the bottom to use them.',
        icon: Icons.inventory_2_rounded,
      ),
    ],

    // Reaching Zone 2
    4: [
      _TutorialStep(
        text:
            'Welcome to the Dustlands! Mines are denser here, but scores are doubled.',
        icon: Icons.terrain_rounded,
      ),
      _TutorialStep(
        text:
            'The deeper you go, the more dangerous — and rewarding — it gets.',
        icon: Icons.explore_rounded,
      ),
    ],

    // Fog creep
    5: [
      _TutorialStep(
        text:
            'Fog is creeping in! Old areas dim over time. Keep pushing forward.',
        icon: Icons.cloud_rounded,
      ),
    ],

    // Hot cells (Zone 4)
    6: [
      _TutorialStep(
        text:
            'Hot cells! When you reveal next to one, a timer starts. Reveal or flag it before it explodes!',
        icon: Icons.timer_rounded,
      ),
    ],

    // Shadow mines (Zone 5)
    7: [
      _TutorialStep(
        text:
            'Shadow mines lurk here. They DON\'T count in the numbers. Use scanners to find them.',
        icon: Icons.visibility_off_rounded,
      ),
    ],
  };

  List<_TutorialStep> get _steps => _stepsByTutorial[widget.tutorialId] ?? [];

  bool get _isLastStep => _currentStep >= _steps.length - 1;

  void _next() {
    if (_isLastStep) {
      getIt<OnboardingLocalDataSource>().markTutorialCompleted(
        widget.tutorialId,
      );
      widget.onComplete();
    } else {
      setState(() => _currentStep++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final step = _steps[_currentStep];

    return Container(
      color: Colors.black54,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(step.icon, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              Text(
                step.text,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              // Step indicators
              if (_steps.length > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_steps.length, (i) {
                    return Container(
                      width: i == _currentStep ? 20 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _currentStep
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              const SizedBox(height: 24),
              AnimatedButton(
                onPressed: _next,
                child: Text(
                  _isLastStep ? 'Got it!' : 'Next',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TutorialStep {
  final String text;
  final IconData icon;
  const _TutorialStep({required this.text, required this.icon});
}
