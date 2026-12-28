import 'dart:async' show Timer;
import 'dart:math' show cos, pi, sin;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../skins/data/datasources/skins_local_datasource.dart';
import '../../../skins/domain/entities/cell_skin.dart';
import '../../domain/engine/game_engine.dart';
import '../../domain/entities/biome_config.dart';
import '../../domain/entities/board.dart';
import '../../domain/entities/cell.dart';
import '../bloc/game_bloc.dart';
import '../bloc/game_event.dart';
import '../bloc/game_state.dart';

class GameBoard extends StatefulWidget {
  const GameBoard({super.key});

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with TickerProviderStateMixin {
  static const double _baseCellSize = 40.0;
  static const double _cellGap = 2.0;

  Offset _lastFocalPoint = Offset.zero;
  double _startScale = 1.0;
  bool _isPanning = false;
  Offset _scaleStartFocal = Offset.zero;

  // Local viewport tracking — drives the painter directly for smooth 60fps
  // rendering without flooding the BLoC with state changes.
  final _viewportNotifier = ValueNotifier<({double x, double y, double zoom})>(
    (x: 0.0, y: 0.0, zoom: 1.0),
  );
  double _localZoom = 1.0;
  double _localVpX = 0.0;
  double _localVpY = 0.0;

  // Throttle BLoC SetViewport events to ~10/sec during gestures
  Timer? _viewportThrottleTimer;
  bool _viewportDirty = false;

  // Shimmer runs at a reduced ~15fps via a timer-driven ValueNotifier
  // instead of a 60fps AnimationController, saving significant CPU.
  Timer? _shimmerTimer;
  final _shimmerNotifier = ValueNotifier<double>(0.0);
  bool _shimmerRunning = false;
  // Keep a full-speed controller only for viewport panning (no shimmer).
  late AnimationController _shimmerController;

  // Highlighted neighbor cells (shown when chord reveal can't execute)
  Set<(int, int)> _highlightedCellPositions = {};
  late AnimationController _highlightController;
  final _highlightOpacity = ValueNotifier<double>(0.0);

  // Fast, pan-tolerant hold-to-flag timer (replaces slow 500ms LongPress)
  Timer? _holdTimer;
  int? _holdPointerId;
  Offset _holdStartPos = Offset.zero;
  bool _holdTriggered = false;
  int _activePointers = 0;

  // Active cell skin — cached per build to avoid repeated Hive reads.
  CellSkin? _cachedSkin;
  CellSkin get _activeSkin {
    return _cachedSkin ??=
        CellSkin.fromId(getIt<SkinsLocalDataSource>().getActiveSkin());
  }

  @override
  void initState() {
    super.initState();
    // Dummy controller — only used as a vsync provider, never listened to.
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _highlightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addListener(() {
        _highlightOpacity.value = _highlightController.value <= 0.4
            ? _highlightController.value / 0.4 // fade in
            : 1.0 - (_highlightController.value - 0.4) / 0.6; // fade out
      });
  }

  /// Check whether any visible cells need shimmer animation and start/stop
  /// the timer accordingly.
  void _updateShimmerNeed(Board board, {required bool isTargeting}) {
    // Targeting mode always needs shimmer
    if (isTargeting) {
      _ensureShimmerRunning();
      return;
    }

    final effectiveSize = _baseCellSize + _cellGap;
    final zoom = _localZoom;
    final vpX = _localVpX;
    final vpY = _localVpY;

    final startCol = (vpX / effectiveSize).floor() - 1;
    final startRow = (vpY / effectiveSize).floor() - 1;
    final screenW = board.screenWidth > 0 ? board.screenWidth : 400.0;
    final screenH = board.screenHeight > 0 ? board.screenHeight : 800.0;
    final endCol = startCol + (screenW / (effectiveSize * zoom)).ceil() + 3;
    final endRow = startRow + (screenH / (effectiveSize * zoom)).ceil() + 3;

    for (int row = startRow; row <= endRow; row++) {
      for (int col = startCol; col <= endCol; col++) {
        final chunkX = row >= 0
            ? row ~/ GameEngine.chunkSize
            : (row - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final chunkY = col >= 0
            ? col ~/ GameEngine.chunkSize
            : (col - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final key = '$chunkX,$chunkY';

        if (!board.chunks.containsKey(key)) {
          _ensureShimmerRunning();
          return;
        }

        final chunk = board.chunks[key]!;
        final localR =
            ((row % GameEngine.chunkSize) + GameEngine.chunkSize) %
            GameEngine.chunkSize;
        final localC =
            ((col % GameEngine.chunkSize) + GameEngine.chunkSize) %
            GameEngine.chunkSize;
        final cell = chunk.cells[localR][localC];

        if (cell.hasShimmer || cell.isHot) {
          _ensureShimmerRunning();
          return;
        }
      }
    }

    _ensureShimmerStopped();
  }

  /// Run shimmer at ~15fps via a periodic timer instead of 60fps controller.
  void _ensureShimmerRunning() {
    if (!_shimmerRunning) {
      _shimmerRunning = true;
      _shimmerTimer ??= Timer.periodic(
        const Duration(milliseconds: 67), // ~15fps
        (_) {
          if (!mounted) return;
          // Advance phase: 67ms / 2000ms cycle = 0.0335 per tick
          final next = (_shimmerNotifier.value + 0.0335) % 1.0;
          _shimmerNotifier.value = next;
        },
      );
    }
  }

  void _ensureShimmerStopped() {
    if (_shimmerRunning) {
      _shimmerRunning = false;
      _shimmerTimer?.cancel();
      _shimmerTimer = null;
    }
  }

  /// Flush the local viewport values to the BLoC (for chunk loading / saving).
  void _flushViewportToBloc(BuildContext context) {
    if (!_viewportDirty || !mounted) return;
    _viewportDirty = false;
    final screenSize = MediaQuery.sizeOf(context);
    context.read<GameBloc>().add(
      SetViewport(
        viewportX: _localVpX,
        viewportY: _localVpY,
        zoomLevel: _localZoom,
        screenWidth: screenSize.width,
        screenHeight: screenSize.height,
      ),
    );
  }

  void _cancelHoldTimer() {
    _holdTimer?.cancel();
    _holdTimer = null;
    _holdPointerId = null;
  }

  @override
  void dispose() {
    _cancelHoldTimer();
    _shimmerController.dispose();
    _shimmerTimer?.cancel();
    _shimmerNotifier.dispose();
    _viewportNotifier.dispose();
    _viewportThrottleTimer?.cancel();
    _highlightController.dispose();
    _highlightOpacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      buildWhen: (prev, curr) =>
          prev.board?.chunks != curr.board?.chunks ||
          prev.board?.boardRows != curr.board?.boardRows ||
          prev.board?.boardCols != curr.board?.boardCols ||
          prev.board?.spawnRow != curr.board?.spawnRow ||
          prev.board?.spawnCol != curr.board?.spawnCol ||
          prev.board?.screenWidth != curr.board?.screenWidth ||
          prev.board?.screenHeight != curr.board?.screenHeight ||
          prev.targetingPowerUp != curr.targetingPowerUp,
      builder: (context, state) {
        if (state.board == null) return const SizedBox.shrink();

        // Invalidate skin cache on rebuild so mid-game skin changes apply
        _cachedSkin = null;

        // Sync local viewport notifier from BLoC when not actively gesturing
        // (e.g. initial load, game resume, programmatic viewport changes)
        if (_viewportThrottleTimer == null) {
          final b = state.board!;
          _localVpX = b.viewportX;
          _localVpY = b.viewportY;
          _localZoom = b.zoomLevel;
          _viewportNotifier.value = (x: b.viewportX, y: b.viewportY, zoom: b.zoomLevel);
        }

        // Start/stop shimmer based on whether visible cells need animation
        _updateShimmerNeed(
          state.board!,
          isTargeting: state.targetingPowerUp != null,
        );

        return GestureDetector(
          onScaleStart: (details) {
            _lastFocalPoint = details.focalPoint;
            _scaleStartFocal = details.focalPoint;
            _isPanning = false;
            // Snapshot the current local zoom for pinch-zoom calculation.
            // Don't overwrite _localVpX/Y/Zoom — they're already up-to-date
            // from either the notifier or the BLoC sync.
            _startScale = _localZoom;
          },
          onScaleUpdate: (details) {
            // Track if user has moved significantly (pan vs tap)
            final totalDelta = details.focalPoint - _scaleStartFocal;
            if (totalDelta.distance > 8) {
              _isPanning = true;
            }

            final focalDelta = details.focalPoint - _lastFocalPoint;
            _lastFocalPoint = details.focalPoint;

            if (details.pointerCount >= 2 && details.scale != 1.0) {
              // Pinch zoom: compute new zoom from start scale (absolute)
              final newZoom = (_startScale * details.scale).clamp(0.5, 2.0);
              final oldZoom = _localZoom;

              if ((newZoom - oldZoom).abs() > 0.001) {
                // Focal point in world coordinates before zoom change
                final focalWorldX = _localVpX + details.focalPoint.dx / oldZoom;
                final focalWorldY = _localVpY + details.focalPoint.dy / oldZoom;

                // Adjust viewport so the focal point stays fixed on screen
                _localVpX = focalWorldX - details.focalPoint.dx / newZoom;
                _localVpY = focalWorldY - details.focalPoint.dy / newZoom;
                _localZoom = newZoom;
              } else {
                // Minimal zoom change — just pan
                _localVpX -= focalDelta.dx / _localZoom;
                _localVpY -= focalDelta.dy / _localZoom;
              }
            } else {
              // Single-finger pan
              _localVpX -= focalDelta.dx / _localZoom;
              _localVpY -= focalDelta.dy / _localZoom;
            }

            // Update local notifier immediately for smooth rendering
            _viewportNotifier.value = (
              x: _localVpX,
              y: _localVpY,
              zoom: _localZoom,
            );

            // Throttle BLoC updates to ~10/sec for chunk loading
            _viewportDirty = true;
            _viewportThrottleTimer ??= Timer.periodic(
              const Duration(milliseconds: 100),
              (_) => _flushViewportToBloc(context),
            );
          },
          onScaleEnd: (_) {
            _isPanning = false;
            // Flush final viewport position to BLoC
            _flushViewportToBloc(context);
            _viewportThrottleTimer?.cancel();
            _viewportThrottleTimer = null;
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Ensure screen dimensions are stored on the board
              final board = state.board!;
              if (board.screenWidth == 0 || board.screenHeight == 0) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  double vpX = board.viewportX;
                  double vpY = board.viewportY;

                  // Center finite boards on screen
                  if (board.boardRows > 0 && board.boardCols > 0) {
                    const effectiveSize = _baseCellSize + _cellGap;
                    final boardW = board.boardCols * effectiveSize;
                    final boardH = board.boardRows * effectiveSize;
                    vpX = (boardW - constraints.maxWidth / board.zoomLevel) / 2;
                    vpY = (boardH - constraints.maxHeight / board.zoomLevel) / 2;
                  }

                  _localVpX = vpX;
                  _localVpY = vpY;
                  _localZoom = board.zoomLevel;
                  _viewportNotifier.value = (x: vpX, y: vpY, zoom: board.zoomLevel);

                  context.read<GameBloc>().add(
                    SetViewport(
                      viewportX: vpX,
                      viewportY: vpY,
                      zoomLevel: board.zoomLevel,
                      screenWidth: constraints.maxWidth,
                      screenHeight: constraints.maxHeight,
                    ),
                  );
                });
              }
              return ClipRect(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _shimmerNotifier,
                    _viewportNotifier,
                    _highlightOpacity,
                  ]),
                  builder: (context, _) {
                    final vp = _viewportNotifier.value;
                    return CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _BoardPainter(
                        board: state.board!,
                        cellSize: _baseCellSize,
                        cellGap: _cellGap,
                        isTargeting: state.targetingPowerUp != null,
                        shimmerPhase: _shimmerNotifier.value,
                        skin: _activeSkin,
                        viewportX: vp.x,
                        viewportY: vp.y,
                        zoomLevel: vp.zoom,
                        highlightedCells: _highlightedCellPositions,
                        highlightOpacity: _highlightOpacity.value,
                      ),
                      child: _buildTapLayer(context, state, constraints),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Convert screen coordinates to cell (row, col), accounting for gaps correctly.
  /// Uses local viewport values which are always in sync with what's on screen.
  (int row, int col) _screenToCell(Offset localPosition) {
    final zoom = _localZoom;
    final effectiveSize = _baseCellSize + _cellGap;

    final worldX = _localVpX + localPosition.dx / zoom;
    final worldY = _localVpY + localPosition.dy / zoom;

    // Use proper floor division that works for negative coordinates
    int col = worldX >= 0
        ? (worldX / effectiveSize).floor()
        : (worldX / effectiveSize).floor();
    int row = worldY >= 0
        ? (worldY / effectiveSize).floor()
        : (worldY / effectiveSize).floor();

    // Check if tap landed in the gap between cells
    final cellLocalX = worldX - col * effectiveSize;
    final cellLocalY = worldY - row * effectiveSize;

    // If tap is in the gap zone, still map to the nearest cell
    // (gaps are only 2px, so this is fine)
    if (cellLocalX > _baseCellSize) {
      // In horizontal gap - snap to nearest
      if (cellLocalX - _baseCellSize > _cellGap / 2) col++;
    }
    if (cellLocalY > _baseCellSize) {
      // In vertical gap - snap to nearest
      if (cellLocalY - _baseCellSize > _cellGap / 2) row++;
    }

    return (row, col);
  }

  /// Get the cell at (row, col) from the board, if loaded.
  Cell? _getCellAt(Board board, int row, int col) {
    final chunkX = row >= 0
        ? row ~/ GameEngine.chunkSize
        : (row - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
    final chunkY = col >= 0
        ? col ~/ GameEngine.chunkSize
        : (col - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
    final key = '$chunkX,$chunkY';
    final chunk = board.chunks[key];
    if (chunk == null) return null;
    final localR =
        ((row % GameEngine.chunkSize) + GameEngine.chunkSize) %
        GameEngine.chunkSize;
    final localC =
        ((col % GameEngine.chunkSize) + GameEngine.chunkSize) %
        GameEngine.chunkSize;
    return chunk.cells[localR][localC];
  }

  void _showHighlight(Set<(int, int)> cells) {
    _highlightedCellPositions = cells;
    _highlightController.forward(from: 0.0);
  }

Widget _buildTapLayer(
    BuildContext context,
    GameState state,
    BoxConstraints constraints,
  ) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _activePointers++;
        if (_activePointers > 1 ||
            state.board == null ||
            state.targetingPowerUp != null) {
          _cancelHoldTimer();
          return;
        }
        _holdTriggered = false;
        _holdPointerId = event.pointer;
        _holdStartPos = event.localPosition;
        _holdTimer?.cancel();
        _holdTimer = Timer(
          Duration(milliseconds: FlagModeService.instance.longPressMs),
          () {
            if (!mounted ||
                _isPanning ||
                _activePointers != 1 ||
                state.board == null) {
              return;
            }
            final (row, col) = _screenToCell(_holdStartPos);
            if (!GameEngine.isInBounds(state.board!, row, col)) return;
            final cell = _getCellAt(state.board!, row, col);
            if (cell != null &&
                (cell.state == CellState.revealed ||
                    cell.state == CellState.detonated)) {
              return;
            }
            _holdTriggered = true;
            HapticFeedback.mediumImpact();
            context.read<GameBloc>().add(ToggleFlag(row: row, col: col));
          },
        );
      },
      onPointerMove: (event) {
        if (event.pointer == _holdPointerId &&
            (event.localPosition - _holdStartPos).distance > 12.0) {
          _cancelHoldTimer();
        }
      },
      onPointerUp: (event) {
        _activePointers = (_activePointers - 1).clamp(0, 10);
        if (event.pointer == _holdPointerId) {
          _cancelHoldTimer();
        }
      },
      onPointerCancel: (event) {
        _activePointers = (_activePointers - 1).clamp(0, 10);
        if (event.pointer == _holdPointerId) {
          _cancelHoldTimer();
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapUp: (details) {
          if (_holdTriggered) {
            _holdTriggered = false;
            return;
          }
          if (state.board == null || _isPanning) return;

          final (row, col) = _screenToCell(details.localPosition);

          // Skip taps outside finite board bounds
          if (!GameEngine.isInBounds(state.board!, row, col)) return;

          final cell = _getCellAt(state.board!, row, col);

          // When a boost is targeting, always use it regardless of flag mode
          if (state.targetingPowerUp != null) {
            HapticFeedback.lightImpact();
            context.read<GameBloc>().add(RevealCell(row: row, col: col));
            return;
          }

          // Chord reveal works in both modes
          if (cell != null &&
              cell.state == CellState.revealed &&
              cell.adjacentMines > 0) {
            HapticFeedback.lightImpact();
            // Check if chord can execute: count flags vs number
            int flagCount = 0;
            final neighbors = <(int, int)>{};
            for (int dr = -1; dr <= 1; dr++) {
              for (int dc = -1; dc <= 1; dc++) {
                if (dr == 0 && dc == 0) continue;
                final nr = row + dr;
                final nc = col + dc;
                if (!GameEngine.isInBounds(state.board!, nr, nc)) continue;
                final neighbor = _getCellAt(state.board!, nr, nc);
                if (neighbor == null) continue;
                if (neighbor.state == CellState.flagged ||
                    neighbor.state == CellState.detonated) {
                  flagCount++;
                } else if (neighbor.state == CellState.unrevealed) {
                  neighbors.add((nr, nc));
                }
              }
            }
            // Only highlight when chord can't execute
            if (flagCount != cell.adjacentMines && neighbors.isNotEmpty) {
              _showHighlight(neighbors);
            }
            context.read<GameBloc>().add(ChordReveal(row: row, col: col));
            return;
          }

          if (FlagModeService.instance.isFlagMode) {
            // Flag mode: tap toggles flag
            HapticFeedback.mediumImpact();
            context.read<GameBloc>().add(ToggleFlag(row: row, col: col));
          } else {
            // Reveal mode: tap reveals
            HapticFeedback.lightImpact();
            context.read<GameBloc>().add(RevealCell(row: row, col: col));
          }
        },
        child: SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
        ),
      ),
    );
  }
}
class _BoardPainter extends CustomPainter {
  final Board board;
  final double cellSize;
  final double cellGap;
  final bool isTargeting;
  final double shimmerPhase;
  final CellSkin skin;
  final double viewportX;
  final double viewportY;
  final double zoomLevel;
  final Set<(int, int)> highlightedCells;
  final double highlightOpacity;

  /// Whether we're using the default classic skin (skip color overrides).
  late final bool _isClassic = skin.id == CellSkinId.classic;

  // Pre-allocated color constants to avoid per-cell allocations
  static final _black50 = Colors.black.withValues(alpha: 0.5);
  static final _black45 = Colors.black.withValues(alpha: 0.45);
  static final _black30 = Colors.black.withValues(alpha: 0.3);
  static final _black25 = Colors.black.withValues(alpha: 0.25);
  static final _black20 = Colors.black.withValues(alpha: 0.2);
  static final _black15 = Colors.black.withValues(alpha: 0.15);
  static final _black08 = Colors.black.withValues(alpha: 0.08);
  static final _white90 = Colors.white.withValues(alpha: 0.9);
  static final _white25 = Colors.white.withValues(alpha: 0.25);
  static final _white18 = Colors.white.withValues(alpha: 0.18);
  static final _white12 = Colors.white.withValues(alpha: 0.12);
  static final _white06 = Colors.white.withValues(alpha: 0.06);
  static final _white05 = Colors.white.withValues(alpha: 0.05);
  static final _white04 = Colors.white.withValues(alpha: 0.04);
  static final _white03 = Colors.white.withValues(alpha: 0.03);
  static final _white60 = Colors.white.withValues(alpha: 0.6);

  _BoardPainter({
    required this.board,
    required this.cellSize,
    required this.cellGap,
    required this.isTargeting,
    required this.shimmerPhase,
    required this.skin,
    required this.viewportX,
    required this.viewportY,
    required this.zoomLevel,
    required this.highlightedCells,
    required this.highlightOpacity,
  });

  /// Returns the unrevealed cell color, applying skin tint over the biome base.
  Color _cellColor(BiomeConfig biome) {
    if (_isClassic) return biome.cellColor;
    return Color.lerp(biome.cellColor, skin.unrevealedColor, 0.55)!;
  }

  /// Returns the revealed cell color, applying skin tint over the biome base.
  Color _revealedColor(BiomeConfig biome) {
    if (_isClassic) return biome.cellRevealedColor;
    return Color.lerp(biome.cellRevealedColor, skin.revealedColor, 0.55)!;
  }

  /// Returns the flag accent color from the skin.
  Color get _flagColor => skin.flagColor;

  /// Returns the number text color from the skin (only for non-classic).
  Color _numColor(int number) {
    if (_isClassic) return _numberColor(number);
    return Color.lerp(_numberColor(number), skin.numberStyleVariant, 0.4)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = zoomLevel;
    final vpX = viewportX;
    final vpY = viewportY;
    final spawnRow = board.spawnRow;
    final spawnCol = board.spawnCol;

    final effectiveSize = cellSize + cellGap;

    // Calculate visible range
    final startCol = (vpX / effectiveSize).floor() - 1;
    final startRow = (vpY / effectiveSize).floor() - 1;
    final endCol = startCol + (size.width / (effectiveSize * zoom)).ceil() + 3;
    final endRow = startRow + (size.height / (effectiveSize * zoom)).ceil() + 3;

    canvas.save();
    canvas.scale(zoom);
    canvas.translate(-vpX, -vpY);

    final paint = Paint();

    // Level-of-detail: skip expensive decorations when zoomed out
    final drawTextures = zoom >= 0.75;
    final drawBorders = zoom >= 0.6;

    // Pre-cache gradient shaders using relative coordinates (0,0 origin).
    final unrevealedHighlightShader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, cellSize),
      [_white18, _white04, _black08],
      [0.0, 0.5, 1.0],
    );
    final revealedShadowTopShader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, cellSize * 0.25),
      [_black30, Colors.transparent],
    );
    final revealedShadowLeftShader = ui.Gradient.linear(
      Offset.zero,
      Offset(cellSize * 0.25, 0),
      [_black15, Colors.transparent],
    );

