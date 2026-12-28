import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:flutter/foundation.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/rate_app_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../achievements/data/datasources/achievements_local_datasource.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../daily_challenge/data/datasources/daily_challenge_local_datasource.dart';
import '../../../daily_challenge/data/datasources/weekly_challenge_local_datasource.dart';
import '../../../daily_challenge/domain/daily_challenge_pool.dart';
import '../../../daily_challenge/domain/weekly_challenge_pool.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../../quests/data/datasources/daily_quests_local_datasource.dart';
import '../../../upgrades/data/datasources/upgrades_local_datasource.dart';
import '../../../leaderboard/domain/entities/leaderboard_entry.dart'
    as lb;
import '../../../leaderboard/domain/repositories/leaderboard_repository.dart';
import '../../../statistics/data/datasources/statistics_local_datasource.dart';
import '../../data/datasources/game_save_datasource.dart';
import '../../domain/engine/game_engine.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/cell.dart';
import '../../domain/entities/chunk.dart';
import '../../domain/entities/classic_config.dart';
import '../../domain/entities/hardcore_biome.dart';
import '../../domain/entities/player_state.dart';
import '../../domain/entities/power_up.dart';
import '../../domain/entities/run_boost.dart';
import '../../domain/entities/run_summary.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';
import '../../../../app/di.dart';
import 'game_event.dart';
import 'game_state.dart';

@injectable
class GameBloc extends Bloc<GameEvent, GameState> {
  final SoundService _soundService;
  final StatisticsLocalDataSource _statsSource;
  final AchievementsLocalDataSource _achievementsSource;
  final DailyChallengeLocalDataSource _dailyChallengeSource;
  final WeeklyChallengeLocalDataSource _weeklyChallengeSource;
  final GameSaveDataSource _gameSaveSource;
  final LeaderboardRepository _leaderboardRepository;
  final AuthRepository _authRepository;
  final CoinsLocalDataSource _coinsSource;
  final UpgradesLocalDataSource _upgradesSource;
  final DailyQuestsLocalDataSource _dailyQuestsSource;
  final AdService _adService;
  final AnalyticsService _analyticsService;
  final NotificationService _notificationService;
  Timer? _mineHitTimer;
  Timer? _zoneTransitionTimer;
  Timer? _biomeClearedTimer;
  bool _hasRecordedRunEnd = false;
  bool _hasDoubledRunCoins = false;

  GameBloc(
    this._soundService,
    this._statsSource,
    this._achievementsSource,
    this._dailyChallengeSource,
    this._weeklyChallengeSource,
    this._gameSaveSource,
    this._leaderboardRepository,
    this._authRepository,
    this._coinsSource,
    this._upgradesSource,
    this._dailyQuestsSource,
    this._adService,
    this._analyticsService,
    this._notificationService,
  ) : super(const GameState()) {
    on<StartRun>(_onStartRun);
    on<StartHardcoreRun>(_onStartHardcoreRun);
    on<StartDailyChallenge>(_onStartDailyChallenge);
    on<StartWeeklyChallenge>(_onStartWeeklyChallenge);
    on<ResumeSavedGame>(_onResumeSavedGame);
    on<RevealCell>(_onRevealCell);
    on<ChordReveal>(_onChordReveal);
    on<ToggleFlag>(_onToggleFlag);
    on<PanViewport>(_onPanViewport);
    on<ZoomViewport>(_onZoomViewport);
    on<SetViewport>(_onSetViewport);
    on<ActivatePowerUp>(_onActivatePowerUp);
    on<UsePowerUpOnCell>(_onUsePowerUpOnCell);
    on<DismissLootPopup>(_onDismissLootPopup);
    on<CollectLoot>(_onCollectLoot);
    on<ContinuePlaying>(_onContinuePlaying);
    on<PauseGame>(_onPause);
    on<ResumeGame>(_onResume);
    on<RetryRun>(_onRetry);
    on<QuitRun>(_onQuitRun);
    on<DismissMineHitOverlay>(_onDismissMineHit);
    on<DismissZoneTransition>(_onDismissZoneTransition);
    on<DismissBiomeCleared>(_onDismissBiomeCleared);
    on<SaveGame>(_onSaveGame);
    on<DevAddPowerUp>(_onDevAddPowerUp);
    on<DevSetHp>(_onDevSetHp);
    on<ClearPendingToast>(
      (event, emit) => emit(state.copyWith(pendingToast: null)),
    );
    on<ShowToast>(
      (event, emit) => emit(state.copyWith(pendingToast: event.message)),
    );
    on<DoubleRunCoins>(_onDoubleRunCoins);
  }

  @override
  Future<void> close() async {
    _mineHitTimer?.cancel();
    _zoneTransitionTimer?.cancel();
    _biomeClearedTimer?.cancel();

    // Finalize deferred run-end recording if user closed without retrying/quitting
    if (state.status == GameStatus.runOver &&
        !_hasRecordedRunEnd &&
        state.lastRunSummary != null) {
      await _recordRunEnd(state.lastRunSummary!, state.player, showAd: false);
    }

    // Auto-save on bloc dispose if game is still in progress
    if ((state.status == GameStatus.playing ||
            state.status == GameStatus.paused) &&
        state.board != null) {
      try {
        await _gameSaveSource.saveGame(
          seed: state.seed,
          isDailyChallenge: state.isDailyChallenge,
          isWeeklyChallenge: state.isWeeklyChallenge,
          isHardcoreMode: state.isHardcoreMode,
          classicSize: state.classicSize,
          runStartTime: state.runStartTime ?? DateTime.now(),
          canContinue: state.canContinue,
          continueCount: state.continueCount,
          player: state.player,
          board: state.board!,
        );
      } catch (_) {
        try {
          await _gameSaveSource.saveGame(
            seed: state.seed,
            isDailyChallenge: state.isDailyChallenge,
            isWeeklyChallenge: state.isWeeklyChallenge,
            isHardcoreMode: state.isHardcoreMode,
            classicSize: state.classicSize,
            runStartTime: state.runStartTime ?? DateTime.now(),
            canContinue: state.canContinue,
            continueCount: state.continueCount,
            player: state.player,
            board: state.board!,
          );
        } catch (e) {
          debugPrint('GameBloc.close: save failed after retry: $e');
        }
      }
    }

    return super.close();
  }

  // ─── START / RESUME ───────────────────────────────────────────

  void _onStartRun(StartRun event, Emitter<GameState> emit) {
    _hasRecordedRunEnd = false;
    _hasDoubledRunCoins = false;
    final seed = event.seed ?? Random().nextInt(999999999);
    final classicSize = event.classicSize;

    final Board board;
    PlayerState player;

    if (classicSize != null && classicSize != ClassicSize.unlimited) {
      // Finite classic board — pure minesweeper, no upgrades
      GameEngine.setLootChanceMultiplier(1.0);
      final config = ClassicConfig.fromSize(classicSize);
      board = GameEngine.createClassicBoard(
        seed,
        config.rows,
        config.cols,
        config.mineCount,
      );
      player = PlayerState(hp: config.lives, maxHp: config.lives);
    } else if (classicSize == ClassicSize.unlimited) {
      GameEngine.setLootChanceMultiplier(1.0);
      board = GameEngine.createBoard(seed);
      player = const PlayerState();
    } else {
      // Endless adventure mode — apply permanent upgrades
      GameEngine.setLootChanceMultiplier(_upgradesSource.lootChanceMultiplier);
      board = GameEngine.createBoard(seed);
      final startHp = 3 + _upgradesSource.bonusStartingHp;
      player = PlayerState(hp: startHp, maxHp: startHp);
    }

    // Apply pre-run boosts
    player = _applyBoosts(player, event.boosts, event.hasCoinMultiplier);

    _soundService.play(GameSound.buttonTap);
    _soundService.playBiomeAmbient(1);
    _statsSource.recordRunPlayed();
    _gameSaveSource.deleteSave();

    final mode = classicSize != null ? 'classic' : 'endless';
    _analyticsService.logRunStarted(
      mode: mode,
      seed: seed,
      classicSize: classicSize?.name,
    );

    emit(
      GameState(
        status: GameStatus.playing,
        board: board,
        player: player,
        seed: seed,
        runStartTime: DateTime.now(),
        canContinue: true,
        classicSize: classicSize,
      ),
    );
  }

