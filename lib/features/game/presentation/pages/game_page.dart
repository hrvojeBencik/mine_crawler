import 'dart:math' show pi, sin;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../onboarding/data/datasources/onboarding_local_datasource.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/power_up.dart';
import '../../domain/entities/run_boost.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import '../widgets/game_board.dart';
import '../widgets/game_hud.dart';
import '../widgets/game_onboarding_overlay.dart';
import '../widgets/inventory_bar.dart';
import '../widgets/loot_popup.dart';
import '../widgets/loot_toast.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/run_over_sheet.dart';
import '../widgets/biome_cleared_overlay.dart';
import '../widgets/zone_transition_overlay.dart';
import '../../../../core/widgets/app_toast.dart';

@RoutePage()
class GamePage extends StatelessWidget {
  final int? seed;
  final bool isDailyChallenge;
  final bool isWeeklyChallenge;
  final bool resumeSaved;
  final ClassicSize? classicSize;
  final DateTime? dailyChallengeDate;
  final DateTime? weeklyChallengeDate;
  final bool isHardcoreMode;
  final List<RunBoostType> boosts;
  final bool hasCoinMultiplier;

  const GamePage({
    super.key,
    this.seed,
    this.isDailyChallenge = false,
    this.isWeeklyChallenge = false,
    this.resumeSaved = false,
    this.classicSize,
    this.dailyChallengeDate,
    this.weeklyChallengeDate,
    this.isHardcoreMode = false,
    this.boosts = const [],
    this.hasCoinMultiplier = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = getIt<GameBloc>();
        if (resumeSaved) {
          bloc.add(const ResumeSavedGame());
        } else if (isDailyChallenge) {
          bloc.add(
            StartDailyChallenge(date: dailyChallengeDate ?? DateTime.now()),
          );
        } else if (isWeeklyChallenge) {
          bloc.add(
            StartWeeklyChallenge(date: weeklyChallengeDate ?? DateTime.now()),
          );
        } else if (isHardcoreMode) {
          bloc.add(StartHardcoreRun(seed: seed, boosts: boosts, hasCoinMultiplier: hasCoinMultiplier));
        } else {
          bloc.add(StartRun(seed: seed, classicSize: classicSize, boosts: boosts, hasCoinMultiplier: hasCoinMultiplier));
        }
        return bloc;
      },
      child: const _GamePageBody(),
    );
  }
}

class _GamePageBody extends StatefulWidget {
  const _GamePageBody();

  @override
  State<_GamePageBody> createState() => _GamePageBodyState();
}

