import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/whats_new_sheet.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../../daily_challenge/data/datasources/daily_challenge_local_datasource.dart';
import '../../../daily_challenge/data/datasources/weekly_challenge_local_datasource.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../../daily_challenge/domain/weekly_challenge_pool.dart';
import '../../../game/data/datasources/game_save_datasource.dart';
import '../../../game/domain/entities/classic_config.dart';
import '../../../game/domain/entities/friend_challenge.dart';
import '../../../game/domain/entities/run_boost.dart';
import '../../../game/presentation/widgets/pre_run_boost_sheet.dart';
import '../../../quests/presentation/widgets/daily_quests_card.dart';
import '../../../statistics/data/datasources/statistics_local_datasource.dart';
import '../../../statistics/domain/entities/game_stats.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  GameStats _stats = const GameStats();
  int _coinBalance = 0;
  bool _hasSavedGame = false;
  bool _savedGameIsHardcore = false;
  bool _dailyCompleted = false;
  bool _weeklyCompleted = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  NativeAd? _nativeAd;
  bool _isNativeAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _loadData();
    _loadNativeAd();
    _maybeShowWhatsNewAndNotifications();
  }

  Future<void> _maybeShowWhatsNewAndNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await WhatsNewSheet.maybeShow(context);
    if (!mounted) return;
    await _maybeShowNotificationPrompt();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  bool get _isPremium {
    try {
      return getIt<SubscriptionBloc>().state.maybeWhen(
        loaded: (status, _) => status.isPremium,
        orElse: () => false,
      );
    } catch (_) {
      return false;
    }
  }

  void _loadNativeAd() {
    if (_isPremium) return;
    _nativeAd = getIt<AdService>().createNativeAd(
      onAdLoaded: () {
        if (mounted) setState(() => _isNativeAdLoaded = true);
      },
      onAdFailed: () {
        if (mounted) setState(() => _isNativeAdLoaded = false);
      },
    );
  }

  void _loadData() {
    try {
      final statsSource = getIt<StatisticsLocalDataSource>();
      final saveSource = getIt<GameSaveDataSource>();
      final dailySource = getIt<DailyChallengeLocalDataSource>();
      final weeklySource = getIt<WeeklyChallengeLocalDataSource>();
      final coinsSource = getIt<CoinsLocalDataSource>();
      setState(() {
        _stats = statsSource.getStats();
        _coinBalance = coinsSource.getBalance();
        _hasSavedGame = saveSource.hasSavedGame();
        _savedGameIsHardcore =
            _hasSavedGame && saveSource.isSavedGameHardcore();
        _dailyCompleted = dailySource.hasCompletedToday();
        _weeklyCompleted = weeklySource.hasCompletedThisWeek();
      });
    } catch (_) {}
  }

  Future<void> _maybeShowNotificationPrompt() async {
    // Wait a frame so the home page is fully built before showing a dialog
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final notifService = getIt<NotificationService>();
    if (notifService.hasShownPrompt || notifService.isEnabled) return;

    final analytics = getIt<AnalyticsService>();
    analytics.logNotificationPromptShown();
    await notifService.markPromptShown();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.primary.withAlpha(60)),
        ),
        title: Row(
          children: [
            Icon(
              Icons.notifications_active_rounded,
              color: AppColors.warning,
              size: 24,
            ),
            const SizedBox(width: 10),
            const Text('Daily Reminders'),
          ],
        ),
        content: const Text(
          'Want to get reminded about your daily challenge? '
          'We\'ll make sure you never miss a day!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              analytics.logNotificationPromptDeclined();
              Navigator.of(ctx).pop();
            },
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              analytics.logNotificationPromptAccepted();
              final granted = await notifService.requestPermission();
              if (granted) {
                await notifService.setEnabled(true);
                analytics.logNotificationPermissionGranted();
                analytics.logNotificationEnabled();
              } else {
                analytics.logNotificationPermissionDenied();
              }
            },
            child: Text(
              'Enable',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildTopBar(),
              const SizedBox(height: 14),
              _buildHero(),
              const SizedBox(height: 24),
              if (_hasSavedGame) ...[
                _buildContinueButton(),
                const SizedBox(height: 10),
                _buildNewRunButton(),
                const SizedBox(height: 10),
                _buildSecondaryModesRow(),
              ] else ...[
                _buildPlayButton(),
                const SizedBox(height: 10),
                _buildSecondaryModesRow(),
              ],
              const SizedBox(height: 20),
              _buildStreakWarningBanner(),
              _buildDailyChallengeCard(),
              const SizedBox(height: 14),
              DailyQuestsCard(onCoinsChanged: _loadData),
              const SizedBox(height: 14),
              _buildUpgradesAndSeedRow(),
              const SizedBox(height: 14),
              _buildLeaderboardButton(),
              const SizedBox(height: 12),
              _buildStatCards(),
              BlocBuilder<SubscriptionBloc, SubscriptionState>(
                builder: (context, subState) {
                  final isPremium = subState.maybeWhen(
                    loaded: (status, _) => status.isPremium,
                    orElse: () => false,
                  );
                  if (isPremium) return const SizedBox.shrink();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _buildGoProBanner(),
                      ),
                      if (_isNativeAdLoaded && _nativeAd != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: AnimatedOpacity(
                            opacity: _isNativeAdLoaded ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 400),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                width: double.infinity,
                                height: 120,
                                child: AdWidget(ad: _nativeAd!),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () async {
            await context.router.push(const UpgradesRoute());
            if (mounted) _loadData();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withAlpha(24),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFFD700).withAlpha(70)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFFFD700),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  _coinBalance.toString().replaceAllMapped(
                    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                    (m) => '${m[1]},',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, subState) {
            final isPremium = subState.maybeWhen(
              loaded: (status, _) => status.isPremium,
              orElse: () => false,
            );
            return GestureDetector(
              onTap: () => context.router.push(const PaywallRoute()),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (isPremium ? AppColors.primary : const Color(0xFFFFD700))
                      .withAlpha(24),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (isPremium ? AppColors.primary : const Color(0xFFFFD700))
                        .withAlpha(80),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      color: isPremium ? AppColors.primary : const Color(0xFFFFD700),
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isPremium ? 'PRO' : 'GO PRO',
                      style: TextStyle(
                        color: isPremium ? AppColors.primary : const Color(0xFFFFD700),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHero() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        final glowRadius = 18.0 + _pulseAnimation.value * 14.0;
        final glowAlpha = (45 + (_pulseAnimation.value * 35)).toInt();

        return Column(
          children: [
            // 3D App Icon with emerald glow
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(glowAlpha),
                    blurRadius: glowRadius,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.asset(
                  'assets/icon/logo.png',
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              'MINE CRAWLER',
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
                letterSpacing: 3,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'How deep can you crawl?',
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.5,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startGame({ClassicSize? classicSize}) async {
    List<RunBoostType> boosts = [];
    bool hasCoinMultiplier = false;

    if (classicSize == null) {
      final result = await PreRunBoostSheet.show(
        context,
        isPremium: _isPremium,
      );
      if (result == null) return;
      boosts = result.boosts;
      hasCoinMultiplier = result.hasCoinMultiplier;
    }

    if (_hasSavedGame) {
      try {
        await getIt<GameSaveDataSource>().deleteSave();
      } catch (_) {}
    }
    if (mounted) {
      await context.router.push(GameRoute(
        classicSize: classicSize,
        boosts: boosts,
        hasCoinMultiplier: hasCoinMultiplier,
      ));
      _loadData();
    }
  }

  void _showClassicSizeDialog() {
    showModalBottomSheet<ClassicSize>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'CLASSIC MODE',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose board size',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                for (final size in ClassicSize.values)
                  _ClassicSizeTile(
                    config: ClassicConfig.fromSize(size),
                    onTap: () => Navigator.of(context).pop(size),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    ).then((size) {
      if (size != null) {
        _startGame(classicSize: size);
      }
    });
  }

  Widget _buildPlayButton() {
    return SizedBox(
      width: double.infinity,
      child: AnimatedButton(
        onPressed: () => _startGame(),
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.play_arrow_rounded,
              color: AppColors.textPrimary,
              size: 30,
            ),
            const SizedBox(width: 8),
            Text(
              'NEW RUN',
              style: context.textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryModesRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withAlpha(38)),
              color: AppColors.surface.withAlpha(150),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _showClassicSizeDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.grid_on_rounded,
                        size: 18,
                        color: Colors.white.withAlpha(200),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Classic',
                        style: TextStyle(
                          color: Colors.white.withAlpha(210),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [Color(0xFF8B0000), Color(0xFFB71C1C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD32F2F).withAlpha(55),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  if (_hasSavedGame) {
                    try {
                      await getIt<GameSaveDataSource>().deleteSave();
                    } catch (_) {}
                  }
                  if (mounted) {
                    await context.router.push(GameRoute(isHardcoreMode: true));
                    _loadData();
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: Color(0xFFFF8A80),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'HARDCORE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 1.0,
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
    );
  }

  Widget _buildContinueButton() {
    final isHC = _savedGameIsHardcore;
    return SizedBox(
      width: double.infinity,
      child: AnimatedButton(
        onPressed: () async {
          await context.router.push(GameRoute(resumeSaved: true));
          if (mounted) _loadData();
        },
        gradient: isHC
            ? const LinearGradient(
                colors: [Color(0xFF8B0000), Color(0xFFB71C1C)],
              )
            : null,
        borderRadius: 16,
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isHC
                  ? Icons.local_fire_department_rounded
                  : Icons.play_arrow_rounded,
              color: AppColors.textPrimary,
              size: 30,
            ),
            const SizedBox(width: 8),
            Text(
              isHC ? 'CONTINUE HARDCORE' : 'CONTINUE RUN',
              style: context.textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewRunButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(40)),
          color: AppColors.surface.withAlpha(120),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _startGame(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: Colors.white.withAlpha(180),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'New Run',
                    style: TextStyle(
                      color: Colors.white.withAlpha(180),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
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

  Widget _buildUpgradesAndSeedRow() {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.upgrade_rounded,
            label: 'Upgrades',
            accentColor: const Color(0xFF00E5FF),
            onTap: () async {
              await context.router.push(const UpgradesRoute());
              if (mounted) _loadData();
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.tag_rounded,
            label: 'Play Seed',
            accentColor: const Color(0xFFE040FB),
            onTap: _showPlaySeedDialog,
          ),
        ),
      ],
    );
  }

  void _showPlaySeedDialog() {
    final controller = TextEditingController();
    String? errorText;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.primary.withAlpha(70)),
          ),
          title: const Row(
            children: [
              Icon(Icons.tag_rounded, color: Color(0xFFE040FB), size: 22),
              SizedBox(width: 8),
              Text('Friend Challenge Seed'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter a seed number or paste a friend\'s challenge message to play the exact same minefield.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g. 482910 or paste message',
                  errorText: errorText,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final seed = FriendChallenge.parseSeed(controller.text);
                if (seed == null || seed <= 0) {
                  setDialogState(
                    () => errorText = 'Enter a valid numeric seed',
                  );
                  return;
                }
                Navigator.of(ctx).pop();
                if (_hasSavedGame) {
                  try {
                    await getIt<GameSaveDataSource>().deleteSave();
                  } catch (_) {}
                }
                if (mounted) {
                  await context.router.push(GameRoute(seed: seed));
                  _loadData();
                }
              },
              child: const Text('Play Seed'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoProBanner() {
    return GestureDetector(
      onTap: () => context.router.push(const PaywallRoute()),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFD700).withAlpha(25),
              const Color(0xFFFF8F00).withAlpha(15),
            ],
          ),
          border: Border.all(
            color: const Color(0xFFFFD700).withAlpha(70),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              color: Color(0xFFFFD700),
              size: 22,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Go Pro — Remove Ads',
                    style: TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Ad-free · 4th inventory slot · 1 free continue',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFFFD700),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakWarningBanner() {
    final streak = _stats.dailyChallengeCurrentStreak;
    if (streak < 3 || _dailyCompleted) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          context.router.push(const DailyChallengeRoute()).then((_) {
            if (mounted) _loadData();
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFF8F00).withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFF8F00).withAlpha(60)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFF8F00),
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your $streak-day streak is at risk! Play today\'s challenge to keep it alive.',
                  style: const TextStyle(
                    color: Color(0xFFFFB74D),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFFFB74D),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyChallengeCard() {
    final streakDays = _stats.dailyChallengeCurrentStreak;
    final goal = getTodayChallenge(DateTime.now());
    final bothCompleted = _dailyCompleted && _weeklyCompleted;
    final accentColor = _dailyCompleted
        ? const Color(0xFF4CAF50)
        : AppColors.secondary;

    return GlassCard(
      borderColor: accentColor.withAlpha(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accentColor.withAlpha(40),
                      accentColor.withAlpha(20),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _dailyCompleted ? Icons.check_circle_rounded : goal.type.icon,
                  color: _dailyCompleted ? accentColor : goal.type.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dailyCompleted
                          ? 'Challenge Complete!'
                          : "Today's Challenge",
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _dailyCompleted
                            ? accentColor
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      goal.goalLabel,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: _dailyCompleted
                            ? AppColors.textSecondary
                            : goal.type.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (_dailyCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'DONE',
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                )
              else if (streakDays > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.secondary.withAlpha(40),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.secondary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streakDays',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          // Weekly challenge status badge
          if (!bothCompleted && !_weeklyCompleted) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withAlpha(30)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.date_range_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Weekly: ${getThisWeekChallenge(DateTime.now()).goalLabel}',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_weeklyCompleted) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withAlpha(15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: Color(0xFF4CAF50),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Weekly: Done',
                    style: TextStyle(
                      color: const Color(0xFF4CAF50),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                context.router.push(const DailyChallengeRoute()).then((_) {
                  if (mounted) _loadData();
                });
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                side: BorderSide(color: accentColor.withAlpha(80)),
                foregroundColor: accentColor,
              ),
              child: Text(
                _dailyCompleted ? 'View Challenges' : 'Play Challenge',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.secondary.withAlpha(50)),
          color: AppColors.surface.withAlpha(120),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.router.push(const LeaderboardRoute()),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.leaderboard_rounded,
                    size: 20,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Leaderboard',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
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

  Widget _buildStatCards() {
    return Row(
      children: [
        _StatCard(
          icon: Icons.star_rounded,
          iconColor: AppColors.secondary,
          accentColor: AppColors.secondary,
          label: 'Best',
          value: _formatStat(_stats.highestScore),
        ),
        const SizedBox(width: 10),
        _StatCard(
          icon: Icons.explore_rounded,
          iconColor: AppColors.primaryLight,
          accentColor: AppColors.primaryLight,
          label: 'Deepest',
          value: 'Z${_stats.deepestZoneReached}',
        ),
        const SizedBox(width: 10),
        _StatCard(
          icon: Icons.local_fire_department_rounded,
          iconColor: AppColors.warning,
          accentColor: AppColors.warning,
          label: 'Streak',
          value: '${_stats.longestStreak}',
        ),
      ],
    );
  }

  String _formatStat(int value) {
    if (value >= 10000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color accentColor;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.accentColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withAlpha(150),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withAlpha(30), width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassicSizeTile extends StatelessWidget {
  final ClassicConfig config;
  final VoidCallback onTap;

  const _ClassicSizeTile({required this.config, required this.onTap});

  IconData get _icon => switch (config.size) {
    ClassicSize.small => Icons.grid_3x3_rounded,
    ClassicSize.medium => Icons.grid_4x4_rounded,
    ClassicSize.large => Icons.grid_on_rounded,
    ClassicSize.unlimited => Icons.all_inclusive_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.background.withAlpha(120),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config.label,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        config.subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white.withAlpha(60),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: accentColor.withAlpha(20),
          border: Border.all(color: accentColor.withAlpha(65)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: accentColor,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
