import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/classic_config.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';
import '../widgets/game_board.dart';
import '../widgets/game_hud.dart';
import '../widgets/game_onboarding_overlay.dart';
import '../widgets/inventory_bar.dart';
import '../widgets/loot_popup.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/run_over_sheet.dart';
import '../widgets/zone_transition_overlay.dart';

@RoutePage()
class GamePage extends StatelessWidget {
  final int? seed;
  final bool isDailyChallenge;
  final bool resumeSaved;
  final ClassicSize? classicSize;
  final DateTime? dailyChallengeDate;

  const GamePage({
    super.key,
    this.seed,
    this.isDailyChallenge = false,
    this.resumeSaved = false,
    this.classicSize,
    this.dailyChallengeDate,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = getIt<GameBloc>();
        if (resumeSaved) {
          bloc.add(const ResumeSavedGame());
        } else if (isDailyChallenge) {
          bloc.add(StartDailyChallenge(date: dailyChallengeDate ?? DateTime.now()));
        } else {
          bloc.add(StartRun(seed: seed, classicSize: classicSize));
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

class _GamePageBodyState extends State<_GamePageBody> {
  late bool _tapToChoose =
      FlagModeService.instance.mode == FlagMode.tapToChoose;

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
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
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
                      // Hide inventory bar in classic mode
                      BlocBuilder<GameBloc, GameState>(
                        buildWhen: (prev, curr) =>
                            prev.isClassicMode != curr.isClassicMode,
                        builder: (context, state) {
                          if (state.isClassicMode) {
                            return const SizedBox.shrink();
                          }
                          return const InventoryBar();
                        },
                      ),
                      // Flag mode toggle + Pause button
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Flag mode toggle
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _tapToChoose = !_tapToChoose;
                                  FlagModeService.instance.setMode(
                                    _tapToChoose
                                        ? FlagMode.tapToChoose
                                        : FlagMode.longPress,
                                  );
                                });
                                // Show explanatory toast
                                ScaffoldMessenger.of(context)
                                  ..clearSnackBars()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(
                                            _tapToChoose
                                                ? Icons.touch_app_rounded
                                                : Icons.back_hand_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              _tapToChoose
                                                  ? 'Tap mode: tap a cell to choose reveal or flag'
                                                  : 'Hold mode: tap to reveal, hold to flag',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      backgroundColor:
                                          AppColors.surface.withValues(
                                        alpha: 0.95,
                                      ),
                                      duration:
                                          const Duration(milliseconds: 2000),
                                      margin: const EdgeInsets.only(
                                        bottom: 100,
                                        left: 24,
                                        right: 24,
                                      ),
                                    ),
                                  );
                              },
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.5,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.cardBorder.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _tapToChoose
                                          ? Icons.touch_app_rounded
                                          : Icons.back_hand_rounded,
                                      size: 16,
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      _tapToChoose
                                          ? 'TAP to choose'
                                          : 'HOLD to flag',
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Pause button
                            GestureDetector(
                              onTap: () => context.read<GameBloc>().add(
                                const PauseGame(),
                              ),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.5,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.cardBorder.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Icon(
                                  Icons.pause_rounded,
                                  size: 18,
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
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

            // In-game onboarding (first-time popup)
            const GameOnboardingOverlay(),

            // Overlay layers (only rebuild when overlay state changes)
            Positioned.fill(
              child: BlocBuilder<GameBloc, GameState>(
                buildWhen: (prev, curr) =>
                    prev.showMineHitOverlay != curr.showMineHitOverlay ||
                    prev.showZoneTransition != curr.showZoneTransition ||
                    prev.pendingLoot != curr.pendingLoot ||
                    prev.status != curr.status ||
                    prev.lastRunSummary != curr.lastRunSummary,
                builder: (context, state) {
                  return Stack(
                    children: [
                      // Mine hit flash overlay with animated vignette
                      if (state.showMineHitOverlay)
                        const Positioned.fill(child: _MineHitFlash()),

                      // Zone transition overlay
                      if (state.showZoneTransition)
                        Positioned.fill(
                          child: ZoneTransitionOverlay(
                            zone: state.transitionZone,
                          ),
                        ),

                      // Loot popup
                      if (state.pendingLoot != null)
                        Positioned.fill(
                          child: LootPopup(
                            loot: state.pendingLoot!,
                            coinAmount: state.pendingLoot == LootType.coins
                                ? BiomeConfig.coinValueForZone(
                                    state.player.deepestZone)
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
                            onRestart: () =>
                                context.read<GameBloc>().add(const RetryRun()),
                            onSettings: () =>
                                context.router.push(const SettingsRoute()),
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
                            onRetry: () =>
                                context.read<GameBloc>().add(const RetryRun()),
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
          ],
        ),
      ),
    );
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