class _GamePageBodyState extends State<_GamePageBody>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  bool _isFlagMode = false;
  final List<_ToastEntry> _activeToasts = [];
  int _toastIdCounter = 0;
  final List<_ScoreBurst> _scoreBursts = [];
  int _scoreBurstCounter = 0;
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FlagModeService.instance.setMode(InteractionMode.reveal);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      final bloc = context.read<GameBloc>();
      if (bloc.state.status == GameStatus.playing ||
          bloc.state.status == GameStatus.paused) {
        bloc.add(const SaveGame());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          final bloc = context.read<GameBloc>();
          if (bloc.state.status == GameStatus.playing) {
            bloc.add(const PauseGame());
          }
        }
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<GameBloc, GameState>(
            listenWhen: (prev, curr) => prev.pendingLoot != curr.pendingLoot,
            listener: (context, state) {
              if (state.pendingLoot == null) return;
              final onboarding = getIt<OnboardingLocalDataSource>();
              final lootName = state.pendingLoot!.name;
              if (onboarding.hasSeenLoot(lootName)) {
                // Already seen: auto-collect and show quick toast
                context.read<GameBloc>().add(const CollectLoot());
                final id = _toastIdCounter++;
                final entry = _ToastEntry(
                  id: id,
                  loot: state.pendingLoot!,
                  coinAmount: state.pendingLoot == LootType.coins
                      ? BiomeConfig.coinValueForZone(state.player.deepestZone)
                      : 0,
                );
                setState(() => _activeToasts.add(entry));
              } else {
                // First time: mark as seen (full popup will show via BlocBuilder)
                onboarding.markLootSeen(lootName);
              }
            },
          ),
          BlocListener<GameBloc, GameState>(
            listenWhen: (prev, curr) =>
                curr.pendingToast != null &&
                prev.pendingToast != curr.pendingToast,
            listener: (context, state) {
              AppToast.info(context, state.pendingToast!);
              context.read<GameBloc>().add(const ClearPendingToast());
            },
          ),
          // Micro screen-shake on mine detonation
          BlocListener<GameBloc, GameState>(
            listenWhen: (prev, curr) =>
                !prev.showMineHitOverlay && curr.showMineHitOverlay,
            listener: (context, _) {
              _shakeController.forward(from: 0);
            },
          ),
          // Floating +score burst on big reveals / cascades
          BlocListener<GameBloc, GameState>(
            listenWhen: (prev, curr) =>
                curr.player.score - prev.player.score >= 60 &&
                curr.status == GameStatus.playing,
            listener: (context, state) {
              final id = _scoreBurstCounter++;
              final streak = state.player.streak;
              final label = streak >= 5 && streak % 5 == 0
                  ? 'STREAK ×$streak!'
                  : '+${state.player.score}';
              // Keep max 3 concurrent bursts
              setState(() {
                if (_scoreBursts.length >= 3) _scoreBursts.removeAt(0);
                _scoreBursts.add(
                  _ScoreBurst(
                    id: id,
                    text: streak >= 5 && streak % 5 == 0
                        ? label
                        : 'NICE!',
                    isStreak: streak >= 5 && streak % 5 == 0,
                  ),
                );
              });
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AnimatedBuilder(
            animation: _shakeController,
            builder: (context, child) {
              final t = _shakeController.value;
              final decay = 1.0 - t;
              final dx = t == 0 ? 0.0 : sin(t * pi * 6) * 7.0 * decay;
              final dy = t == 0 ? 0.0 : sin(t * pi * 4) * 3.5 * decay;
              return Transform.translate(offset: Offset(dx, dy), child: child);
            },
            child: Stack(
            children: [
              // Game board (always present, manages its own BlocBuilder)
              const Positioned.fill(child: GameBoard()),

              // HUD (top, manages its own BlocBuilder)
              const Positioned(top: 0, left: 0, right: 0, child: GameHud()),

              // Bottom bar (inventory + pause)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.background.withValues(alpha: 0.85),
                        AppColors.background.withValues(alpha: 0.95),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Reveal / Flag mode toggle
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            bottom: 6,
                          ),
                          child: _InteractionModeToggle(
                            isFlagMode: _isFlagMode,
                            onToggle: () {
                              setState(() {
                                _isFlagMode = !_isFlagMode;
                                FlagModeService.instance.setMode(
                                  _isFlagMode
                                      ? InteractionMode.flag
                                      : InteractionMode.reveal,
                                );
                                getIt<AnalyticsService>()
                                    .logInteractionModeChanged(
                                      mode: _isFlagMode ? 'flag' : 'reveal',
                                    );
                              });
                            },
                          ),
                        ),
                        // Hide inventory bar in classic mode
                        BlocBuilder<GameBloc, GameState>(
                          buildWhen: (prev, curr) =>
                              prev.isVanillaMode != curr.isVanillaMode,
                          builder: (context, state) {
                            if (state.isVanillaMode) {
                              return const SizedBox.shrink();
                            }
                            return const InventoryBar();
                          },
                        ),
                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                ),
              ),

              // Dev tools button (debug builds only)
              if (kDebugMode)
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 50,
                  right: 8,
                  child: _DevToolsButton(),
                ),

              // In-game onboarding (first-time popup)
              const GameOnboardingOverlay(),

              // Overlay layers (only rebuild when overlay state changes)
              Positioned.fill(
                child: BlocBuilder<GameBloc, GameState>(
                  buildWhen: (prev, curr) =>
                      prev.showMineHitOverlay != curr.showMineHitOverlay ||
                      prev.showZoneTransition != curr.showZoneTransition ||
                      prev.showBiomeCleared != curr.showBiomeCleared ||
                      prev.pendingLoot != curr.pendingLoot ||
                      prev.status != curr.status ||
                      prev.lastRunSummary != curr.lastRunSummary,
                  builder: (context, state) {
                    return Stack(
                      children: [
                        // Mine hit flash overlay with animated vignette
                        if (state.showMineHitOverlay)
                          const Positioned.fill(child: _MineHitFlash()),

                        // Biome cleared celebration overlay
                        if (state.showBiomeCleared)
                          Positioned.fill(
                            child: BiomeClearedOverlay(
                              zone: state.clearedBiomeZone,
                              cellsCleared: state.clearedBiomeCells,
                              minesFound: state.clearedBiomeMines,
                              timeSeconds: state.clearedBiomeTimeSeconds,
                            ),
                          ),

                        // Zone transition overlay
                        if (state.showZoneTransition &&
                            !state.showBiomeCleared)
                          Positioned.fill(
                            child: ZoneTransitionOverlay(
                              zone: state.transitionZone,
                              isHardcoreMode: state.isHardcoreMode,
                            ),
                          ),

                        // Loot popup
                        if (state.pendingLoot != null)
                          Positioned.fill(
                            child: LootPopup(
                              loot: state.pendingLoot!,
                              coinAmount: state.pendingLoot == LootType.coins
                                  ? BiomeConfig.coinValueForZone(
                                      state.player.deepestZone,
                                    )
                                  : 0,
                              onDismiss: () => context.read<GameBloc>().add(
                                const CollectLoot(),
                              ),
                            ),
                          ),

                        // Pause dialog
                        if (state.status == GameStatus.paused)
                          Positioned.fill(
                            child: PauseDialog(
                              gameState: state,
                              onResume: () => context.read<GameBloc>().add(
                                const ResumeGame(),
                              ),
                              onRestart: () => context.read<GameBloc>().add(
                                const RetryRun(),
                              ),
                              onSettings: () {
                                context.read<GameBloc>().add(const SaveGame());
                                context.router.push(const SettingsRoute());
                              },
                              onQuit: () {
                                context.read<GameBloc>().add(const QuitRun());
                                Navigator.of(context).pop();
                              },
                            ),
                          ),

                        // Run over
                        if (state.status == GameStatus.runOver &&
                            state.lastRunSummary != null)
                          Positioned.fill(
                            child: RunOverSheet(
                              summary: state.lastRunSummary!,
                              canContinue: state.canContinue,
                              onContinue: () => context.read<GameBloc>().add(
                                const ContinuePlaying(),
                              ),
                              onDoubleCoins: () => context.read<GameBloc>().add(
                                const DoubleRunCoins(),
                              ),
                              onRetry: () => context.read<GameBloc>().add(
                                const RetryRun(),
                              ),
                              onHome: () {
                                context.read<GameBloc>().add(const QuitRun());
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),

              // Floating combo / cascade score bursts
              ..._scoreBursts.map(
                (burst) => _FloatingScoreBurst(
                  key: ValueKey('burst_${burst.id}'),
                  text: burst.text,
                  isStreak: burst.isStreak,
                  onComplete: () {
                    if (mounted) {
                      setState(
                        () => _scoreBursts.removeWhere((b) => b.id == burst.id),
                      );
                    }
                  },
                ),
              ),

              // Quick loot toasts (for previously seen loot types)
              ..._activeToasts.map(
                (entry) => LootToast(
                  key: ValueKey('toast_${entry.id}'),
                  loot: entry.loot,
                  coinAmount: entry.coinAmount,
                  onComplete: () {
                    setState(
                      () => _activeToasts.removeWhere((e) => e.id == entry.id),
                    );
                  },
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _ScoreBurst {
  final int id;
  final String text;
  final bool isStreak;

  const _ScoreBurst({
    required this.id,
    required this.text,
    required this.isStreak,
  });
}

class _FloatingScoreBurst extends StatefulWidget {
  final String text;
  final bool isStreak;
  final VoidCallback onComplete;

  const _FloatingScoreBurst({
    super.key,
    required this.text,
    required this.isStreak,
    required this.onComplete,
  });

  @override
  State<_FloatingScoreBurst> createState() => _FloatingScoreBurstState();
}

class _FloatingScoreBurstState extends State<_FloatingScoreBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<double> _dy;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(_ctrl);
    _dy = Tween(begin: 0.0, end: -48.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward().whenComplete(widget.onComplete);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isStreak ? AppColors.warning : AppColors.primaryLight;
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 96,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) => Opacity(
            opacity: _opacity.value,
            child: Transform.translate(
              offset: Offset(0, _dy.value),
              child: child,
            ),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.5)),
              ),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastEntry {
  final int id;
  final LootType loot;
  final int coinAmount;

  const _ToastEntry({
    required this.id,
    required this.loot,
    required this.coinAmount,
  });
}

/// Premium segmented toggle for switching between Reveal and Flag interaction modes.
class _InteractionModeToggle extends StatelessWidget {
  final bool isFlagMode;
  final VoidCallback onToggle;

  const _InteractionModeToggle({
    required this.isFlagMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.surface.withValues(alpha: 0.92),
              AppColors.background.withValues(alpha: 0.96),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isFlagMode
                ? AppColors.error.withValues(alpha: 0.4)
                : AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reveal side
                AnimatedContainer(
                  width: 100,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: !isFlagMode
                        ? AppColors.primary.withValues(alpha: 0.25)
                        : Colors.transparent,
                    border: Border.all(
                      color: !isFlagMode
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                    boxShadow: !isFlagMode
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              blurRadius: 12,
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.open_in_full_rounded,
                        size: 16,
                        color: !isFlagMode
                            ? AppColors.primaryLight
                            : Colors.white.withValues(alpha: 0.3),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'REVEAL',
                        style: TextStyle(
                          color: !isFlagMode
                              ? Colors.white.withValues(alpha: 0.95)
                              : Colors.white.withValues(alpha: 0.3),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 3),
                // Flag side
                AnimatedContainer(
                  width: 100,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(8),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: isFlagMode
                        ? AppColors.error.withValues(alpha: 0.25)
                        : Colors.transparent,
                    border: Border.all(
                      color: isFlagMode
                          ? AppColors.error.withValues(alpha: 0.3)
                          : Colors.transparent,
                      width: 1,
                    ),
                    boxShadow: isFlagMode
                        ? [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.2),
                              blurRadius: 12,
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.flag_rounded,
                        size: 16,
                        color: isFlagMode
                            ? AppColors.error
                            : Colors.white.withValues(alpha: 0.3),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'FLAG',
                        style: TextStyle(
                          color: isFlagMode
                              ? Colors.white.withValues(alpha: 0.95)
                              : Colors.white.withValues(alpha: 0.3),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      );
  }
}

/// Debug-only button that opens a dev tools sheet for adding power-ups and adjusting HP.
class _DevToolsButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDevSheet(context),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange, width: 1),
        ),
        child: const Icon(Icons.bug_report, size: 20, color: Colors.white),
      ),
    );
  }

  void _showDevSheet(BuildContext context) {
    final bloc = context.read<GameBloc>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DevToolsSheet(bloc: bloc),
    );
  }
}

class _DevToolsSheet extends StatelessWidget {
  final GameBloc bloc;

  const _DevToolsSheet({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'DEV TOOLS',
            style: TextStyle(
              color: Colors.orange,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Add Power-Up',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PowerUpType.values.map((type) {
              final (label, icon, color) = _powerUpInfo(type);
              return GestureDetector(
                onTap: () {
                  bloc.add(DevAddPowerUp(powerUpType: type));
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Set HP',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [1, 3, 5, 10].map((hp) {
              return GestureDetector(
                onTap: () {
                  bloc.add(DevSetHp(hp: hp));
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.redAccent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '$hp HP',
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  (String, IconData, Color) _powerUpInfo(PowerUpType type) {
    return switch (type) {
      PowerUpType.scanner => ('Scanner', Icons.radar, const Color(0xFF00E5FF)),
      PowerUpType.shield => ('Shield', Icons.shield, const Color(0xFF448AFF)),
      PowerUpType.medkit => ('Medkit', Icons.favorite, const Color(0xFF69F0AE)),
      PowerUpType.magnet => (
        'Magnet',
        Icons.attractions,
        const Color(0xFFE040FB),
      ),
      PowerUpType.doubleScore => (
        '×2 Score',
        Icons.star,
        const Color(0xFFFFD740),
      ),
    };
  }
}

/// Animated mine hit flash with red vignette effect
class _MineHitFlash extends StatefulWidget {
  const _MineHitFlash();

  @override
  State<_MineHitFlash> createState() => _MineHitFlashState();
}

class _MineHitFlashState extends State<_MineHitFlash>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flash;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flash = Tween(
      begin: 0.4,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flash,
      builder: (context, _) {
        return IgnorePointer(
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Colors.transparent,
                  AppColors.error.withValues(alpha: _flash.value * 0.8),
                ],
                radius: 0.9,
              ),
            ),
            // Also add a full-screen tint that fades
            child: Container(
              color: AppColors.error.withValues(alpha: _flash.value * 0.15),
            ),
          ),
        );
      },
    );
  }
}