  void _onStartHardcoreRun(StartHardcoreRun event, Emitter<GameState> emit) {
    _hasRecordedRunEnd = false;
    _hasDoubledRunCoins = false;
    GameEngine.setLootChanceMultiplier(1.0);
    final seed = event.seed ?? Random().nextInt(999999999);
    final board = GameEngine.createBoard(
      seed,
      overrideBiomeResolver: HardcoreBiome.forZone,
    );
    const player = PlayerState(hp: 1, maxHp: 1);

    _soundService.play(GameSound.buttonTap);
    _soundService.playBiomeAmbient(1);
    _statsSource.recordRunPlayed();
    _gameSaveSource.deleteSave();

    _analyticsService.logRunStarted(mode: 'hardcore', seed: seed);

    emit(
      GameState(
        status: GameStatus.playing,
        board: board,
        player: player,
        seed: seed,
        runStartTime: DateTime.now(),
        canContinue: false,
        isHardcoreMode: true,
      ),
    );
  }

  PlayerState _applyBoosts(PlayerState player, List<RunBoostType> boosts, bool hasCoinMultiplier) {
    var p = player;
    for (final boost in boosts) {
      switch (boost) {
        case RunBoostType.scanner:
          p = p.copyWith(powerUps: [...p.powerUps, const PowerUp(type: PowerUpType.scanner)]);
        case RunBoostType.shield:
          p = p.copyWith(shieldActive: true);
        case RunBoostType.medkit:
          p = p.copyWith(powerUps: [...p.powerUps, const PowerUp(type: PowerUpType.medkit)]);
        case RunBoostType.doubleScore:
          p = p.copyWith(doubleScoreRemaining: 25);
      }
    }
    if (hasCoinMultiplier) {
      p = p.copyWith(coinMultiplier: 2);
    }
    return p;
  }

  void _onStartDailyChallenge(
    StartDailyChallenge event,
    Emitter<GameState> emit,
  ) {
    // Block replay if today's challenge is already completed
    if (_dailyChallengeSource.hasCompletedToday()) return;

    _hasRecordedRunEnd = false;
    _hasDoubledRunCoins = false;
    GameEngine.setLootChanceMultiplier(1.0);
    final date = event.date;
    final seed = GameEngine.dailySeed(date);
    final board = GameEngine.createBoard(seed);
    final goal = getTodayChallenge(date);

    _statsSource.recordRunPlayed();

    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    _analyticsService.logDailyStarted(
      date: dateStr,
      goalType: goal.type.name,
      goalTarget: goal.target,
    );

    emit(
      GameState(
        status: GameStatus.playing,
        board: board,
        player: const PlayerState(),
        seed: seed,
        isDailyChallenge: true,
        dailyChallengeGoal: goal,
        dailyChallengeDate: date,
        dailyCellsTarget: goal.target,
        runStartTime: DateTime.now(),
        canContinue: true,
      ),
    );
  }

  void _onStartWeeklyChallenge(
    StartWeeklyChallenge event,
    Emitter<GameState> emit,
  ) {
    // Block replay if this week's challenge is already completed
    if (_weeklyChallengeSource.hasCompletedThisWeek()) return;

    _hasRecordedRunEnd = false;
    _hasDoubledRunCoins = false;
    GameEngine.setLootChanceMultiplier(1.0);
    final date = event.date;
    final seed = weeklySeed(date);
    final board = GameEngine.createBoard(seed);
    final goal = getThisWeekChallenge(date);

    _statsSource.recordRunPlayed();

    final weekKey = '${date.year}-W${weekNumber(date).toString().padLeft(2, '0')}';
    _analyticsService.logWeeklyStarted(
      week: weekKey,
      goalType: goal.type.name,
      goalTarget: goal.target,
    );

    emit(
      GameState(
        status: GameStatus.playing,
        board: board,
        player: const PlayerState(),
        seed: seed,
        isWeeklyChallenge: true,
        weeklyChallengeGoal: goal,
        weeklyChallengeDate: date,
        runStartTime: DateTime.now(),
        canContinue: true,
      ),
    );
  }

  Future<void> _onResumeSavedGame(ResumeSavedGame event, Emitter<GameState> emit) async {
    GameSaveState? save;
    try {
      save = _gameSaveSource.loadGame();
    } on SaveIncompatibleException {
      // Enum corruption detected — save is preserved but run cannot continue (D-10)
      emit(const GameState(
        pendingToast: 'Save incompatible — starting fresh',
      ));
      return;
    }
    if (save == null) {
      add(StartRun());
      return;
    }

    // Version mismatch guard (D-03): graceful end-run with partial score
    if (save.generatorVersion != GameEngine.generatorVersion) {
      _gameSaveSource.deleteSave();

      // Create run summary from save data (cannot use _createRunSummary
      // because state is still idle — no runStartTime, seed, etc.)
      final duration = DateTime.now().difference(save.runStartTime);
      final currentBest = _statsSource.getStats().highestScore;
      final isNewBest = save.player.score > currentBest;
      int totalCoins = save.player.coinsEarned;
      totalCoins += save.player.score ~/ 20;
      // No completion bonus — this is not a real completion

      final summary = RunSummary(
        finalScore: save.player.score,
        cellsRevealed: save.player.cellsRevealed,
        minesHit: save.player.minesHit,
        longestStreak: save.player.longestStreak,
        deepestZone: save.player.deepestZone,
        lootCollected: save.player.lootCollected,
        coinsEarned: totalCoins,
        runDuration: duration,
        timestamp: DateTime.now(),
        seed: save.seed,
        isNewBest: isNewBest,
        isDailyChallenge: save.isDailyChallenge,
        isCompleted: false,
      );

      await _recordRunEnd(summary, save.player);

      emit(
        GameState(
          status: GameStatus.runOver,
          lastRunSummary: summary,
          pendingToast: 'Map generation improved — your run has ended.',
        ),
      );
      return;
    }

    _hasRecordedRunEnd = false;
    _hasDoubledRunCoins = false;
    _soundService.playBiomeAmbient(save.player.deepestZone);
    _analyticsService.logRunResumed();

    // For saved daily/weekly challenges, derive the date to stay consistent
    final dailyDate = save.isDailyChallenge ? DateTime.now() : null;
    final goal = save.isDailyChallenge && dailyDate != null
        ? getTodayChallenge(dailyDate)
        : null;
    final weeklyDate = save.isWeeklyChallenge ? DateTime.now() : null;
    final weeklyGoal = save.isWeeklyChallenge && weeklyDate != null
        ? getThisWeekChallenge(weeklyDate)
        : null;

    emit(
      GameState(
        status: GameStatus.playing,
        board: save.board,
        player: save.player,
        seed: save.seed,
        isDailyChallenge: save.isDailyChallenge,
        isWeeklyChallenge: save.isWeeklyChallenge,
        isHardcoreMode: save.isHardcoreMode,
        classicSize: save.classicSize,
        dailyChallengeGoal: goal,
        dailyChallengeDate: dailyDate,
        dailyCellsTarget: goal?.target ?? 0,
        weeklyChallengeGoal: weeklyGoal,
        weeklyChallengeDate: weeklyDate,
        runStartTime: save.runStartTime,
        canContinue: save.canContinue,
        continueCount: save.continueCount,
      ),
    );

    _gameSaveSource.deleteSave();
  }

  // ─── REVEAL LOGIC ─────────────────────────────────────────────

