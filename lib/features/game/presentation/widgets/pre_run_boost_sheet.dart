import 'package:flutter/material.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../domain/entities/run_boost.dart';

class PreRunBoostResult {
  final List<RunBoostType> boosts;
  final bool hasCoinMultiplier;

  const PreRunBoostResult({this.boosts = const [], this.hasCoinMultiplier = false});
}

class PreRunBoostSheet extends StatefulWidget {
  final bool isPremium;

  const PreRunBoostSheet({super.key, this.isPremium = false});

  @override
  State<PreRunBoostSheet> createState() => _PreRunBoostSheetState();

  static Future<PreRunBoostResult?> show(BuildContext context, {bool isPremium = false}) {
    return showModalBottomSheet<PreRunBoostResult>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PreRunBoostSheet(isPremium: isPremium),
    );
  }
}

class _PreRunBoostSheetState extends State<PreRunBoostSheet> {
  final Set<RunBoostType> _selected = {};
  bool _coinMultiplier = false;
  bool _isLoadingAd = false;
  static bool _sessionAdUsed = false;

  int get _totalCost => _selected.fold(0, (sum, b) => sum + b.cost);
  int get _balance => getIt<CoinsLocalDataSource>().getBalance();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A0E21),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: Colors.white10),
          left: BorderSide(color: Colors.white10),
          right: BorderSide(color: Colors.white10),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('GEAR UP', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              Row(children: [
                const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD700), size: 20),
                const SizedBox(width: 4),
                Text('$_balance', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: RunBoostType.values.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (_, index) {
                final boost = RunBoostType.values[index];
                final isSelected = _selected.contains(boost);
                final canAfford = _balance >= _totalCost + (isSelected ? 0 : boost.cost);
                return _BoostCard(
                  boost: boost, isSelected: isSelected, enabled: isSelected || canAfford,
                  onTap: () => _toggleBoost(boost, canAfford),
                );
              },
            ),
          ),
          if (!widget.isPremium && !_sessionAdUsed) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _isLoadingAd ? null : _watchCoinMultiplierAd,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _coinMultiplier ? const Color(0xFFFFD700).withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                  border: Border.all(color: _coinMultiplier ? const Color(0xFFFFD700).withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(children: [
                  Icon(_coinMultiplier ? Icons.check_circle_rounded : Icons.play_circle_outline_rounded,
                    color: _coinMultiplier ? const Color(0xFFFFD700) : Colors.white54, size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    _coinMultiplier ? '2x coins active!' : 'Watch ad for 2x coins this run',
                    style: TextStyle(color: _coinMultiplier ? const Color(0xFFFFD700) : Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                  )),
                  if (_isLoadingAd) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54)),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                _totalCost > 0 ? 'START RUN  •  $_totalCost coins' : 'START RUN',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, const PreRunBoostResult()),
            child: Text('Skip', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _toggleBoost(RunBoostType boost, bool canAfford) {
    HapticService.instance.light();
    setState(() {
      if (_selected.contains(boost)) {
        _selected.remove(boost);
      } else if (canAfford) {
        _selected.add(boost);
      }
    });
  }

  void _watchCoinMultiplierAd() {
    setState(() => _isLoadingAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () {
        if (mounted) setState(() { _coinMultiplier = true; _isLoadingAd = false; _sessionAdUsed = true; });
        getIt<AnalyticsService>().logCoinMultiplierWatched();
      },
      onFailed: () {
        if (mounted) setState(() => _isLoadingAd = false);
      },
    );
  }

  void _onStart() {
    if (_totalCost > 0) {
      getIt<CoinsLocalDataSource>().spendCoins(_totalCost);
      getIt<AnalyticsService>().logBoostPurchased(
        boostTypes: _selected.map((b) => b.name).toList(),
        totalCost: _totalCost,
        coinBalance: _balance - _totalCost,
      );
    }
    Navigator.pop(context, PreRunBoostResult(boosts: _selected.toList(), hasCoinMultiplier: _coinMultiplier));
  }
}

class _BoostCard extends StatelessWidget {
  final RunBoostType boost;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  const _BoostCard({required this.boost, required this.isSelected, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 90,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected
              ? boost.color.withValues(alpha: 0.15)
              : enabled
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.02),
          border: Border.all(
            color: isSelected
                ? boost.color.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: enabled ? 0.1 : 0.05),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(boost.icon, color: enabled ? boost.color : Colors.white24, size: 28),
            const SizedBox(height: 6),
            Text(boost.label, style: TextStyle(color: enabled ? Colors.white : Colors.white38, fontSize: 11, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.monetization_on_rounded, size: 12, color: enabled ? const Color(0xFFFFD700) : Colors.white24),
              const SizedBox(width: 2),
              Text('${boost.cost}', style: TextStyle(color: enabled ? const Color(0xFFFFD700) : Colors.white24, fontSize: 11, fontWeight: FontWeight.w600)),
            ]),
          ],
        ),
      ),
    );
  }
}
