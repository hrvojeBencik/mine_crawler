import 'dart:math' show cos, pi, sin;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../../core/theme/app_colors.dart';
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
    with SingleTickerProviderStateMixin {
  static const double _baseCellSize = 40.0;
  static const double _cellGap = 2.0;

  Offset _lastFocalPoint = Offset.zero;
  double _startScale = 1.0;
  bool _isPanning = false;
  Offset _scaleStartFocal = Offset.zero;

  // Local tracking to avoid reading stale BLoC state during gestures
  double _localZoom = 1.0;
  double _localVpX = 0.0;
  double _localVpY = 0.0;

  // Animation controller for subtle cell shimmer
  late AnimationController _shimmerController;

  // Active cell skin — re-read from Hive on every build so mid-game
  // changes (e.g. pause → settings → change skin → resume) apply immediately.
  CellSkin get _activeSkin =>
      CellSkin.fromId(getIt<SkinsLocalDataSource>().getActiveSkin());

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      buildWhen: (prev, curr) =>
          prev.board != curr.board ||
          prev.targetingPowerUp != curr.targetingPowerUp,
      builder: (context, state) {
        if (state.board == null) return const SizedBox.shrink();

        return GestureDetector(
          onScaleStart: (details) {
            _lastFocalPoint = details.focalPoint;
            _scaleStartFocal = details.focalPoint;
            _isPanning = false;
            // Snapshot current state locally to avoid stale reads
            _startScale = state.board!.zoomLevel;
            _localZoom = state.board!.zoomLevel;
            _localVpX = state.board!.viewportX;
            _localVpY = state.board!.viewportY;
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

            // Emit a single atomic update with absolute values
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
          },
          onScaleEnd: (_) {
            _isPanning = false;
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Ensure screen dimensions are stored on the board
              final board = state.board!;
              if (board.screenWidth == 0 || board.screenHeight == 0) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<GameBloc>().add(
                    SetViewport(
                      viewportX: board.viewportX,
                      viewportY: board.viewportY,
                      zoomLevel: board.zoomLevel,
                      screenWidth: constraints.maxWidth,
                      screenHeight: constraints.maxHeight,
                    ),
                  );
                });
              }
              return ClipRect(
                child: AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _BoardPainter(
                        board: state.board!,
                        cellSize: _baseCellSize,
                        cellGap: _cellGap,
                        isTargeting: state.targetingPowerUp != null,
                        shimmerPhase: _shimmerController.value,
                        skin: _activeSkin,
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
  (int row, int col) _screenToCell(Offset localPosition, Board board) {
    final zoom = board.zoomLevel;
    final effectiveSize = _baseCellSize + _cellGap;

    final worldX = board.viewportX + localPosition.dx / zoom;
    final worldY = board.viewportY + localPosition.dy / zoom;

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

  /// Convert cell (row, col) to screen position for the action popup.
  Offset _cellToScreen(int row, int col, Board board) {
    final zoom = board.zoomLevel;
    final effectiveSize = _baseCellSize + _cellGap;
    final worldX = col * effectiveSize + _baseCellSize / 2;
    final worldY = row * effectiveSize + _baseCellSize / 2;
    return Offset(
      (worldX - board.viewportX) * zoom,
      (worldY - board.viewportY) * zoom,
    );
  }

  void _showCellActionPopup(
    BuildContext context,
    GameState state,
    Offset screenPos,
    int row,
    int col,
    Cell cell,
  ) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) {
        // Get the RenderBox of this widget to convert local to global
        final renderBox = context.findRenderObject() as RenderBox;
        final globalPos = renderBox.localToGlobal(screenPos);

        return _CellActionPopup(
          position: globalPos,
          isFlagged: cell.state == CellState.flagged,
          onReveal: () {
            entry.remove();
            HapticFeedback.lightImpact();
            context.read<GameBloc>().add(RevealCell(row: row, col: col));
          },
          onFlag: () {
            entry.remove();
            HapticFeedback.mediumImpact();
            context.read<GameBloc>().add(ToggleFlag(row: row, col: col));
          },
          onDismiss: () => entry.remove(),
        );
      },
    );

    overlay.insert(entry);
  }

  Widget _buildTapLayer(
    BuildContext context,
    GameState state,
    BoxConstraints constraints,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (details) {
        if (state.board == null || _isPanning) return;

        final (row, col) = _screenToCell(details.localPosition, state.board!);

        // Skip taps outside finite board bounds
        if (!GameEngine.isInBounds(state.board!, row, col)) return;

        final cell = _getCellAt(state.board!, row, col);

        // Chord reveal works in both modes
        if (cell != null &&
            cell.state == CellState.revealed &&
            cell.adjacentMines > 0) {
          HapticFeedback.lightImpact();
          context.read<GameBloc>().add(ChordReveal(row: row, col: col));
          return;
        }

        if (FlagModeService.instance.isTapToChoose) {
          // Tap-to-choose: show action popup for unrevealed/flagged cells
          if (cell != null &&
              (cell.state == CellState.unrevealed ||
                  cell.state == CellState.flagged)) {
            HapticFeedback.selectionClick();
            final screenPos = _cellToScreen(row, col, state.board!);
            _showCellActionPopup(context, state, screenPos, row, col, cell);
          }
        } else {
          // Long-press mode: tap always reveals
          HapticFeedback.lightImpact();
          context.read<GameBloc>().add(RevealCell(row: row, col: col));
        }
      },
      onLongPressStart: FlagModeService.instance.isLongPress
          ? (details) {
              if (state.board == null) return;
              final (row, col) = _screenToCell(
                details.localPosition,
                state.board!,
              );
              if (!GameEngine.isInBounds(state.board!, row, col)) return;
              HapticFeedback.mediumImpact();
              context.read<GameBloc>().add(ToggleFlag(row: row, col: col));
            }
          : null,
      child: SizedBox(
        width: constraints.maxWidth,
        height: constraints.maxHeight,
      ),
    );
  }
}

