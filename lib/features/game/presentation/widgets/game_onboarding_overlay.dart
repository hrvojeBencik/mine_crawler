import 'package:flutter/material.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../onboarding/data/datasources/onboarding_local_datasource.dart';

class GameOnboardingOverlay extends StatefulWidget {
  const GameOnboardingOverlay({super.key});

  @override
  State<GameOnboardingOverlay> createState() => _GameOnboardingOverlayState();
}

class _GameOnboardingOverlayState extends State<GameOnboardingOverlay>
    with SingleTickerProviderStateMixin {
  static const int _tutorialId = 1; // Different from full-screen onboarding (0)

  int _currentPage = 0;
  bool _visible = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  static const _slides = [
    _Slide(
      icon: Icons.touch_app_rounded,
      title: 'Tap cells to reveal them',
      subtitle: 'Numbers show how many mines are nearby.',
    ),
    _Slide(
      icon: Icons.flag_rounded,
      title: 'Flag suspected mines',
      subtitle: 'Long-press to flag, or switch to tap mode.',
    ),
    _Slide(
      icon: Icons.favorite_rounded,
      title: "Mines hurt, but don't kill",
      subtitle: 'You have 3 hearts. Hitting a mine costs 1 — keep exploring!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );
    _checkAndShow();
  }

  void _checkAndShow() {
    final ds = getIt<OnboardingLocalDataSource>();
    if (!ds.hasCompletedTutorial(_tutorialId)) {
      setState(() => _visible = true);
      // Slight delay so the game loads first
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _slideController.forward();
      });
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _slides.length - 1) {
      setState(() => _currentPage++);
    } else {
      _dismiss();
    }
  }

  Future<void> _dismiss() async {
    final ds = getIt<OnboardingLocalDataSource>();
    await ds.markTutorialCompleted(_tutorialId);
    await _slideController.reverse();
    if (mounted) setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    // Always return Positioned to avoid breaking the parent Stack layout
    if (!_visible) {
      return const Positioned(
        bottom: 0,
        child: SizedBox.shrink(),
      );
    }

    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding + 16),
            child: GlassCard(
              borderRadius: 24,
              blur: 20,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _SlideContent(
                      key: ValueKey<int>(_currentPage),
                      slide: _slides[_currentPage],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _PageDots(count: _slides.length, current: _currentPage),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedButton(
                      onPressed: _onNext,
                      gradient: AppColors.primaryGradient,
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _currentPage < _slides.length - 1
                                ? 'Next'
                                : 'Start Crawling',
                            key: ValueKey<int>(_currentPage),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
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
    );
  }
}

class _SlideContent extends StatelessWidget {
  final _Slide slide;
  const _SlideContent({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(40),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(slide.icon, color: AppColors.primary, size: 24),
        ),
        const SizedBox(height: 16),
        Text(
          slide.title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          slide.subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  final int count;
  final int current;
  const _PageDots({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(right: 8),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.textTertiary,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _Slide {
  final IconData icon;
  final String title;
  final String subtitle;
  const _Slide({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