  Future<void> _onRevealCell(RevealCell event, Emitter<GameState> emit) async {
    if (state.status != GameStatus.playing || state.board == null) return;

    if (state.targetingPowerUp != null) {
      add(UsePowerUpOnCell(row: event.row, col: event.col));
      return;
    }

    // Prevent revealing cells outside finite board bounds
    if (!GameEngine.isInBounds(state.board!, event.row, event.col)) return;

    // Prevent revealing cells far from explored area (infinite mode only)
    if (!_isCellReachable(event.row, event.col)) {
      emit(state.copyWith(pendingToast: 'Too far \u2014 expand from nearby cells'));
      return;
    }

    final (
      newBoard,
      newPlayer,
      revealedCells,
      pickedLoot,
    ) = GameEngine.revealCell(
      state.board!,
      state.player,
      event.row,
      event.col,
      state.seed,
    );

    if (revealedCells.isEmpty) return;

    final wasDetonation = revealedCells.any(
      (c) => c.state == CellState.detonated,
    );

    if (wasDetonation) {
      // ── Phase 3: Hidden — first mine on very first tap ──
      if (state.player.cellsRevealed == 0) {
        await _achievementsSource.updateProgress('secret_first_mine', 1);
      }
      // ── Phase 3: Hidden — streak of 50+ broken by a mine ──
      if (state.player.streak >= 50) {
        await _achievementsSource.updateProgress('secret_streak_break', 1);
      }
      await _handleDetonation(newBoard, newPlayer, revealedCells, emit);
      return;
    }

    await _emitSafeReveal(newBoard, newPlayer, revealedCells, pickedLoot, emit);
  }

  Future<void> _onChordReveal(ChordReveal event, Emitter<GameState> emit) async {
    if (state.status != GameStatus.playing || state.board == null) return;

    final (
      newBoard,
      newPlayer,
      revealedCells,
      pickedLoot,
    ) = GameEngine.chordReveal(
      state.board!,
      state.player,
      event.row,
      event.col,
      state.seed,
    );

    if (revealedCells.isEmpty) return;

    final wasDetonation = revealedCells.any(
      (c) => c.state == CellState.detonated,
    );

    if (wasDetonation) {
      if (state.player.streak >= 50) {
        await _achievementsSource.updateProgress('secret_streak_break', 1);
      }
      await _handleDetonation(newBoard, newPlayer, revealedCells, emit);
      return;
    }

    await _emitSafeReveal(newBoard, newPlayer, revealedCells, pickedLoot, emit);
  }

  /// Shared safe-reveal handling for both revealCell and chordReveal
  Future<void> _emitSafeReveal(
    dynamic newBoard,
    PlayerState newPlayer,
    List<Cell> revealedCells,
    LootType? pickedLoot,
    Emitter<GameState> emit,
  ) async {
    if (revealedCells.length > 1) {
      _soundService.play(GameSound.cascadeReveal);
    } else {
      _soundService.play(GameSound.cellReveal);
    }

    if (newPlayer.streak > 0 && newPlayer.streak % 5 == 0) {
      _soundService.play(GameSound.streakMilestone);
      _analyticsService.logStreakMilestone(streak: newPlayer.streak);
    }

    final oldZone = state.player.deepestZone;
    final newZone = newPlayer.deepestZone;
    bool zoneTransition = newZone > oldZone && !state.isFiniteBoard;

    GameState newState = state.copyWith(board: newBoard, player: newPlayer);

    if (zoneTransition) {
      _soundService.play(GameSound.zoneEnter);
      _soundService.playBiomeAmbient(newZone);
      _analyticsService.logZoneEntered(
        zone: newZone,
        hp: newPlayer.hp,
        score: newPlayer.score,
      );
      // Suppress biome-cleared popup for Zone 0 and Zone 1 (both are Grasslands) per D-06
      final shouldShowBiomeCleared = oldZone > 1;
      // Show biome-cleared celebration for the zone the player just left,
      // then after a delay show the zone transition for the new zone.
      newState = newState.copyWith(
        showBiomeCleared: shouldShowBiomeCleared,
        clearedBiomeZone: shouldShowBiomeCleared ? oldZone : 0,
        showZoneTransition: true,
        transitionZone: newZone,
      );
      if (shouldShowBiomeCleared) {
        // Compute biome stats from current board state
        int biomeCells = 0;
        int biomeMines = 0;
        final board = newState.board;
        if (board != null) {
          for (final chunk in board.chunks.values) {
            for (final row in chunk.cells) {
              for (final cell in row) {
                if (cell.biomeZone == oldZone) {
                  if (cell.state == CellState.revealed) biomeCells++;
                  if (cell.state == CellState.detonated) biomeMines++;
                }
              }
            }
          }
        }
        // Compute time in biome (elapsed seconds since run start — approximation)
        final biomeTimeSeconds = newState.runStartTime != null
            ? DateTime.now().difference(newState.runStartTime!).inSeconds
            : 0;

        newState = newState.copyWith(
          clearedBiomeCells: biomeCells,
          clearedBiomeMines: biomeMines,
          clearedBiomeTimeSeconds: biomeTimeSeconds,
        );

        // ── Phase 3: Biome-clear exploration achievements ──
        // Per-biome clear achievements
        switch (oldZone) {
          case 2:
            await _achievementsSource.updateProgress('clear_dustlands', 1);
          case 3:
            await _achievementsSource.updateProgress('clear_crystal_caves', 1);
          case 4:
            await _achievementsSource.updateProgress('clear_magma_fields', 1);
          case 5:
            await _achievementsSource.updateProgress('clear_the_abyss', 1);
        }
        // Cumulative biome clear counter (use current achievement progress + 1)
        final allAchs = _achievementsSource.getAchievements();
        final idx5 = allAchs.indexWhere((a) => a.id == 'clear_5_biomes');
        if (idx5 >= 0) {
          final nextCount = allAchs[idx5].progress + 1;
          await _achievementsSource.updateProgress('clear_5_biomes', nextCount);
          await _achievementsSource.updateProgress('clear_10_biomes', nextCount);
        }

        // ── Phase 3: Hidden — fast Zone 2 achievement ──
        if (newZone >= 2 && newState.runStartTime != null) {
          final elapsed = DateTime.now().difference(newState.runStartTime!);
          if (elapsed.inMinutes < 2) {
            await _achievementsSource.updateProgress('secret_fast_zone2', 1);
          }
        }

        _biomeClearedTimer?.cancel();
        _biomeClearedTimer = Timer(const Duration(milliseconds: 1800), () {
          if (!isClosed) add(const DismissBiomeCleared());
        });
      }
      _zoneTransitionTimer?.cancel();
      _zoneTransitionTimer = Timer(const Duration(milliseconds: 4000), () {
        if (!isClosed) add(const DismissZoneTransition());
      });
    }

    if (pickedLoot != null && !state.isVanillaMode) {
      _soundService.play(GameSound.lootPickup);
      newState = newState.copyWith(pendingLoot: pickedLoot);
      // ── Phase 3: Hidden — hoarder (3+ power-ups in inventory simultaneously) ──
      if (newPlayer.powerUps.length >= 3) {
        await _achievementsSource.updateProgress('secret_hoarder', 1);
      }
    }

    // Check daily challenge completion
    if (_isDailyChallengeComplete(newPlayer)) {
      final summary = _createRunSummary(newPlayer, isCompleted: true);
      await _recordRunEnd(summary, newPlayer);
      _gameSaveSource.deleteSave();
      emit(
        newState.copyWith(status: GameStatus.runOver, lastRunSummary: summary),
      );
      return;
    }

    // Check weekly challenge completion
    if (_isWeeklyChallengeComplete(newPlayer)) {
      final summary = _createRunSummary(newPlayer, isCompleted: true);
      await _recordRunEnd(summary, newPlayer);
      _gameSaveSource.deleteSave();
      emit(
        newState.copyWith(status: GameStatus.runOver, lastRunSummary: summary),
      );
      return;
    }

    // Check classic finite board win condition
    if (_isClassicBoardCleared(newPlayer)) {
      final summary = _createRunSummary(newPlayer, isCompleted: true);
      await _recordRunEnd(summary, newPlayer);
      _gameSaveSource.deleteSave();
      emit(
        newState.copyWith(status: GameStatus.runOver, lastRunSummary: summary),
      );
      return;
    }

    emit(newState);
  }