/// Floating popup that appears near a tapped cell, letting the user
/// choose between revealing or flagging.
class _CellActionPopup extends StatelessWidget {
  final Offset position;
  final bool isFlagged;
  final VoidCallback onReveal;
  final VoidCallback onFlag;
  final VoidCallback onDismiss;

  const _CellActionPopup({
    required this.position,
    required this.isFlagged,
    required this.onReveal,
    required this.onFlag,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    // Position the popup above the cell, centered horizontally
    const popupWidth = 120.0;
    const popupHeight = 48.0;
    const offset = 30.0; // distance above the tap point

    final left = (position.dx - popupWidth / 2).clamp(
      8.0,
      MediaQuery.of(context).size.width - popupWidth - 8.0,
    );
    final top = (position.dy - popupHeight - offset).clamp(
      8.0,
      MediaQuery.of(context).size.height - popupHeight - 8.0,
    );

    return Stack(
      children: [
        // Dismiss layer
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),
        ),
        // Popup
        Positioned(
          left: left,
          top: top,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: popupWidth,
              height: popupHeight,
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Reveal button
                  if (!isFlagged)
                    Expanded(
                      child: GestureDetector(
                        onTap: onReveal,
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.open_in_full_rounded,
                              size: 20,
                              color: const Color(0xFF81C784),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Reveal',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!isFlagged)
                    Container(
                      width: 1,
                      height: 28,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  // Flag / Unflag button
                  Expanded(
                    child: GestureDetector(
                      onTap: onFlag,
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isFlagged
                                ? Icons.flag_outlined
                                : Icons.flag_rounded,
                            size: 20,
                            color: const Color(0xFFFF5252),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isFlagged ? 'Unflag' : 'Flag',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

  /// Whether we're using the default classic skin (skip color overrides).
  late final bool _isClassic = skin.id == CellSkinId.classic;

  _BoardPainter({
    required this.board,
    required this.cellSize,
    required this.cellGap,
    required this.isTargeting,
    required this.shimmerPhase,
    required this.skin,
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
    final zoom = board.zoomLevel;
    final vpX = board.viewportX;
    final vpY = board.viewportY;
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
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    // Draw subtle background grid dots at intersections
    _drawGridDots(canvas, startRow, startCol, endRow, endCol, effectiveSize);

    final isFinite = board.boardRows > 0 && board.boardCols > 0;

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

        // Use neutral biome for finite classic boards, otherwise zone-based
        final BiomeConfig biome;
        if (isFinite) {
          biome = BiomeConfig.classic;
        } else {
          final distance = GameEngine.cellDistanceToSpawn(
            row,
            col,
            spawnRow,
            spawnCol,
          );
          final zone = GameEngine.getZoneForDistance(distance);
          biome = BiomeConfig.forZone(zone);
        }

        // Try to get the actual cell from the board chunks
        final chunkX = row >= 0
            ? row ~/ GameEngine.chunkSize
            : (row - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final chunkY = col >= 0
            ? col ~/ GameEngine.chunkSize
            : (col - GameEngine.chunkSize + 1) ~/ GameEngine.chunkSize;
        final key = '$chunkX,$chunkY';

        if (board.chunks.containsKey(key)) {
          final chunk = board.chunks[key]!;
          final localR =
              ((row % GameEngine.chunkSize) + GameEngine.chunkSize) %
              GameEngine.chunkSize;
          final localC =
              ((col % GameEngine.chunkSize) + GameEngine.chunkSize) %
              GameEngine.chunkSize;
          final cell = chunk.cells[localR][localC];

          _drawCell(canvas, cell, biome, rect, rrect, paint, textPainter);
        } else {
          // Unloaded chunk - draw fog placeholder with subtle pulse
          final fogAlpha = 0.15 + 0.05 * sin(shimmerPhase * 2 * pi + col * 0.3);
          paint.color = _cellColor(biome).withValues(alpha: fogAlpha);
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
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(borderRRect, borderPaint);

    // Subtle outer glow
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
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
      ..color = Colors.white.withValues(alpha: 0.04)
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
    TextPainter textPainter,
  ) {
    switch (cell.state) {
      case CellState.unrevealed:
        _drawUnrevealedCell(canvas, cell, biome, rect, rrect, paint);

      case CellState.revealed:
        _drawRevealedCell(canvas, cell, biome, rect, rrect, paint, textPainter, zoom: board.zoomLevel);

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
    paint.color = Colors.black.withValues(alpha: 0.45);
    canvas.drawRRect(shadowRRect, paint);

    // Main cell body
    paint.color = baseColor;
    canvas.drawRRect(rrect, paint);

    // Top-to-bottom gradient for 3D raised look
    final highlightPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(x, y),
        Offset(x, y + cellSize),
        [
          Colors.white.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.04),
          Colors.black.withValues(alpha: 0.08),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRRect(rrect, highlightPaint);

    // Crosshatch texture pattern
    _drawCellTexture(canvas, cell, biome, rect, rrect);

    // Bright outer border (top-left highlight, bottom-right shadow)
    final topLeftBorder = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    // Top edge
    canvas.drawLine(
      Offset(x + 4, y + 0.5),
      Offset(x + cellSize - 4, y + 0.5),
      topLeftBorder,
    );
    // Left edge
    canvas.drawLine(
      Offset(x + 0.5, y + 4),
      Offset(x + 0.5, y + cellSize - 4),
      topLeftBorder,
    );

    // Bottom-right darker edge
    final bottomRightBorder = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(x + 4, y + cellSize - 0.5),
      Offset(x + cellSize - 4, y + cellSize - 0.5),
      bottomRightBorder,
    );
    canvas.drawLine(
      Offset(x + cellSize - 0.5, y + 4),
      Offset(x + cellSize - 0.5, y + cellSize - 4),
      bottomRightBorder,
    );

    // Shimmer glow overlay for loot
    if (cell.hasShimmer) {
      _drawShimmerEffect(canvas, rect, rrect);
    }

    // Hot cell pulsing border
    if (cell.isHot) {
      final hotPhase = sin(shimmerPhase * 2 * pi) * 0.3 + 0.5;
      final hotBorder = Paint()
        ..color = const Color(0xFFFF5722).withValues(alpha: hotPhase)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(0.5), const Radius.circular(5)),
        hotBorder,
      );

      // Inner hot glow
      final hotGlow = Paint()
        ..color = const Color(0xFFFF5722).withValues(alpha: hotPhase * 0.15);
      canvas.drawRRect(rrect, hotGlow);
    }

    // Targeting indicator
    if (isTargeting) {
      final targetPhase = sin(shimmerPhase * 4 * pi) * 0.2 + 0.4;
      final targetBorder = Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: targetPhase)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(0.5), const Radius.circular(5)),
        targetBorder,
      );
    }
  }

  /// Draw a subtle texture pattern on unrevealed cells.
  /// Uses the cell position as a deterministic seed to create varied patterns.
  void _drawCellTexture(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
  ) {
    final x = rect.left;
    final y = rect.top;

    // Deterministic hash from cell position for varied patterns
    final hash = (cell.row * 7919 + cell.col * 7927) & 0xFFFF;
    final patternType = hash % 4;

    canvas.save();
    canvas.clipRRect(rrect);

    final texturePaint = Paint()
      ..color = biome.secondaryColor.withValues(alpha: 0.08)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    if (patternType == 0) {
      // Diagonal lines (top-left to bottom-right)
      for (double d = -cellSize; d < cellSize * 2; d += 8) {
        canvas.drawLine(
          Offset(x + d, y),
          Offset(x + d + cellSize * 0.5, y + cellSize * 0.5),
          texturePaint,
        );
      }
    } else if (patternType == 1) {
      // Diagonal lines (opposite direction)
      for (double d = -cellSize; d < cellSize * 2; d += 8) {
        canvas.drawLine(
          Offset(x + cellSize - d, y),
          Offset(x + cellSize - d - cellSize * 0.5, y + cellSize * 0.5),
          texturePaint,
        );
      }
    } else if (patternType == 2) {
      // Subtle dots grid
      final dotPaint = Paint()
        ..color = biome.secondaryColor.withValues(alpha: 0.10);
      for (double dx = 6; dx < cellSize; dx += 10) {
        for (double dy = 6; dy < cellSize; dy += 10) {
          canvas.drawCircle(Offset(x + dx, y + dy), 1.0, dotPaint);
        }
      }
    } else {
      // Small cross pattern
      for (double dx = 8; dx < cellSize; dx += 14) {
        for (double dy = 8; dy < cellSize; dy += 14) {
          canvas.drawLine(
            Offset(x + dx - 2, y + dy),
            Offset(x + dx + 2, y + dy),
            texturePaint,
          );
          canvas.drawLine(
            Offset(x + dx, y + dy - 2),
            Offset(x + dx, y + dy + 2),
            texturePaint,
          );
        }
      }
    }

    // Subtle center emblem — small diamond shape
    final emblemPaint = Paint()..color = Colors.white.withValues(alpha: 0.05);
    final cx = x + cellSize / 2;
    final cy = y + cellSize / 2;
    final emblemSize = cellSize * 0.15;
    final emblemPath = Path()
      ..moveTo(cx, cy - emblemSize)
      ..lineTo(cx + emblemSize, cy)
      ..lineTo(cx, cy + emblemSize)
      ..lineTo(cx - emblemSize, cy)
      ..close();
    canvas.drawPath(emblemPath, emblemPaint);

    canvas.restore();
  }

  void _drawShimmerEffect(Canvas canvas, Rect rect, RRect rrect) {
    final x = rect.left;
    final y = rect.top;

    // Golden glow overlay
    final shimmerAlpha = 0.15 + 0.1 * sin(shimmerPhase * 2 * pi);
    final shimmerPaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: shimmerAlpha);
    canvas.drawRRect(rrect, shimmerPaint);

    // Shimmer border glow
    final shimmerBorder = Paint()
      ..color = const Color(
        0xFFFFD700,
      ).withValues(alpha: 0.4 + 0.2 * sin(shimmerPhase * 2 * pi))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, shimmerBorder);

    // Animated sparkle
    final cx = x + cellSize / 2;
    final cy = y + cellSize / 2;
    final sparkleSize = cellSize * 0.12;
    final sparkleAlpha = 0.5 + 0.3 * sin(shimmerPhase * 2 * pi + 1.0);

    final sparklePaint = Paint()
      ..color = const Color(0xFFFFD700).withValues(alpha: sparkleAlpha);

    // 4-pointed star sparkle
    final sparklePath = Path()
      ..moveTo(cx, cy - sparkleSize)
      ..lineTo(cx + sparkleSize * 0.3, cy)
      ..lineTo(cx, cy + sparkleSize)
      ..lineTo(cx - sparkleSize * 0.3, cy)
      ..close();
    canvas.drawPath(sparklePath, sparklePaint);

    // Cross sparkle (rotated 45)
    final crossPath = Path()
      ..moveTo(cx - sparkleSize * 0.7, cy)
      ..lineTo(cx, cy + sparkleSize * 0.15)
      ..lineTo(cx + sparkleSize * 0.7, cy)
      ..lineTo(cx, cy - sparkleSize * 0.15)
      ..close();
    canvas.drawPath(crossPath, sparklePaint);
  }

  void _drawRevealedCell(
    Canvas canvas,
    Cell cell,
    BiomeConfig biome,
    Rect rect,
    RRect rrect,
    Paint paint,
    TextPainter textPainter, {
    double zoom = 1.0,
  }) {
    // Revealed cell — flat, sunken, clearly different from unrevealed
    // Much darker base to contrast with raised unrevealed cells
    paint.color = _revealedColor(biome);
    canvas.drawRRect(rrect, paint);

    // Dark overlay to push it further back
    paint.color = Colors.black.withValues(alpha: 0.25);
    canvas.drawRRect(rrect, paint);

    // Inner shadow on all edges (sunken inset effect)
    final innerShadowTop = Paint()
      ..shader = ui.Gradient.linear(
        Offset(rect.left, rect.top),
        Offset(rect.left, rect.top + cellSize * 0.25),
        [Colors.black.withValues(alpha: 0.3), Colors.transparent],
      );
    canvas.drawRRect(rrect, innerShadowTop);

    final innerShadowLeft = Paint()
      ..shader = ui.Gradient.linear(
        Offset(rect.left, rect.top),
        Offset(rect.left + cellSize * 0.25, rect.top),
        [Colors.black.withValues(alpha: 0.15), Colors.transparent],
      );
    canvas.drawRRect(rrect, innerShadowLeft);

    // Thin dark border to define the cell edge
    final revealedBorder = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawRRect(rrect, revealedBorder);

    // Draw adjacent mines number
    if (cell.adjacentMines > 0) {
      final numColor = _numColor(cell.adjacentMines);
      final shadowBlur = zoom < 0.7 ? 6.0 * zoom : 6.0;
      final dropBlur = zoom < 0.7 ? 2.0 * zoom : 2.0;
      textPainter.text = TextSpan(
        text: '${cell.adjacentMines}',
        style: TextStyle(
          color: numColor,
          fontSize: cellSize * 0.50,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(color: numColor.withValues(alpha: 0.5), blurRadius: shadowBlur),
            Shadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: dropBlur,
              offset: const Offset(0, 1),
            ),
          ],
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          rect.left + (cellSize - textPainter.width) / 2,
          rect.top + (cellSize - textPainter.height) / 2,
        ),
      );
    } else {
      // Empty revealed cell — subtle inner dot
      paint.color = Colors.white.withValues(alpha: 0.03);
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
    final flagBorder = Paint()
      ..color = _flagColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rrect, flagBorder);

    // Draw flag icon — improved design
    final cx = x + cellSize / 2;
    final cy = y + cellSize / 2;

    // Flag pole
    final polePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - 1, cy - cellSize * 0.25),
      Offset(cx - 1, cy + cellSize * 0.28),
      polePaint,
    );

    // Flag pennant (triangle)
    final flagPaint = Paint()..color = _flagColor;
    final flagPath = Path()
      ..moveTo(cx - 1, cy - cellSize * 0.25)
      ..lineTo(cx + cellSize * 0.22, cy - cellSize * 0.12)
      ..lineTo(cx - 1, cy)
      ..close();
    canvas.drawPath(flagPath, flagPaint);

    // Flag pennant highlight
    final highlightPath = Path()
      ..moveTo(cx - 1, cy - cellSize * 0.25)
      ..lineTo(cx + cellSize * 0.12, cy - cellSize * 0.18)
      ..lineTo(cx - 1, cy - cellSize * 0.12)
      ..close();
    final highlightPaint = Paint()
      ..color = Color.lerp(
        _flagColor,
        Colors.white,
        0.3,
      )!.withValues(alpha: 0.5);
    canvas.drawPath(highlightPath, highlightPaint);

    // Base of pole (small platform)
    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - cellSize * 0.12, cy + cellSize * 0.28),
      Offset(cx + cellSize * 0.1, cy + cellSize * 0.28),
      basePaint,
    );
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
    final mineShadow = Paint()..color = Colors.black.withValues(alpha: 0.3);
    canvas.drawCircle(center + const Offset(1, 1), cellSize * 0.16, mineShadow);

    final mineBody = Paint()
      ..color = cell.isShadowMine ? const Color(0xFFCE93D8) : Colors.white;
    canvas.drawCircle(center, cellSize * 0.16, mineBody);

    // Inner highlight on mine
    final mineHighlight = Paint()..color = Colors.white.withValues(alpha: 0.6);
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
        oldDelegate.skin.id != skin.id;
  }
}
