import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/cell.dart';

/// A brief, auto-dismissing notification shown when picking up a loot type
/// the player has already seen before.
class LootToast extends StatefulWidget {
  final LootType loot;
  final int coinAmount;
  final VoidCallback onComplete;

  const LootToast({
    super.key,
    required this.loot,
    required this.coinAmount,
    required this.onComplete,
  });

  @override
  State<LootToast> createState() => _LootToastState();
}

class _LootToastState extends State<LootToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
    ]).animate(_controller);

    _slideAnim = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 15,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 55),
      TweenSequenceItem(
        tween: Tween(
          begin: Offset.zero,
          end: const Offset(0, -0.3),
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    _controller.forward();
    HapticFeedback.lightImpact();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Positioned(
          bottom: MediaQuery.of(context).size.height * 0.15,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: SlideTransition(
              position: _slideAnim,
              child: Opacity(
                opacity: _fadeAnim.value.clamp(0.0, 1.0),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _lootColor.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _lootColor.withValues(alpha: 0.15),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _lootColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _lootIcon,
                            size: 18,
                            color: _lootColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _lootLabel,
                          style: TextStyle(
                            color: _lootColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String get _lootLabel => switch (widget.loot) {
        LootType.scanner => '+Scanner',
        LootType.shield => '+Shield',
        LootType.medkit => '+Medkit',
        LootType.magnet => '+Magnet',
        LootType.doubleScore => '+Double Score',
        LootType.scoreGem => '+100 Score!',
        LootType.coins => '+${widget.coinAmount} Coins!',
      };

  IconData get _lootIcon => switch (widget.loot) {
        LootType.scanner => Icons.radar_rounded,
        LootType.shield => Icons.shield_rounded,
        LootType.medkit => Icons.favorite_rounded,
        LootType.magnet => Icons.attractions_rounded,
        LootType.doubleScore => Icons.star_rounded,
        LootType.scoreGem => Icons.diamond_rounded,
        LootType.coins => Icons.monetization_on_rounded,
      };

  Color get _lootColor => switch (widget.loot) {
        LootType.scanner => const Color(0xFF00E5FF),
        LootType.shield => const Color(0xFF448AFF),
        LootType.medkit => const Color(0xFF69F0AE),
        LootType.magnet => const Color(0xFFE040FB),
        LootType.doubleScore => const Color(0xFFFFD740),
        LootType.scoreGem => const Color(0xFFFFAB00),
        LootType.coins => const Color(0xFFFFD700),
      };
}
