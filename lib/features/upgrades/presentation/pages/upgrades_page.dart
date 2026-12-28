import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../coins/data/datasources/coins_local_datasource.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';
import '../../data/datasources/upgrades_local_datasource.dart';
import '../../domain/entities/upgrade.dart';

@RoutePage()
class UpgradesPage extends StatefulWidget {
  const UpgradesPage({super.key});

  @override
  State<UpgradesPage> createState() => _UpgradesPageState();
}

class _UpgradesPageState extends State<UpgradesPage> {
  final _upgrades = getIt<UpgradesLocalDataSource>();
  bool _isLoadingAd = false;
  static const int _freeCoinsReward = 150;

  Future<void> _buyUpgrade(UpgradeType type) async {
    final success = await _upgrades.purchaseUpgrade(type);
    if (!mounted) return;
    if (success) {
      HapticFeedback.mediumImpact();
      setState(() {});
      AppToast.success(
        context,
        '${type.name} upgraded to Lv.${_upgrades.getLevel(type)}!',
      );
    } else {
      AppToast.error(
        context,
        'Not enough coins!',
        icon: Icons.monetization_on_rounded,
      );
    }
  }

  void _watchAdForCoins() {
    if (_isLoadingAd) return;
    setState(() => _isLoadingAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () async {
        await getIt<CoinsLocalDataSource>().addCoins(_freeCoinsReward);
        getIt<AnalyticsService>().logRewardedAdCompleted(
          reward: 'upgrade_shop_coins',
        );
        if (mounted) {
          setState(() => _isLoadingAd = false);
          AppToast.success(context, '+$_freeCoinsReward coins earned!');
        }
      },
      onFailed: () {
        getIt<AnalyticsService>().logRewardedAdFailed(
          placement: 'upgrade_shop_coins',
        );
        if (mounted) {
          setState(() => _isLoadingAd = false);
          AppToast.info(
            context,
            'Ad not available right now. Try again.',
            icon: Icons.videocam_off_rounded,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = _upgrades.coinBalance;
    final isPremium = context.select<SubscriptionBloc, bool>(
      (bloc) => bloc.state.maybeWhen(
        loaded: (status, _) => status.isPremium,
        orElse: () => false,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Upgrades'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFFD700).withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFFFD700),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatNumber(balance),
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Permanent passive perks for Endless runs. Classic & Hardcore stay pure.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          if (!isPremium) ...[
            GestureDetector(
              onTap: _isLoadingAd ? null : _watchAdForCoins,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    if (_isLoadingAd)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFFD700),
                        ),
                      )
                    else
                      const Icon(
                        Icons.play_circle_filled_rounded,
                        color: Color(0xFFFFD700),
                        size: 24,
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isLoadingAd
                            ? 'Loading ad...'
                            : 'Watch a short ad for +$_freeCoinsReward free coins',
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFD700),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          for (final type in UpgradeType.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _UpgradeCard(
                type: type,
                level: _upgrades.getLevel(type),
                coinBalance: balance,
                onUpgrade: () => _buyUpgrade(type),
              ),
            ),
        ],
      ),
    );
  }

  static String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _UpgradeCard extends StatelessWidget {
  final UpgradeType type;
  final int level;
  final int coinBalance;
  final VoidCallback onUpgrade;

  const _UpgradeCard({
    required this.type,
    required this.level,
    required this.coinBalance,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final isMaxed = level >= type.maxLevel;
    final cost = type.costForNextLevel(level);
    final canAfford = !isMaxed && coinBalance >= cost;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMaxed
              ? type.color.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: type.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: type.color.withValues(alpha: 0.3)),
                ),
                child: Icon(type.icon, color: type.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          type.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: type.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isMaxed ? 'MAX' : 'Lv.$level/${type.maxLevel}',
                            style: TextStyle(
                              color: type.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      type.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Level pips + current/next effect
          Row(
            children: [
              for (int i = 0; i < type.maxLevel; i++)
                Container(
                  width: 18,
                  height: 6,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: i < level
                        ? type.color
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isMaxed
                      ? type.effectLabel(level)
                      : '${type.effectLabel(level)}  →  ${type.effectLabel(level + 1)}',
                  style: TextStyle(
                    color: type.color.withValues(alpha: 0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canAfford ? onUpgrade : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isMaxed
                    ? type.color.withValues(alpha: 0.15)
                    : AppColors.primary,
                disabledBackgroundColor: isMaxed
                    ? type.color.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.06),
                foregroundColor: Colors.white,
                disabledForegroundColor: isMaxed
                    ? type.color
                    : AppColors.textTertiary,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isMaxed
                  ? const Text(
                      'MAXED OUT',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'UPGRADE  ·  ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Icon(
                          Icons.monetization_on_rounded,
                          size: 15,
                          color: canAfford
                              ? const Color(0xFFFFD700)
                              : AppColors.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$cost',
                          style: TextStyle(
                            color: canAfford
                                ? const Color(0xFFFFD700)
                                : AppColors.textTertiary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
