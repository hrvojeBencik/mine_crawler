import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../domain/entities/biome_config.dart';
import '../../domain/entities/cell.dart';

class CellWidget extends StatelessWidget {
  final Cell cell;
  final BiomeConfig biome;
  final double size;
  final bool isTargeting;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CellWidget({
    super.key,
    required this.cell,
    required this.biome,
    required this.size,
    this.isTargeting = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    Widget result = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _cellColor,
        borderRadius: BorderRadius.circular(3),
        border: _cellBorder,
        boxShadow: _cellShadow,
      ),
      child: Center(child: _cellContent),
    );

    // Pulsing glow for magneted (shimmer) cells — per D-07
    if (cell.hasShimmer && cell.state == CellState.unrevealed) {
      result = result
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .boxShadow(
            begin: const BoxShadow(
              color: Color(0x0000E5FF),
              blurRadius: 0,
              spreadRadius: 0,
            ),
            end: const BoxShadow(
              color: Color(0xCC00E5FF),
              blurRadius: 14,
              spreadRadius: 4,
            ),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeInOut,
          );
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: result,
    );
  }

  Color get _cellColor {
    switch (cell.state) {
      case CellState.unrevealed:
        return cell.isDimmed
            ? biome.cellColor.withValues(alpha: 0.5)
            : biome.cellColor;
      case CellState.revealed:
        return biome.cellRevealedColor;
      case CellState.flagged:
        return biome.cellColor.withValues(alpha: 0.8);
      case CellState.detonated:
        return cell.isShadowMine
            ? const Color(0xFF4A0000)
            : const Color(0xFFB71C1C);
    }
  }

  Border? get _cellBorder {
    if (isTargeting) {
      return Border.all(color: const Color(0xFF00BCD4), width: 2);
    }
    if (cell.isHot && cell.state == CellState.unrevealed) {
      return Border.all(
        color: const Color(0xFFF44336).withValues(alpha: 0.8),
        width: 1.5,
      );
    }
    if (cell.hasShimmer && cell.state == CellState.unrevealed) {
      return Border.all(
        color: const Color(0xFF00E5FF).withValues(alpha: 0.6),
        width: 1.5,
      );
    }
    return null;
  }

  List<BoxShadow>? get _cellShadow {
    if (cell.hasShimmer && cell.state == CellState.unrevealed) {
      return [
        BoxShadow(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.4),
          blurRadius: 8,
          spreadRadius: 2,
        ),
      ];
    }
    if (cell.isHot && cell.state == CellState.unrevealed) {
      return [
        BoxShadow(
          color: const Color(0xFFF44336).withValues(alpha: 0.4),
          blurRadius: 8,
          spreadRadius: 2,
        ),
      ];
    }
    return null;
  }

  Widget? get _cellContent {
    switch (cell.state) {
      case CellState.unrevealed:
        if (cell.hasShimmer) {
          return Icon(
            Icons.auto_awesome,
            size: size * 0.4,
            color: const Color(0xFF00E5FF).withValues(alpha: 0.8),
          );
        }
        return null;
      case CellState.revealed:
        if (cell.adjacentMines > 0) {
          return Text(
            '${cell.adjacentMines}',
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.w800,
              color: _numberColor(cell.adjacentMines),
              height: 1,
            ),
          );
        }
        return null;
      case CellState.flagged:
        return Icon(
          Icons.flag_rounded,
          size: size * 0.5,
          color: const Color(0xFFFF5252),
        );
      case CellState.detonated:
        return Icon(Icons.brightness_7, size: size * 0.5, color: Colors.white);
    }
  }

  static Color _numberColor(int number) {
    return switch (number) {
      1 => const Color(0xFF42A5F5), // blue
      2 => const Color(0xFF66BB6A), // green
      3 => const Color(0xFFEF5350), // red
      4 => const Color(0xFFAB47BC), // purple
      5 => const Color(0xFF8D6E63), // brown
      6 => const Color(0xFF26A69A), // teal
      7 => const Color(0xFF424242), // dark
      8 => const Color(0xFF78909C), // grey
      _ => Colors.white,
    };
  }
}
