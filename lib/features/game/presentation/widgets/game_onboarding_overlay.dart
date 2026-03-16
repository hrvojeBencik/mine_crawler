import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../onboarding/data/datasources/onboarding_local_datasource.dart';
import 'dart:async';

import '../bloc/game_bloc.dart';
import '../bloc/game_state.dart';

class GameOnboardingOverlay extends StatefulWidget {
  const GameOnboardingOverlay({super.key});

  @override
  State<GameOnboardingOverlay> createState() => _GameOnboardingOverlayState();
}

class _GameOnboardingOverlayState extends State<GameOnboardingOverlay>
    with SingleTickerProviderStateMixin {
  static const int _tutorialId = 1; // Regular in-game tutorial
  static const int _hardcoreTutorialId = 2; // Hardcore mode tutorial

  int _currentPage = 0;
  bool _visible = false;
  bool _isHardcoreTutorial = false;
  bool _checkedOnce = false;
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

  static const _hardcoreSlides = [
    _Slide(
      icon: Icons.local_fire_department_rounded,
      title: 'Hardcore Mode',
      subtitle:
          'You have only 1 HP. One mine hit and your run is over. Tread carefully.',
      accentColor: Color(0xFFEF5350),
    ),
    _Slide(
      icon: Icons.block_rounded,
      title: 'No power-ups or loot',
      subtitle:
          'No scanners, shields, or medkits. Your instincts are your only tool.',
      accentColor: Color(0xFFEF5350),
    ),
    _Slide(
      icon: Icons.trending_up_rounded,
      title: 'Maximum danger from the start',
      subtitle:
          'Mine density is high, clusters spawn early, and shadow mines lurk in deeper zones.',
      accentColor: Color(0xFFEF5350),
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
  }

  StreamSubscription<GameState>? _blocSub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedOnce) {
      _checkedOnce = true;
      final bloc = context.read<GameBloc>();
      if (bloc.state.status == GameStatus.playing) {
        _showIfNeeded(bloc.state.isHardcoreMode);
      } else {
        // Wait for the first playing state to know the actual game mode
        _blocSub = bloc.stream.firstWhere(
          (s) => s.status == GameStatus.playing,
        ).asStream().listen((state) {
          if (mounted) _showIfNeeded(state.isHardcoreMode);
        });
      }
    }
  }

  void _showIfNeeded(bool isHardcore) {
    final ds = getIt<OnboardingLocalDataSource>();

    if (isHardcore && !ds.hasCompletedTutorial(_hardcoreTutorialId)) {
      setState(() {
        _visible = true;
        _isHardcoreTutorial = true;
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _slideController.forward();
      });
    } else if (!isHardcore && !ds.hasCompletedTutorial(_tutorialId)) {
      setState(() {
        _visible = true;
        _isHardcoreTutorial = false;
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _slideController.forward();
      });
    }
  }

  @override
  void dispose() {
    _blocSub?.cancel();
    _slideController.dispose();
    super.dispose();
  }

  List<_Slide> get _activeSlides =>
      _isHardcoreTutorial ? _hardcoreSlides : _slides;

  void _onNext() {
    if (_currentPage < _activeSlides.length - 1) {
      setState(() => _currentPage++);
    } else {
      _dismiss();
    }
  }

  Future<void> _dismiss() async {
    final ds = getIt<OnboardingLocalDataSource>();
    final tutorialId = _isHardcoreTutorial ? _hardcoreTutorialId : _tutorialId;
    await ds.markTutorialCompleted(tutorialId);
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
    final slides = _activeSlides;
    final slide = slides[_currentPage];
    final accent = slide.accentColor ?? AppColors.primary;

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
              borderColor: _isHardcoreTutorial
                  ? const Color(0xFFEF5350).withAlpha(60)
                  : null,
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
                      slide: slide,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _PageDots(
                    count: slides.length,
                    current: _currentPage,
                    activeColor: accent,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedButton(
                      onPressed: _onNext,
                      gradient: _isHardcoreTutorial
                          ? const LinearGradient(
                              colors: [Color(0xFF8B0000), Color(0xFFB71C1C)],
                            )
                          : AppColors.primaryGradient,
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _currentPage < slides.length - 1
                                ? 'Next'
                                : _isHardcoreTutorial
                                    ? 'Enter Hardcore'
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
    final accent = slide.accentColor ?? AppColors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: accent.withAlpha(40),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(slide.icon, color: accent, size: 24),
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
  final Color activeColor;
  const _PageDots({
    required this.count,
    required this.current,
    this.activeColor = AppColors.primary,
  });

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
            color: active ? activeColor : AppColors.textTertiary,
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
  final Color? accentColor;
  const _Slide({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.accentColor,
  });
}