  /// Shared detonation handling
  Future<void> _handleDetonation(
    dynamic newBoard,
    PlayerState newPlayer,
    List<Cell> revealedCells,
    Emitter<GameState> emit,
  ) async {
    _soundService.play(GameSound.mineExplosion);
    _analyticsService.logMineHit(
      zone: newPlayer.deepestZone,
      remainingHp: newPlayer.hp,
      streak: state.player.streak, // streak before reset
    );

    final detonatedCell = revealedCells.firstWhere(
      (c) => c.state == CellState.detonated,
      orElse: () => revealedCells.first,
    );

    if (newPlayer.hp <= 0) {
      _soundService.play(GameSound.runOver);
      final summary = _createRunSummary(newPlayer);
      // Defer recording when the player can still continue via ad or Pro perk,
      // preventing double-counting coins/stats and avoiding an interstitial ad
      // colliding with the Continue button.
      if (!state.canContinue) {
        await _recordRunEnd(summary, newPlayer);
      }
      _gameSaveSource.deleteSave();
      emit(
        state.copyWith(
          status: GameStatus.runOver,
          board: newBoard,
          player: newPlayer,
          lastDetonatedCell: detonatedCell,
          showMineHitOverlay: true,
          lastRunSummary: summary,
        ),
      );
      return;
    }

    // Mine hit but alive
    emit(
      state.copyWith(
        board: newBoard,
        player: newPlayer,
        lastDetonatedCell: detonatedCell,
        showMineHitOverlay: true,
      ),
    );

    _mineHitTimer?.cancel();
    _mineHitTimer = Timer(const Duration(milliseconds: 800), () {
      if (!isClosed) add(const DismissMineHitOverlay());
    });
  }

  // ─── OVERLAY DISMISSALS ───────────────────────────────────────

  void _onDismissMineHit(DismissMineHitOverlay event, Emitter<GameState> emit) {
    if (state.showMineHitOverlay) {
      emit(state.copyWith(showMineHitOverlay: false, lastDetonatedCell: null));
    }
  }

  void _onDismissZoneTransition(
    DismissZoneTransition event,
    Emitter<GameState> emit,
  ) {
    if (state.showZoneTransition) {
      emit(state.copyWith(showZoneTransition: false));
    }
  }

  void _onDismissBiomeCleared(
    DismissBiomeCleared event,
    Emitter<GameState> emit,
  ) {
    if (state.showBiomeCleared) {
      emit(state.copyWith(showBiomeCleared: false));
    }
  }

  // ─── FLAG / PAN / ZOOM ────────────────────────────────────────

  Future<void> _onToggleFlag(ToggleFlag event, Emitter<GameState> emit) async {
    if (state.status != GameStatus.playing || state.board == null) return;

    // Prevent flagging cells outside finite board bounds
    if (!GameEngine.isInBounds(state.board!, event.row, event.col)) return;

    // Prevent flagging cells far from explored area
    if (!_isCellReachable(event.row, event.col)) return;

    final (newBoard, newPlayer) = GameEngine.toggleFlag(
      state.board!,
      state.player,
      event.row,
      event.col,
      state.seed,
    );

    _soundService.play(GameSound.flagPlace);

    // Check daily challenge completion (for correctFlags goals)
    if (_isDailyChallengeComplete(newPlayer)) {
      final summary = _createRunSummary(newPlayer, isCompleted: true);
      await _recordRunEnd(summary, newPlayer);
      _gameSaveSource.deleteSave();
      emit(
        state.copyWith(
          board: newBoard,
          player: newPlayer,
          status: GameStatus.runOver,
          lastRunSummary: summary,
        ),
      );
      return;
    }

    // Check weekly challenge completion (for correctFlags goals)
    if (_isWeeklyChallengeComplete(newPlayer)) {
      final summary = _createRunSummary(newPlayer, isCompleted: true);
      await _recordRunEnd(summary, newPlayer);
      _gameSaveSource.deleteSave();
      emit(
        state.copyWith(
          board: newBoard,
          player: newPlayer,
          status: GameStatus.runOver,
          lastRunSummary: summary,
        ),
      );
      return;
    }

    emit(state.copyWith(board: newBoard, player: newPlayer));
  }

  void _onPanViewport(PanViewport event, Emitter<GameState> emit) {
    if (state.board == null) return;
    emit(
      state.copyWith(
        board: state.board!.copyWith(
          viewportX: state.board!.viewportX + event.dx,
          viewportY: state.board!.viewportY + event.dy,
        ),
      ),
    );
  }

  void _onZoomViewport(ZoomViewport event, Emitter<GameState> emit) {
    if (state.board == null) return;
    final newZoom = (state.board!.zoomLevel + event.zoomDelta).clamp(0.5, 2.0);
    emit(state.copyWith(board: state.board!.copyWith(zoomLevel: newZoom)));
  }

  void _onSetViewport(SetViewport event, Emitter<GameState> emit) {
    if (state.board == null) return;
    var board = state.board!.copyWith(
      viewportX: event.viewportX,
      viewportY: event.viewportY,
      zoomLevel: event.zoomLevel.clamp(0.5, 2.0),
      screenWidth: event.screenWidth > 0
          ? event.screenWidth
          : state.board!.screenWidth,
      screenHeight: event.screenHeight > 0
          ? event.screenHeight
          : state.board!.screenHeight,
    );

    // Prune far-away chunks to prevent unbounded memory growth.
    // Keep chunks within ~5 chunk-widths of the viewport center.
    if (!state.isFiniteBoard && board.chunks.length > 40) {
      board = _pruneDistantChunks(board);
    }

    emit(state.copyWith(board: board));
  }

  /// Remove chunks far from the current viewport center to cap memory.
  /// Never prunes chunks that contain revealed, flagged, or detonated cells
  /// — only untouched (all-unrevealed) chunks are eligible for removal.
  Board _pruneDistantChunks(Board board) {
    const effectiveSize = 42.0; // cellSize + gap
    const cs = GameEngine.chunkSize;
    final centerWorldX = board.viewportX +
        board.screenWidth / (2 * board.zoomLevel);
    final centerWorldY = board.viewportY +
        board.screenHeight / (2 * board.zoomLevel);
    final centerChunkX = (centerWorldY / (effectiveSize * cs)).floor();
    final centerChunkY = (centerWorldX / (effectiveSize * cs)).floor();

    const maxChunkDist = 5;
    final pruned = Map<String, Chunk>.from(board.chunks);
    pruned.removeWhere((key, chunk) {
      final parts = key.split(',');
      if (parts.length != 2) return false;
      final cx = int.tryParse(parts[0]) ?? 0;
      final cy = int.tryParse(parts[1]) ?? 0;
      final dx = (cx - centerChunkX).abs();
      final dy = (cy - centerChunkY).abs();
      if (dx <= maxChunkDist && dy <= maxChunkDist) return false;

      // Keep chunks that have any player-interacted cells
      for (final row in chunk.cells) {
        for (final cell in row) {
          if (cell.state != CellState.unrevealed) return false;
        }
      }
      return true;
    });

    if (pruned.length == board.chunks.length) return board;
    return board.copyWith(
      chunks: Map.from(pruned),
    );
  }

  // ─── POWER-UPS ────────────────────────────────────────────────