    // Pre-cache TextPainters for numbers 1-8 (constant within a single frame)
    final shadowBlur = zoom < 0.7 ? 6.0 * zoom : 6.0;
    final dropBlur = zoom < 0.7 ? 2.0 * zoom : 2.0;
    final numberPainters = <int, TextPainter>{};
    for (int n = 1; n <= 8; n++) {
      final numColor = _numColor(n);
      final tp = TextPainter(textDirection: TextDirection.ltr)
        ..text = TextSpan(
          text: '$n',
          style: TextStyle(
            color: numColor,
            fontSize: cellSize * 0.50,
            fontWeight: FontWeight.w900,
            shadows: [
              Shadow(
                color: numColor.withValues(alpha: 0.5),
                blurRadius: shadowBlur,
              ),
              Shadow(
                color: _black50,
                blurRadius: dropBlur,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        )
        ..layout();
      numberPainters[n] = tp;
    }

    // Skip grid dots when zoomed out — they're invisible anyway
    if (zoom >= 0.7) {
      _drawGridDots(canvas, startRow, startCol, endRow, endCol, effectiveSize);
    }

    final isFinite = board.boardRows > 0 && board.boardCols > 0;
    final chunks = board.chunks;
    final cs = GameEngine.chunkSize;

    // Precompute explored chunks (chunks with at least one non-unrevealed cell)
    // Used for fog-of-war rendering in infinite mode
    final Set<(int, int)> exploredChunks;
    if (isFinite) {
      exploredChunks = const {};
    } else {
      exploredChunks = <(int, int)>{};
      for (final entry in chunks.entries) {
        bool found = false;
        for (final row in entry.value.cells) {
          for (final cell in row) {
            if (cell.state != CellState.unrevealed) {
              found = true;
              break;
            }
          }
          if (found) break;
        }
        if (found) {
          // Parse chunk key "x,y" once during precomputation
          final parts = entry.key.split(',');
          exploredChunks.add((int.parse(parts[0]), int.parse(parts[1])));
        }
      }
    }

    for (int row = startRow; row <= endRow; row++) {
      for (int col = startCol; col <= endCol; col++) {
        // Skip cells outside finite board bounds
        if (isFinite &&
            (row < 0 || row >= board.boardRows ||
             col < 0 || col >= board.boardCols)) {
          continue;
        }

        final x = col * effectiveSize;
        final y = row * effectiveSize;
        final rect = Rect.fromLTWH(x, y, cellSize, cellSize);
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));

        // Compute chunk key without string allocation in the hot path
        final chunkX = row >= 0 ? row ~/ cs : (row - cs + 1) ~/ cs;
        final chunkY = col >= 0 ? col ~/ cs : (col - cs + 1) ~/ cs;
        final key = '$chunkX,$chunkY';

        final chunk = chunks[key];
        if (chunk != null) {
          final localR = ((row % cs) + cs) % cs;
          final localC = ((col % cs) + cs) % cs;
          final cell = chunk.cells[localR][localC];

          // Use neutral biome for finite classic boards, otherwise use per-cell
          // smoothed zone from cell.biomeZone for organic biome boundaries
          final BiomeConfig biome = isFinite
              ? BiomeConfig.classic
              : BiomeConfig.forZone(cell.biomeZone);

          // Fog-of-war: dim unrevealed cells in unexplored chunks
          // Grasslands (zone 1) is always visible — never fogged
          if (!isFinite && cell.state == CellState.unrevealed &&
              cell.biomeZone != 1 &&
              !exploredChunks.contains((chunkX, chunkY))) {
            // Determine fog level based on proximity to explored chunks
            final bool isNearExplored = _isAdjacentToExplored(
                chunkX, chunkY, exploredChunks);
            if (isNearExplored) {
              // Near fog: dimmed cells with biome color hint
              final fogColor = _cellColor(biome).withValues(alpha: 0.45);
              paint.color = fogColor;
              canvas.drawRRect(rrect, paint);
              // Subtle raised effect for near-fog cells
              paint.color = Colors.white.withValues(alpha: 0.04);
              canvas.drawRRect(rrect, paint);
            } else {
              // Deep fog: barely visible biome color
              final fogColor = _cellColor(biome).withValues(alpha: 0.18);
              paint.color = fogColor;
              canvas.drawRRect(rrect, paint);
            }
          } else {
            _drawCell(canvas, cell, biome, rect, rrect, paint, numberPainters,
                unrevealedHighlightShader, revealedShadowTopShader,
                revealedShadowLeftShader, drawTextures, drawBorders);
          }

          // Draw highlight overlay on chord-hint cells
          if (highlightOpacity > 0 && highlightedCells.contains((row, col))) {
            paint.color = Colors.white.withValues(alpha: 0.3 * highlightOpacity);
            canvas.drawRRect(rrect, paint);
            final borderPaint = Paint()
              ..color = Colors.white.withValues(alpha: 0.45 * highlightOpacity)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5;
            canvas.drawRRect(rrect, borderPaint);
          }
        } else {
          // Unloaded chunk - draw fog placeholder with subtle pulse
          final BiomeConfig fallbackBiome;
          if (isFinite) {
            fallbackBiome = BiomeConfig.classic;
          } else {
            final distance = GameEngine.cellDistanceToSpawn(
              row, col, spawnRow, spawnCol,
            );
            final zone = GameEngine.getZoneForDistance(distance);
            fallbackBiome = BiomeConfig.forZone(zone);
          }
          // Deeper fog for unloaded chunks far from explored area
          final bool isNearExplored = !isFinite &&
              _isAdjacentToExplored(chunkX, chunkY, exploredChunks);
          final baseAlpha = isNearExplored ? 0.12 : 0.06;
          final pulseAmp = isNearExplored ? 0.04 : 0.02;
          final fogAlpha = baseAlpha +
              pulseAmp * sin(shimmerPhase * 2 * pi + col * 0.3);
          paint.color = _cellColor(fallbackBiome).withValues(alpha: fogAlpha);
          canvas.drawRRect(rrect, paint);
        }
      }
    }

    // Draw border around finite board
    if (isFinite) {
      _drawBoardBorder(canvas, effectiveSize, paint);
    }

    canvas.restore();
  }