  void _onActivatePowerUp(ActivatePowerUp event, Emitter<GameState> emit) {
    if (state.status != GameStatus.playing) return;
    final powerUps = state.player.powerUps;
    if (event.slotIndex >= powerUps.length) return;

    // Clear any pending toast from previous interaction
    if (state.pendingToast != null) {
      emit(state.copyWith(pendingToast: null));
    }

    // Guard: reject activation if already in targeting or executing phase (per D-04)
    if (state.powerUpPhase == PowerUpPhase.targeting ||
        state.powerUpPhase == PowerUpPhase.executing) {
      emit(state.copyWith(pendingToast: 'Complete the active boost first'));
      return;
    }

    final powerUp = powerUps[event.slotIndex];
    _analyticsService.logPowerUpActivated(
      type: powerUp.type.name,
      zone: state.player.deepestZone,
    );
    _dailyQuestsSource.recordPowerUpUsed();

    final isEndless = !state.isVanillaMode &&
        !state.isDailyChallenge &&
        !state.isWeeklyChallenge;

    switch (powerUp.type) {
      case PowerUpType.medkit:
        _soundService.play(GameSound.medkitHeal);
        // Cancel any active targeting mode before applying instant boost
        emit(state.copyWith(
          player: GameEngine.applyMedkit(state.player),
          targetingPowerUp: null,
          targetingSlotIndex: -1,
        ));
        return;
      case PowerUpType.shield:
        _soundService.play(GameSound.powerUpActivate);
        emit(state.copyWith(
          player: GameEngine.activateShield(state.player),
          targetingPowerUp: null,
          targetingSlotIndex: -1,
        ));
        return;
      case PowerUpType.doubleScore:
        _soundService.play(GameSound.powerUpActivate);
        emit(state.copyWith(
          player: GameEngine.activateDoubleScore(
            state.player,
            moves: isEndless ? _upgradesSource.doubleScoreMoves : 15,
          ),
          targetingPowerUp: null,
          targetingSlotIndex: -1,
        ));
        return;
      case PowerUpType.scanner:
      case PowerUpType.magnet:
        _soundService.play(GameSound.powerUpActivate);
        emit(
          state.copyWith(
            targetingPowerUp: powerUp.type,
            targetingSlotIndex: event.slotIndex,
            powerUpPhase: PowerUpPhase.targeting,
          ),
        );
        return;
    }
  }

  Future<void> _onUsePowerUpOnCell(
    UsePowerUpOnCell event,
    Emitter<GameState> emit,
  ) async {
    if (state.board == null || state.targetingPowerUp == null) return;
    _analyticsService.logPowerUpUsedOnCell(
      type: state.targetingPowerUp!.name,
      zone: state.player.deepestZone,
    );

    switch (state.targetingPowerUp!) {
      case PowerUpType.scanner:
        _soundService.play(GameSound.scannerSweep);
        final isEndless = !state.isVanillaMode &&
            !state.isDailyChallenge &&
            !state.isWeeklyChallenge;
        final (newBoard, scannedPlayer, _, foundLoot) =
            GameEngine.applyScannerPowerUp(
          state.board!,
          state.player,
          event.row,
          event.col,
          state.seed,
          radius: isEndless ? _upgradesSource.scannerRadius : 1,
          bonusScorePerCell:
              isEndless ? _upgradesSource.scannerBonusScorePerCell : 0,
        );
        var updatedPlayer = scannedPlayer;
        if (!state.isVanillaMode && foundLoot.isNotEmpty) {
          final maxSlots = _isPremium() ? 4 : 3;
          for (final loot in foundLoot) {
            updatedPlayer = GameEngine.addLootToInventory(
              updatedPlayer,
              loot,
              maxSlots: maxSlots,
            );
          }
        }
        final nextState = state.copyWith(
          board: newBoard,
          player: updatedPlayer,
          targetingPowerUp: null,
          targetingSlotIndex: -1,
          powerUpPhase: PowerUpPhase.idle,
        );
        if (_isDailyChallengeComplete(updatedPlayer) ||
            _isWeeklyChallengeComplete(updatedPlayer) ||
            _isClassicBoardCleared(updatedPlayer)) {
          final summary = _createRunSummary(updatedPlayer, isCompleted: true);
          await _recordRunEnd(summary, updatedPlayer);
          _gameSaveSource.deleteSave();
          emit(
            nextState.copyWith(
              status: GameStatus.runOver,
              lastRunSummary: summary,
            ),
          );
          return;
        }
        emit(nextState);
      case PowerUpType.magnet:
        _soundService.play(GameSound.magnetPulse);
        final (newBoard, newPlayer, _) = GameEngine.applyMagnetPowerUp(
          state.board!,
          state.player,
          event.row,
          event.col,
          state.seed,
        );
        emit(
          state.copyWith(
            board: newBoard,
            player: newPlayer,
            targetingPowerUp: null,
            targetingSlotIndex: -1,
            powerUpPhase: PowerUpPhase.idle,
          ),
        );
      default:
        emit(state.copyWith(
          targetingPowerUp: null,
          targetingSlotIndex: -1,
          powerUpPhase: PowerUpPhase.idle,
        ));
    }
  }

  // ─── LOOT ─────────────────────────────────────────────────────

  void _onDismissLootPopup(DismissLootPopup event, Emitter<GameState> emit) {
    emit(state.copyWith(pendingLoot: null));
  }

  void _onCollectLoot(CollectLoot event, Emitter<GameState> emit) {
    if (state.pendingLoot == null) return;
    _analyticsService.logLootCollected(
      lootType: state.pendingLoot!.name,
      zone: state.player.deepestZone,
    );
    final newPlayer = GameEngine.addLootToInventory(
      state.player,
      state.pendingLoot!,
      maxSlots: _isPremium() ? 4 : 3,
    );
    emit(state.copyWith(player: newPlayer, pendingLoot: null));
  }

  // ─── CONTINUE / PAUSE / RESUME / RETRY / QUIT ────────────────

  void _onContinuePlaying(ContinuePlaying event, Emitter<GameState> emit) {
    if (state.status != GameStatus.runOver) return;
    _analyticsService.logRunContinued(
      method: _isPremium() ? 'pro_free' : 'rewarded_ad',
    );
    emit(
      state.copyWith(
        status: GameStatus.playing,
        player: state.player.copyWith(hp: 1),
        canContinue: false,
        continueCount: state.continueCount + 1,
        lastRunSummary: null,
        showMineHitOverlay: false,
      ),
    );
  }

  Future<void> _onDoubleRunCoins(
    DoubleRunCoins event,
    Emitter<GameState> emit,
  ) async {
    if (state.status != GameStatus.runOver ||
        state.lastRunSummary == null ||
        _hasDoubledRunCoins) {
      return;
    }
    _hasDoubledRunCoins = true;
    final currentSummary = state.lastRunSummary!;
    final bonusCoins = currentSummary.coinsEarned;
    if (bonusCoins <= 0) return;

    if (!_hasRecordedRunEnd) {
      // Record the run first (without firing an interstitial over the sheet)
      await _recordRunEnd(currentSummary, state.player, showAd: false);
    }
    await _coinsSource.addCoins(bonusCoins);
    emit(
      state.copyWith(
        lastRunSummary: currentSummary.copyWith(
          coinsEarned: currentSummary.coinsEarned + bonusCoins,
        ),
        pendingToast: '+$bonusCoins bonus coins!',
      ),
    );
  }

  void _onPause(PauseGame event, Emitter<GameState> emit) {
    if (state.status != GameStatus.playing) return;
    _analyticsService.logRunPaused(
      score: state.player.score,
      zone: state.player.deepestZone,
    );
    emit(state.copyWith(status: GameStatus.paused));
  }

  void _onResume(ResumeGame event, Emitter<GameState> emit) {
    if (state.status != GameStatus.paused) return;
    emit(state.copyWith(status: GameStatus.playing));
  }

  Future<void> _onRetry(RetryRun event, Emitter<GameState> emit) async {
    _mineHitTimer?.cancel();
    _zoneTransitionTimer?.cancel();
    if (state.status == GameStatus.runOver &&
        !_hasRecordedRunEnd &&
        state.lastRunSummary != null) {
      await _recordRunEnd(state.lastRunSummary!, state.player);
    }
    _gameSaveSource.deleteSave();

    final mode = state.isDailyChallenge
        ? 'daily'
        : state.isWeeklyChallenge
            ? 'weekly'
            : state.isHardcoreMode
                ? 'hardcore'
                : state.classicSize != null
                    ? 'classic'
                    : 'endless';
    _analyticsService.logRunRetried(mode: mode);

    if (state.isDailyChallenge && state.dailyChallengeDate != null) {
      // Restart with the same date so seed and goal stay consistent
      add(StartDailyChallenge(date: state.dailyChallengeDate!));
    } else if (state.isWeeklyChallenge && state.weeklyChallengeDate != null) {
      add(StartWeeklyChallenge(date: state.weeklyChallengeDate!));
    } else if (state.isHardcoreMode) {
      add(const StartHardcoreRun());
    } else {
      add(StartRun(classicSize: state.classicSize));
    }
  }

  Future<void> _onQuitRun(QuitRun event, Emitter<GameState> emit) async {
    _mineHitTimer?.cancel();
    _zoneTransitionTimer?.cancel();
    _soundService.stopAmbient();

    if (state.status == GameStatus.playing || state.status == GameStatus.paused) {
      final duration = state.runStartTime != null
          ? DateTime.now().difference(state.runStartTime!).inSeconds
          : 0;
      final mode = state.isDailyChallenge
          ? 'daily'
          : state.isWeeklyChallenge
              ? 'weekly'
              : state.isHardcoreMode
                  ? 'hardcore'
                  : state.classicSize != null
                      ? 'classic'
                      : 'endless';
      _analyticsService.logRunQuit(
        mode: mode,
        score: state.player.score,
        duration: duration,
      );
    }

    if (state.status == GameStatus.runOver &&
        !_hasRecordedRunEnd &&
        state.lastRunSummary != null) {
      await _recordRunEnd(state.lastRunSummary!, state.player);
    }

    // Auto-save if game is still in progress
    if ((state.status == GameStatus.playing ||
            state.status == GameStatus.paused) &&
        state.board != null) {
      try {
        await _gameSaveSource.saveGame(
          seed: state.seed,
          isDailyChallenge: state.isDailyChallenge,
          isWeeklyChallenge: state.isWeeklyChallenge,
          isHardcoreMode: state.isHardcoreMode,
          classicSize: state.classicSize,
          runStartTime: state.runStartTime ?? DateTime.now(),
          canContinue: state.canContinue,
          continueCount: state.continueCount,
          player: state.player,
          board: state.board!,
        );
      } catch (_) {
        try {
          await _gameSaveSource.saveGame(
            seed: state.seed,
            isDailyChallenge: state.isDailyChallenge,
            isWeeklyChallenge: state.isWeeklyChallenge,
            isHardcoreMode: state.isHardcoreMode,
            classicSize: state.classicSize,
            runStartTime: state.runStartTime ?? DateTime.now(),
            canContinue: state.canContinue,
            continueCount: state.continueCount,
            player: state.player,
            board: state.board!,
          );
        } catch (e) {
          debugPrint('_onQuitRun: save failed after retry: $e');
        }
      }
    }

    emit(const GameState());
  }

  // ─── SAVE GAME ────────────────────────────────────────────────

  Future<void> _onSaveGame(SaveGame event, Emitter<GameState> emit) async {
    if (state.board == null ||
        state.status == GameStatus.idle ||
        state.status == GameStatus.runOver) {
      return;
    }

    await _gameSaveSource.saveGame(
      seed: state.seed,
      isDailyChallenge: state.isDailyChallenge,
      isWeeklyChallenge: state.isWeeklyChallenge,
      isHardcoreMode: state.isHardcoreMode,
      classicSize: state.classicSize,
      runStartTime: state.runStartTime ?? DateTime.now(),
      canContinue: state.canContinue,
      continueCount: state.continueCount,
      player: state.player,
      board: state.board!,
    );
  }

  // ─── DEV TOOLS ──────────────────────────────────────────────

  void _onDevAddPowerUp(DevAddPowerUp event, Emitter<GameState> emit) {
    if (!kDebugMode || state.status != GameStatus.playing) return;
    final newPowerUp = PowerUp(type: event.powerUpType);
    final powerUps = [...state.player.powerUps];
    if (powerUps.length >= 3) {
      powerUps.removeAt(0);
    }
    powerUps.add(newPowerUp);
    emit(state.copyWith(player: state.player.copyWith(powerUps: powerUps)));
  }

  void _onDevSetHp(DevSetHp event, Emitter<GameState> emit) {
    if (!kDebugMode || state.status != GameStatus.playing) return;
    final hp = event.hp.clamp(1, 10);
    emit(state.copyWith(
      player: state.player.copyWith(hp: hp, maxHp: max(hp, state.player.maxHp)),
    ));
  }

  // ─── HELPERS ──────────────────────────────────────────────────