  /// Check if any of the 8 adjacent chunks are in the explored set.
  bool _isAdjacentToExplored(int cx, int cy, Set<(int, int)> explored) {
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        if (dx == 0 && dy == 0) continue;
        if (explored.contains((cx + dx, cy + dy))) return true;
      }
    }
    return false;
  }

  void _drawBoardBorder(Canvas canvas, double effectiveSize, Paint paint) {
    final borderRect = Rect.fromLTWH(
      -cellGap,
      -cellGap,
      board.boardCols * effectiveSize,
      board.boardRows * effectiveSize,
    );
    final borderRRect = RRect.fromRectAndRadius(
      borderRect,
      const Radius.circular(6),
    );

    final borderPaint = Paint()
      ..color = _white25
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(borderRRect, borderPaint);

    // Subtle outer glow
    final glowPaint = Paint()
      ..color = _white06
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    canvas.drawRRect(borderRRect.inflate(2), glowPaint);
  }

  void _drawGridDots(
    Canvas canvas,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
    double effectiveSize,
  ) {
    final dotPaint = Paint()
      ..color = _white04
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (int row = startRow; row <= endRow + 1; row++) {
      for (int col = startCol; col <= endCol + 1; col++) {
        final x = col * effectiveSize - cellGap / 2;
        final y = row * effectiveSize - cellGap / 2;
        canvas.drawCircle(Offset(x, y), 0.5, dotPaint);
      }
    }
  }

  void _drawCell(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
    Paint paint,
    Map<int, TextPainter> numberPainters,
    ui.Shader unrevealedHighlightShader,
    ui.Shader revealedShadowTopShader,
    ui.Shader revealedShadowLeftShader,
    bool drawTextures,
    bool drawBorders,
  ) {
    switch (cell.state) {
      case CellState.unrevealed:
        _drawUnrevealedCell(canvas, cell, biome, rect, rrect, paint,
            unrevealedHighlightShader, drawTextures, drawBorders);

      case CellState.revealed:
        _drawRevealedCell(canvas, cell, biome, rect, rrect, paint,
            numberPainters, revealedShadowTopShader, revealedShadowLeftShader);

      case CellState.flagged:
        _drawFlaggedCell(canvas, cell, biome, rect, rrect, paint);

      case CellState.detonated:
        _drawDetonatedCell(canvas, cell, rect, rrect, paint);
    }
  }

  void _drawUnrevealedCell(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
    Paint paint,
    ui.Shader unrevealedHighlightShader,
    bool drawTextures,
    bool drawBorders,
  ) {
    final x = rect.left;
    final y = rect.top;

    // Base color with subtle variation based on position
    final skinned = _cellColor(biome);
    final baseColor = cell.isDimmed ? skinned.withValues(alpha: 0.5) : skinned;

    // Draw cell with 3D raised effect
    // Bottom shadow (stronger for more depth)
    final shadowRRect = RRect.fromRectAndRadius(
      rect.shift(const Offset(0, 2.0)),
      const Radius.circular(4),
    );
    paint.color = _black45;
    canvas.drawRRect(shadowRRect, paint);

    // Main cell body
    paint.color = baseColor;
    canvas.drawRRect(rrect, paint);

    // Top-to-bottom gradient for 3D raised look (cached shader, needs translate)
    canvas.save();
    canvas.translate(x, y);
    paint.shader = unrevealedHighlightShader;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, rect.width, rect.height),
        const Radius.circular(4),
      ),
      paint,
    );
    paint.shader = null;
    canvas.restore();

    // Crisp 3D stone bevel edges (top/left highlight + bottom/right shadow)
    if (drawBorders) {
      final bevelHighlight = Paint()
        ..color = _white25
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x + 3, y + 1),
        Offset(x + rect.width - 3, y + 1),
        bevelHighlight,
      );
      canvas.drawLine(
        Offset(x + 1, y + 3),
        Offset(x + 1, y + rect.height - 3),
        bevelHighlight,
      );
      final bevelShadow = Paint()
        ..color = _black30
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(x + 3, y + rect.height - 1),
        Offset(x + rect.width - 3, y + rect.height - 1),
        bevelShadow,
      );
      canvas.drawLine(
        Offset(x + rect.width - 1, y + 3),
        Offset(x + rect.width - 1, y + rect.height - 3),
        bevelShadow,
      );
    }

    // Crosshatch texture pattern — skip when zoomed out
    if (drawTextures) {
      _drawCellTexture(canvas, cell, biome, rect, rrect);
    }

    // Bright outer border — skip when zoomed out
    if (drawBorders) {
      // Top edge
      paint.color = _white12;
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.0;
      canvas.drawLine(
        Offset(x + 4, y + 0.5),
        Offset(x + cellSize - 4, y + 0.5),
        paint,
      );
      // Left edge
      canvas.drawLine(
        Offset(x + 0.5, y + 4),
        Offset(x + 0.5, y + cellSize - 4),
        paint,
      );

      // Bottom-right darker edge
      paint.color = _black20;
      canvas.drawLine(
        Offset(x + 4, y + cellSize - 0.5),
        Offset(x + cellSize - 4, y + cellSize - 0.5),
        paint,
      );
      canvas.drawLine(
        Offset(x + cellSize - 0.5, y + 4),
        Offset(x + cellSize - 0.5, y + cellSize - 4),
        paint,
      );
      paint.style = PaintingStyle.fill;
    }

    // Shimmer glow overlay for loot
    if (cell.hasShimmer) {
      _drawShimmerEffect(canvas, rect, rrect);
    }

    // Hot cell pulsing border
    if (cell.isHot) {
      final hotPhase = sin(shimmerPhase * 2 * pi) * 0.3 + 0.5;
      paint.color = const Color(0xFFFF5722).withValues(alpha: hotPhase);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(0.5), const Radius.circular(5)),
        paint,
      );

      // Inner hot glow
      paint.color = const Color(0xFFFF5722).withValues(alpha: hotPhase * 0.15);
      paint.style = PaintingStyle.fill;
      canvas.drawRRect(rrect, paint);
    }

    // Targeting indicator
    if (isTargeting) {
      final targetPhase = sin(shimmerPhase * 4 * pi) * 0.2 + 0.4;
      paint.color = const Color(0xFF00E5FF).withValues(alpha: targetPhase);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(0.5), const Radius.circular(5)),
        paint,
      );
      paint.style = PaintingStyle.fill;
    }
  }

  /// Draw a subtle texture pattern on unrevealed cells.
  /// Uses the cell position as a deterministic seed to pick one of two
  /// lightweight patterns. No clipping — patterns are drawn within cell bounds.
  void _drawCellTexture(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
  ) {
    final x = rect.left;
    final y = rect.top;

    // Deterministic hash — pick one of two cheap patterns
    final hash = (cell.row * 7919 + cell.col * 7927) & 0xFFFF;
    final patternType = hash % 2;

    final texturePaint = Paint()
      ..color = biome.secondaryColor.withValues(alpha: 0.08)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    if (patternType == 0) {
      // 3 diagonal lines (top-left to bottom-right) — no clip needed
      canvas.drawLine(Offset(x + 4, y), Offset(x + 24, y + 20), texturePaint);
      canvas.drawLine(Offset(x + 12, y), Offset(x + 32, y + 20), texturePaint);
      canvas.drawLine(Offset(x + 20, y), Offset(x + 40, y + 20), texturePaint);
    } else {
      // 3 diagonal lines (opposite direction)
      canvas.drawLine(Offset(x + 36, y), Offset(x + 16, y + 20), texturePaint);
      canvas.drawLine(Offset(x + 28, y), Offset(x + 8, y + 20), texturePaint);
      canvas.drawLine(Offset(x + 20, y), Offset(x, y + 20), texturePaint);
    }

    // Subtle center emblem — small diamond
    final cx = x + cellSize / 2;
    final cy = y + cellSize / 2;
    final emblemSize = cellSize * 0.15;
    final emblemPath = Path()
      ..moveTo(cx, cy - emblemSize)
      ..lineTo(cx + emblemSize, cy)
      ..lineTo(cx, cy + emblemSize)
      ..lineTo(cx - emblemSize, cy)
      ..close();
    texturePaint.color = _white05;
    texturePaint.style = PaintingStyle.fill;
    canvas.drawPath(emblemPath, texturePaint);
  }

  // Reusable paint for shimmer effects
  static final _shimmerPaint = Paint();

  void _drawShimmerEffect(Canvas canvas, Rect rect, RRect rrect) {
    final sinVal = sin(shimmerPhase * 2 * pi);

    // Golden glow overlay
    _shimmerPaint.color = const Color(0xFFFFD700).withValues(alpha: 0.15 + 0.1 * sinVal);
    _shimmerPaint.style = PaintingStyle.fill;
    canvas.drawRRect(rrect, _shimmerPaint);

    // Shimmer border glow
    _shimmerPaint.color = const Color(0xFFFFD700).withValues(alpha: 0.4 + 0.2 * sinVal);
    _shimmerPaint.style = PaintingStyle.stroke;
    _shimmerPaint.strokeWidth = 1.5;
    canvas.drawRRect(rrect, _shimmerPaint);
    _shimmerPaint.style = PaintingStyle.fill;

    // Single 4-pointed star sparkle (skip cross sparkle for perf)
    final cx = rect.left + cellSize / 2;
    final cy = rect.top + cellSize / 2;
    final sparkleSize = cellSize * 0.12;
    _shimmerPaint.color = const Color(0xFFFFD700)
        .withValues(alpha: 0.5 + 0.3 * sin(shimmerPhase * 2 * pi + 1.0));

    final sparklePath = Path()
      ..moveTo(cx, cy - sparkleSize)
      ..lineTo(cx + sparkleSize * 0.3, cy)
      ..lineTo(cx, cy + sparkleSize)
      ..lineTo(cx - sparkleSize * 0.3, cy)
      ..close();
    canvas.drawPath(sparklePath, _shimmerPaint);
  }

  void _drawRevealedCell(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
    Paint paint,
    Map<int, TextPainter> numberPainters,
    ui.Shader revealedShadowTopShader,
    ui.Shader revealedShadowLeftShader,
  ) {
    // Revealed cell — flat, sunken, clearly different from unrevealed
    paint.color = _revealedColor(biome);
    canvas.drawRRect(rrect, paint);

    // Dark overlay to push it further back
    paint.color = _black25;
    canvas.drawRRect(rrect, paint);

    // Inner shadow on all edges using cached shaders — reuse paint
    canvas.save();
    canvas.translate(rect.left, rect.top);
    final localRRect = rrect.shift(Offset(-rect.left, -rect.top));

    paint.shader = revealedShadowTopShader;
    canvas.drawRRect(localRRect, paint);

    paint.shader = revealedShadowLeftShader;
    canvas.drawRRect(localRRect, paint);
    paint.shader = null;

    canvas.restore();

    // Thin dark border to define the cell edge
    paint.color = _black30;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.5;
    canvas.drawRRect(rrect, paint);
    paint.style = PaintingStyle.fill;

    // Draw adjacent mines number using cached TextPainter
    if (cell.adjacentMines > 0) {
      final tp = numberPainters[cell.adjacentMines]!;
      tp.paint(
        canvas,
        Offset(
          rect.left + (cellSize - tp.width) / 2,
          rect.top + (cellSize - tp.height) / 2,
        ),
      );
    } else {
      // Empty revealed cell — subtle inner dot
      paint.color = _white03;
      canvas.drawCircle(
        Offset(rect.left + cellSize / 2, rect.top + cellSize / 2),
        1.2,
        paint,
      );
    }
  }

  void _drawFlaggedCell(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
    Paint paint,
  ) {
    final x = rect.left;
    final y = rect.top;

    // Base cell (slightly darkened)
    paint.color = _cellColor(biome).withValues(alpha: 0.75);
    canvas.drawRRect(rrect, paint);

    // Danger tint using flag color
    paint.color = _flagColor.withValues(alpha: 0.08);
    canvas.drawRRect(rrect, paint);

    // Flag border
    paint.color = _flagColor.withValues(alpha: 0.4);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.5;
    canvas.drawRRect(rrect, paint);

    // Draw flag icon
    final cx = x + cellSize / 2;
    final cy = y + cellSize / 2;

    // Flag pole
    paint.color = _white90;
    paint.strokeWidth = 1.8;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - 1, cy - cellSize * 0.25),
      Offset(cx - 1, cy + cellSize * 0.28),
      paint,
    );

    // Flag pennant (triangle)
    paint.color = _flagColor;
    paint.style = PaintingStyle.fill;
    final flagPath = Path()
      ..moveTo(cx - 1, cy - cellSize * 0.25)
      ..lineTo(cx + cellSize * 0.22, cy - cellSize * 0.12)
      ..lineTo(cx - 1, cy)
      ..close();
    canvas.drawPath(flagPath, paint);

    // Flag pennant highlight
    final highlightPath = Path()
      ..moveTo(cx - 1, cy - cellSize * 0.25)
      ..lineTo(cx + cellSize * 0.12, cy - cellSize * 0.18)
      ..lineTo(cx - 1, cy - cellSize * 0.12)
      ..close();
    paint.color = Color.lerp(
      _flagColor,
      Colors.white,
      0.3,
    )!.withValues(alpha: 0.5);
    canvas.drawPath(highlightPath, paint);

    // Base of pole (small platform)
    paint.color = _white60;
    paint.strokeWidth = 2.0;
    paint.strokeCap = StrokeCap.round;
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - cellSize * 0.12, cy + cellSize * 0.28),
      Offset(cx + cellSize * 0.1, cy + cellSize * 0.28),
      paint,
    );
    paint.style = PaintingStyle.fill;
    paint.strokeCap = StrokeCap.butt;
  }

  void _drawDetonatedCell(
    Canvas canvas,
    Cell cell,
    Rect rect,
    RRect rrect,
    Paint paint,
  ) {
    final x = rect.left;
    final y = rect.top;
    final center = Offset(x + cellSize / 2, y + cellSize / 2);

    // Dark red base with gradient
    final bgColor = cell.isShadowMine
        ? const Color(0xFF2D0035)
        : const Color(0xFFB71C1C);
    paint.color = bgColor;
    canvas.drawRRect(rrect, paint);

    // Radial glow from center
    final glowPaint = Paint()
      ..shader = ui.Gradient.radial(center, cellSize * 0.5, [
        cell.isShadowMine
            ? const Color(0xFF9C27B0).withValues(alpha: 0.4)
            : const Color(0xFFFF6F00).withValues(alpha: 0.5),
        Colors.transparent,
      ]);
    canvas.drawRRect(rrect, glowPaint);

    // Mine body (slightly larger circle with shadow)
    final mineShadow = Paint()..color = _black30;
    canvas.drawCircle(center + const Offset(1, 1), cellSize * 0.16, mineShadow);

    final mineBody = Paint()
      ..color = cell.isShadowMine ? const Color(0xFFCE93D8) : Colors.white;
    canvas.drawCircle(center, cellSize * 0.16, mineBody);

    // Inner highlight on mine
    final mineHighlight = Paint()..color = _white60;
    canvas.drawCircle(
      center + Offset(-cellSize * 0.04, -cellSize * 0.04),
      cellSize * 0.06,
      mineHighlight,
    );

    // Radiating spikes
    final spikePaint = Paint()
      ..color = cell.isShadowMine
          ? const Color(0xFFCE93D8).withValues(alpha: 0.8)
          : Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      canvas.drawLine(
        Offset(
          center.dx + cellSize * 0.18 * cos(angle),
          center.dy + cellSize * 0.18 * sin(angle),
        ),
        Offset(
          center.dx + cellSize * 0.30 * cos(angle),
          center.dy + cellSize * 0.30 * sin(angle),
        ),
        spikePaint,
      );
    }

    // Small dots at spike tips
    final dotPaint = Paint()..color = spikePaint.color;
    for (int i = 0; i < 8; i++) {
      final angle = i * pi / 4;
      canvas.drawCircle(
        Offset(
          center.dx + cellSize * 0.30 * cos(angle),
          center.dy + cellSize * 0.30 * sin(angle),
        ),
        1.5,
        dotPaint,
      );
    }

    // Danger border
    final dangerBorder = Paint()
      ..color = cell.isShadowMine
          ? const Color(0xFF9C27B0).withValues(alpha: 0.6)
          : const Color(0xFFFF5252).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, dangerBorder);
  }

  static Color _numberColor(int number) {
    return switch (number) {
      1 => const Color(0xFF64B5F6), // bright blue
      2 => const Color(0xFF81C784), // bright green
      3 => const Color(0xFFFF8A65), // bright orange-red
      4 => const Color(0xFFCE93D8), // bright purple
      5 => const Color(0xFFFFB74D), // bright amber
      6 => const Color(0xFF4DD0E1), // bright cyan
      7 => const Color(0xFFE0E0E0), // light grey (visible on dark)
      8 => const Color(0xFFBCAAA4), // warm grey
      _ => Colors.white,
    };
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) {
    return oldDelegate.board != board ||
        oldDelegate.isTargeting != isTargeting ||
        oldDelegate.shimmerPhase != shimmerPhase ||
        oldDelegate.skin.id != skin.id ||
        oldDelegate.viewportX != viewportX ||
        oldDelegate.viewportY != viewportY ||
        oldDelegate.zoomLevel != zoomLevel;
  }
}