  /// Check if a cell is reachable — it must be adjacent to an already-revealed
  /// cell or within the spawn safe zone (first click). This prevents players
  /// from clicking cells far away from their explored area.
  bool _isCellReachable(int row, int col) {
    // Finite boards don't use zone-gating
    if (state.isFiniteBoard) return true;

    final board = state.board!;

    // Zone gating still applies: can't skip zones
    final distance = GameEngine.cellDistanceToSpawn(
      row,
      col,
      board.spawnRow,
      board.spawnCol,
    );
    final cellZone = GameEngine.getZoneForDistance(distance);
    if (cellZone > state.player.deepestZone + 1) return false;

    // First reveal: allow anywhere in grasslands (Zone 1)
    if (state.player.cellsRevealed == 0) {
      return cellZone <= 1;
    }

    // Cell must be within 5 cells (Chebyshev) of at least one revealed cell.
    // Check the 11x11 neighborhood (Chebyshev distance 5) for any revealed/flagged/detonated cell.
    for (int dr = -5; dr <= 5; dr++) {
      for (int dc = -5; dc <= 5; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = row + dr;
        final nc = col + dc;
        final chunkX = nr >= 0
            ? nr ~/ GameEngine.chunkSize
            : (nr - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final chunkY = nc >= 0
            ? nc ~/ GameEngine.chunkSize
            : (nc - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final key = '$chunkX,$chunkY';
        final chunk = board.chunks[key];
        if (chunk == null) continue;
        final localR =
            ((nr % GameEngine.chunkSize) + GameEngine.chunkSize) %
            GameEngine.chunkSize;
        final localC =
            ((nc % GameEngine.chunkSize) + GameEngine.chunkSize) %
            GameEngine.chunkSize;
        final neighbor = chunk.cells[localR][localC];
        if (neighbor.state == CellState.revealed ||
            neighbor.state == CellState.flagged ||
            neighbor.state == CellState.detonated) {
          return true;
        }
      }
    }
    return false;
  }

  /// Check if all safe cells on a finite classic board have been revealed.
  /// Accounts for mines removed by first-click safety (which become safe cells).
  bool _isClassicBoardCleared(PlayerState player) {
    if (!state.isFiniteBoard || state.board == null) return false;
    final config = state.classicConfig!;
    final adjustedSafeCells = config.safeCellCount + state.board!.minesRemoved;
    return player.cellsRevealed >= adjustedSafeCells;
  }

  bool _isDailyChallengeComplete(PlayerState player) {
    if (!state.isDailyChallenge) return false;
    final goal = state.dailyChallengeGoal;
    if (goal == null) {
      // Fallback for legacy: use cell target
      return state.dailyCellsTarget > 0 &&
          player.cellsRevealed >= state.dailyCellsTarget;
    }
    return goal.isComplete(_challengeProgress(goal, player));
  }

  bool _isWeeklyChallengeComplete(PlayerState player) {
    if (!state.isWeeklyChallenge) return false;
    final goal = state.weeklyChallengeGoal;
    if (goal == null) return false;
    return goal.isComplete(_challengeProgress(goal, player));
  }

  /// Get the current progress value for a challenge goal.
  int _challengeProgress(DailyChallengeGoal goal, PlayerState player) {
    return switch (goal.type) {
      DailyChallengeType.revealCells => player.cellsRevealed,
      DailyChallengeType.reachScore => player.score,
      DailyChallengeType.achieveStreak => player.longestStreak,
      DailyChallengeType.reachZone => player.deepestZone,
      DailyChallengeType.correctFlags => player.correctFlags,
    };
  }

  RunSummary _createRunSummary(PlayerState player, {bool isCompleted = false}) {
    final duration = state.runStartTime != null
        ? DateTime.now().difference(state.runStartTime!)
        : Duration.zero;

    final currentBest = _statsSource.getStats().highestScore;
    final isNewBest = player.score > currentBest;

    // Calculate total coins: loot coins + score bonus + daily challenge bonus
    int totalCoins = player.coinsEarned;
    // Score bonus: 1 coin per 20 score points
    totalCoins += player.score ~/ 20;
    // Apply coin multiplier from pre-run boost
    totalCoins = totalCoins * player.coinMultiplier;
    // Apply permanent Gold Rush upgrade bonus in Endless mode
    if (!state.isVanillaMode &&
        !state.isDailyChallenge &&
        !state.isWeeklyChallenge) {
      totalCoins = (totalCoins * _upgradesSource.coinBonusMultiplier).round();
    }
    // Daily/weekly challenge completion bonus
    if (isCompleted && (state.isDailyChallenge || state.isWeeklyChallenge)) {
      totalCoins += 100;
    }

    // Calculate zone proximity for "one more run" teasers
    final currentZone = player.deepestZone;
    const zoneBoundaries = [15, 30, 50, 75, 100];
    int cellsToNextZone = 0;
    int nextZone = currentZone + 1;
    if (currentZone >= 1 && currentZone <= zoneBoundaries.length) {
      final currentBoundary = zoneBoundaries[currentZone - 1];
      cellsToNextZone =
          ((currentBoundary * 2.5) - player.cellsRevealed).round().clamp(1, 15);
      if (player.cellsRevealed > currentBoundary * 3) {
        cellsToNextZone = 0;
      }
    }

    return RunSummary(
      finalScore: player.score,
      cellsRevealed: player.cellsRevealed,
      minesHit: player.minesHit,
      longestStreak: player.longestStreak,
      deepestZone: player.deepestZone,
      lootCollected: player.lootCollected,
      coinsEarned: totalCoins,
      runDuration: duration,
      timestamp: DateTime.now(),
      seed: state.seed,
      isNewBest: isNewBest,
      isDailyChallenge: state.isDailyChallenge,
      isCompleted: isCompleted,
      classicSize: state.classicSize,
      isHardcoreMode: state.isHardcoreMode,
      isWeeklyChallenge: state.isWeeklyChallenge,
      cellsToNextZone: cellsToNextZone,
      nextZone: nextZone,
      correctFlags: player.correctFlags,
    );
  }

  /// Record stats and achievements at the end of a run.
  bool _isPremium() {
    try {
      final subState = getIt<SubscriptionBloc>().state;
      if (subState is SubscriptionLoaded) return subState.status.isPremium;
    } catch (_) {}
    return false;
  }

  Future<void> _recordRunEnd(
    RunSummary summary,
    PlayerState player, {
    bool showAd = true,
  }) async {
    if (_hasRecordedRunEnd) return;
    _hasRecordedRunEnd = true;
    final mode = summary.isDailyChallenge
        ? 'daily'
        : summary.isWeeklyChallenge
            ? 'weekly'
            : summary.isHardcoreMode
                ? 'hardcore'
                : summary.classicSize != null
                    ? 'classic'
                    : 'endless';
    _analyticsService.logRunEnded(
      score: summary.finalScore,
      cellsRevealed: summary.cellsRevealed,
      deepestZone: summary.deepestZone,
      duration: summary.runDuration.inSeconds,
      mode: mode,
      longestStreak: summary.longestStreak,
      minesHit: summary.minesHit,
      lootCollected: summary.lootCollected,
      coinsEarned: summary.coinsEarned,
      isNewBest: summary.isNewBest,
      isCompleted: summary.isCompleted,
      classicSize: summary.classicSize?.name,
      isDailyChallenge: summary.isDailyChallenge,
    );

    if (summary.isDailyChallenge && summary.isCompleted) {
      _analyticsService.logDailyCompleted(
        date: state.dailyChallengeDate != null
            ? '${state.dailyChallengeDate!.year}-${state.dailyChallengeDate!.month.toString().padLeft(2, '0')}-${state.dailyChallengeDate!.day.toString().padLeft(2, '0')}'
            : '',
        score: summary.finalScore,
        dailyStreak: _dailyChallengeSource.getCurrentStreak(),
      );
    }

    _statsSource.recordRunCompleted(
      score: summary.finalScore,
      cellsRevealed: summary.cellsRevealed,
      minesHit: summary.minesHit,
      longestStreak: summary.longestStreak,
      deepestZone: summary.deepestZone,
      lootCollected: summary.lootCollected,
      duration: summary.runDuration.inSeconds,
      coinsEarned: summary.coinsEarned,
    );

    // Persist earned coins to wallet
    if (summary.coinsEarned > 0) {
      await _coinsSource.addCoins(summary.coinsEarned);
    }

    // Update Daily Quests progress
    await _dailyQuestsSource.recordRunStats(
      cellsRevealed: summary.cellsRevealed,
      correctFlags: summary.correctFlags,
      deepestZone: summary.deepestZone,
      longestStreak: summary.longestStreak,
      lootCollected: summary.lootCollected,
      finalScore: summary.finalScore,
    );

    if (summary.isDailyChallenge) {
      await _dailyChallengeSource.recordAttempt(
        summary.finalScore,
        completed: summary.isCompleted,
      );

      // Prompt for app review after a completed daily challenge
      if (summary.isCompleted) {
        final streak = _dailyChallengeSource.getCurrentStreak();
        RateAppService.instance.maybeRequestReview(
          currentStreak: streak,
        );
        // Update notification body with latest streak count
        _notificationService.updateStreakText(streak);

        // ── Phase 3: Daily completion achievement counters ──
        final allAchs = _achievementsSource.getAchievements();
        final idxDaily = allAchs.indexWhere((a) => a.id == 'daily_10_completions');
        if (idxDaily >= 0) {
          final nextDailyCount = allAchs[idxDaily].progress + 1;
          await _achievementsSource.updateProgress('daily_10_completions', nextDailyCount);
          await _achievementsSource.updateProgress('daily_30_completions', nextDailyCount);
        }
      }
    }

    if (summary.isWeeklyChallenge) {
      await _weeklyChallengeSource.recordAttempt(
        summary.finalScore,
        completed: summary.isCompleted,
      );

      if (summary.isCompleted) {
        final weekKey = state.weeklyChallengeDate != null
            ? '${state.weeklyChallengeDate!.year}-W${weekNumber(state.weeklyChallengeDate!).toString().padLeft(2, '0')}'
            : '';
        _analyticsService.logWeeklyCompleted(
          week: weekKey,
          score: summary.finalScore,
          weeklyStreak: _weeklyChallengeSource.getCurrentStreak(),
        );

        // ── Phase 3: Weekly completion achievement counter ──
        final allAchs = _achievementsSource.getAchievements();
        final idxWeekly = allAchs.indexWhere((a) => a.id == 'weekly_5_completions');
        if (idxWeekly >= 0) {
          await _achievementsSource.updateProgress('weekly_5_completions', allAchs[idxWeekly].progress + 1);
        }

        // Prompt for app review after completed weekly challenge
        RateAppService.instance.maybeRequestReviewOnCompletion();
      }
    }

    // Prompt for app review after classic board clear
    if (summary.isCompleted && summary.classicSize != null && !summary.isDailyChallenge && !summary.isWeeklyChallenge) {
      RateAppService.instance.maybeRequestReviewOnCompletion();
    }

    // Prompt for app review after a new personal best in adventure mode.
    if (summary.isNewBest &&
        summary.classicSize == null &&
        !summary.isDailyChallenge &&
        !summary.isWeeklyChallenge) {
      RateAppService.instance.maybeRequestReviewOnPersonalBest(
        totalRuns: _statsSource.getStats().totalRunsPlayed,
        deepestZone: summary.deepestZone,
      );
    }

    // Submit score to leaderboard (endless + classic only, not daily/weekly)
    if (!summary.isDailyChallenge && !summary.isWeeklyChallenge && summary.finalScore > 0) {
      _submitToLeaderboard(summary);
    }

    await _updateAchievements(summary);

    // Show rewarded interstitial ad every N runs (non-premium only)
    if (showAd) {
      final isPremium = _isPremium();
      _adService.onRunCompleted(
        isPremium: isPremium,
        onCoinsRewarded: () async {
          await _coinsSource.addCoins(25);
          if (!isClosed) {
            add(const ShowToast(message: '+25 coins'));
          }
        },
      );
    }
  }

  /// Submit score to Firestore leaderboard (fire-and-forget).
  void _submitToLeaderboard(RunSummary summary) {
    final user = _authRepository.getCurrentUser();
    if (user == null) return;

    final mode = summary.isHardcoreMode
        ? 'hardcore'
        : summary.classicSize != null
            ? 'classic'
            : 'endless';
    final classicSizeName = summary.classicSize?.name;

    final entry = lb.LeaderboardEntry(
      uid: user.uid,
      username: user.username,
      score: summary.finalScore,
      mode: mode,
      classicSize: classicSizeName,
      timestamp: summary.timestamp,
    );

    _leaderboardRepository.submitScore(entry).catchError((e) {
      debugPrint('Leaderboard submit failed: $e');
    });
  }

  Future<void> _updateAchievements(RunSummary summary) async {
    final stats = _statsSource.getStats();

    // Progression
    await _achievementsSource.updateProgress('first_crawl', 1);
    await _achievementsSource.updateProgress(
      'complete_10_runs',
      stats.totalRunsPlayed.toDouble(),
    );
    if (summary.deepestZone >= 2) {
      await _achievementsSource.updateProgress('reach_dustlands', 1);
    }
    if (summary.deepestZone >= 3) {
      await _achievementsSource.updateProgress('reach_crystal_caves', 1);
    }
    if (summary.deepestZone >= 4) {
      await _achievementsSource.updateProgress('reach_magma_fields', 1);
    }
    if (summary.deepestZone >= 5) {
      await _achievementsSource.updateProgress('reach_the_abyss', 1);
    }
    if (summary.deepestZone >= 6) {
      await _achievementsSource.updateProgress('reach_deep_abyss', 1);
    }

    // Skill
    final streakD = summary.longestStreak.toDouble();
    await _achievementsSource.updateProgress('streak_10', streakD);
    await _achievementsSource.updateProgress('streak_25', streakD);
    await _achievementsSource.updateProgress('streak_50', streakD);
    await _achievementsSource.updateProgress('streak_100', streakD);

    if (summary.deepestZone >= 2 && summary.minesHit == 0) {
      await _achievementsSource.updateProgress('no_damage_zone2', 1);
    }
    if (summary.deepestZone >= 3 && summary.minesHit == 0) {
      await _achievementsSource.updateProgress('no_damage_zone3', 1);
    }

    await _achievementsSource.updateProgress(
      'score_10000',
      summary.finalScore.toDouble(),
    );
    await _achievementsSource.updateProgress(
      'score_50000',
      summary.finalScore.toDouble(),
    );

    // Flag master (per-run correct flags)
    if (state.player.correctFlags >= 50) {
      await _achievementsSource.updateProgress('flag_master', 50);
    }

    // Collection (cumulative)
    final totalLoot = stats.totalLootCollected.toDouble();
    await _achievementsSource.updateProgress('collect_50_loot', totalLoot);
    await _achievementsSource.updateProgress('collect_200_loot', totalLoot);

    final totalCells = stats.totalCellsRevealed.toDouble();
    await _achievementsSource.updateProgress('reveal_1000_cells', totalCells);
    await _achievementsSource.updateProgress('reveal_5000_cells', totalCells);
    await _achievementsSource.updateProgress('reveal_25000_cells', totalCells);

    await _achievementsSource.updateProgress(
      'earn_5000_coins',
      stats.totalCoinsEarned.toDouble(),
    );

    // Daily streak
    if (summary.isDailyChallenge) {
      final streak = _dailyChallengeSource.getCurrentStreak().toDouble();
      await _achievementsSource.updateProgress('daily_3_day', streak);
      await _achievementsSource.updateProgress('daily_7_day', streak);
      await _achievementsSource.updateProgress('daily_30_day', streak);
    }

    // Weekly streak
    if (summary.isWeeklyChallenge) {
      final streak = _weeklyChallengeSource.getCurrentStreak().toDouble();
      await _achievementsSource.updateProgress('weekly_3_week', streak);
      await _achievementsSource.updateProgress('weekly_8_week', streak);
    }

    // ── Phase 3: Exploration triggers ──
    if (summary.deepestZone >= 7) {
      await _achievementsSource.updateProgress('reach_zone_7', 1);
    }

    // ── Phase 3: Challenge triggers ──
    if (summary.finalScore >= 5000 && summary.deepestZone <= 1) {
      await _achievementsSource.updateProgress('score_zone1_only', 1);
    }
    // no_powerups_zone3: reached zone 3 and player had no loot usage
    // proxy: powerUps list length; if player reached zone 3, they had power-up
    // items available but never used them (lootCollected tracks all pickups)
    // We use lootCollected == 0 as best available proxy for no power-up usage
    if (summary.deepestZone >= 3 && summary.lootCollected == 0) {
      await _achievementsSource.updateProgress('no_powerups_zone3', 1);
    }
    // flag_100_run: correctly flagged >= 100 mines in this run
    if (state.player.correctFlags >= 100) {
      await _achievementsSource.updateProgress('flag_100_run', 1);
    }

    // ── Phase 3: Skill triggers ──
    if (summary.finalScore >= 100000) {
      await _achievementsSource.updateProgress('score_100000', 1);
    }
    if (summary.deepestZone >= 4 && summary.minesHit == 0) {
      await _achievementsSource.updateProgress('no_damage_zone4', 1);
    }
    if (summary.longestStreak >= 200) {
      await _achievementsSource.updateProgress('streak_200', 1);
    }
    if (summary.minesHit >= 10 && summary.isCompleted) {
      await _achievementsSource.updateProgress('survive_10_mines', 1);
    }
    if (summary.isDailyChallenge && summary.isCompleted && summary.minesHit == 0) {
      await _achievementsSource.updateProgress('perfect_daily', 1);
    }

    // ── Phase 3: Collection triggers (cumulative — read from updated stats) ──
    final updatedStats = _statsSource.getStats();
    await _achievementsSource.updateProgress(
      'reveal_100000_cells',
      updatedStats.totalCellsRevealed.toDouble(),
    );
    await _achievementsSource.updateProgress(
      'collect_500_loot',
      updatedStats.totalLootCollected.toDouble(),
    );
    await _achievementsSource.updateProgress(
      'earn_50000_coins',
      updatedStats.totalCoinsEarned.toDouble(),
    );

    // ── Phase 3: Hidden end-of-run triggers ──
    // secret_no_flag: reached zone 3 without placing any flags
    if (summary.deepestZone >= 3 && state.player.flagsPlaced == 0) {
      await _achievementsSource.updateProgress('secret_no_flag', 1);
    }
    // secret_lone_run: completed daily challenge without picking up any loot
    if (summary.isDailyChallenge && summary.isCompleted && summary.lootCollected == 0) {
      await _achievementsSource.updateProgress('secret_lone_run', 1);
    }
    // secret_flag_no_mines: flagged 20+ cells where none were mines
    // proxy: flagsPlaced >= 20 and correctFlags == 0
    if (state.player.flagsPlaced >= 20 && state.player.correctFlags == 0) {
      await _achievementsSource.updateProgress('secret_flag_no_mines', 1);
    }
    // secret_comeback: completed run (survived all mines with hp at 1)
    // proxy: minesHit > 0 and isCompleted and hp dropped very low (best we can do)
    // We check if minesHit > 0 (shield would absorb, meaning player was close to death)
    // Note: lowestHp field not available; use minesHit > 0 && isCompleted as approximation
    if (summary.isCompleted && summary.minesHit > 0 && state.player.hp == 1) {
      await _achievementsSource.updateProgress('secret_comeback', 1);
    }

    // ── Phase 3: Grasslands thorough exploration ──
    if (state.board != null) {
      int zone1Total = 0;
      int zone1Revealed = 0;
      for (final chunk in state.board!.chunks.values) {
        for (final row in chunk.cells) {
          for (final cell in row) {
            if (cell.biomeZone == 1) {
              zone1Total++;
              if (cell.state == CellState.revealed) zone1Revealed++;
            }
          }
        }
      }
      if (zone1Total > 0 && zone1Revealed / zone1Total >= 0.8) {
        await _achievementsSource.updateProgress('explore_zone_1_thorough', 1);
      }
    }
  }
}
