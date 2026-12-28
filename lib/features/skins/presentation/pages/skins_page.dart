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
import '../../data/datasources/skins_local_datasource.dart';
import '../../domain/entities/cell_skin.dart';

@RoutePage()
class SkinsPage extends StatefulWidget {
  const SkinsPage({super.key});

  @override
  State<SkinsPage> createState() => _SkinsPageState();
}

class _SkinsPageState extends State<SkinsPage> {
  final _datasource = getIt<SkinsLocalDataSource>();
  final _analytics = getIt<AnalyticsService>();
  late CellSkinId _activeSkin;
  late Set<CellSkinId> _unlockedSkins;
  late int _coinBalance;
  bool _isLoadingAd = false;
  static const int _freeCoinsReward = 150;

  @override
  void initState() {
    super.initState();
    _refresh();
    _analytics.logSkinShopOpened(coinBalance: _coinBalance);
  }

  void _refresh() {
    _activeSkin = _datasource.getActiveSkin();
    _unlockedSkins = _datasource.getUnlockedSkins();
    _coinBalance = _datasource.coinBalance;
  }

  Future<void> _equipSkin(CellSkinId id) async {
    await _datasource.setActiveSkin(id);
    HapticFeedback.lightImpact();
    setState(() => _activeSkin = id);
    final skin = CellSkin.allWithContrast.firstWhere((s) => s.id == id);
    _analytics.logSkinEquipped(skinId: id.name, skinName: skin.name);
  }

  Future<void> _purchaseSkin(CellSkin skin) async {
    final confirmed = await _showPurchaseDialog(skin);
    if (confirmed != true) return;

    final success = await _datasource.purchaseSkin(skin.id);
    if (!success) {
      if (mounted) {
        AppToast.error(
          context,
          'Not enough coins!',
          icon: Icons.monetization_on_rounded,
        );
      }
      return;
    }

    HapticFeedback.mediumImpact();
    setState(_refresh);
    _analytics.logSkinPurchased(
      skinId: skin.id.name,
      skinName: skin.name,
      skinTier: skin.tierLabel,
      skinPrice: skin.price,
      coinBalance: _coinBalance,
    );

    if (mounted) {
      AppToast.success(context, '${skin.name} unlocked!');
    }
  }

  Future<bool?> _showPurchaseDialog(CellSkin skin) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: skin.tierColor.withValues(alpha: 0.3)),
        ),
        title: Text(
          'Buy ${skin.name}?',
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: _CellPreview(skin: skin, isUnlocked: true),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFFFD700),
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatPrice(skin.price),
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Balance: ${_formatPrice(_coinBalance)}',
              style: TextStyle(
                color: _coinBalance >= skin.price
                    ? AppColors.textSecondary
                    : AppColors.error,
                fontSize: 13,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _coinBalance >= skin.price
                ? () => Navigator.of(context).pop(true)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.textTertiary.withValues(
                alpha: 0.3,
              ),
            ),
            child: const Text('Buy', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _watchAdForCoins() {
    if (_isLoadingAd) return;
    setState(() => _isLoadingAd = true);
    getIt<AdService>().loadRewardedAd(
      onRewarded: () async {
        await getIt<CoinsLocalDataSource>().addCoins(_freeCoinsReward);
        _analytics.logRewardedAdCompleted(reward: 'skin_shop_coins');
        if (mounted) {
          setState(() {
            _isLoadingAd = false;
            _refresh();
          });
          AppToast.success(context, '+$_freeCoinsReward coins earned!');
        }
      },
      onFailed: () {
        _analytics.logRewardedAdFailed(placement: 'skin_shop_coins');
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
    final skins = CellSkin.allWithContrast;
    final isPremium = context.select<SubscriptionBloc, bool>(
      (bloc) => bloc.state.maybeWhen(
        loaded: (status, _) => status.isPremium,
        orElse: () => false,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skin Shop'),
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
                  _formatPrice(_coinBalance),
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
      body: Column(
        children: [
          if (!isPremium)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: GestureDetector(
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
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.55,
              ),
              itemCount: skins.length,
              itemBuilder: (context, index) {
                final skin = skins[index];
                final isUnlocked = _unlockedSkins.contains(skin.id);
                final isActive = _activeSkin == skin.id;
                final canAfford = _coinBalance >= skin.price;

                return _SkinCard(
                  skin: skin,
                  isUnlocked: isUnlocked,
                  isActive: isActive,
                  canAfford: canAfford,
                  onTap: () {
                    if (isUnlocked) {
                      _equipSkin(skin.id);
                    } else {
                      _purchaseSkin(skin);
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _formatPrice(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _SkinCard extends StatelessWidget {
  final CellSkin skin;
  final bool isUnlocked;
  final bool isActive;
  final bool canAfford;
  final VoidCallback onTap;

  const _SkinCard({
    required this.skin,
    required this.isUnlocked,
    required this.isActive,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 180 / 255),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? AppColors.primary
                : skin.tierColor.withValues(alpha: 0.25),
            width: isActive ? 2 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CellPreview(skin: skin, isUnlocked: isUnlocked),

              const SizedBox(height: 10),

              // Name + equipped badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      skin.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: isUnlocked
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'EQUIPPED',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 9,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 2),

              // Tier label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: skin.tierColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  skin.tierLabel,
                  style: TextStyle(
                    color: skin.tierColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Description
              Flexible(
                child: Text(
                  skin.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const Spacer(),

              // Price or owned status
              if (isUnlocked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : AppColors.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isActive ? 'Equipped' : 'Tap to equip',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isActive
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: canAfford
                        ? const Color(0xFFFFD700).withValues(alpha: 0.12)
                        : AppColors.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: canAfford
                          ? const Color(0xFFFFD700).withValues(alpha: 0.25)
                          : AppColors.cardBorder.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        size: 14,
                        color: canAfford
                            ? const Color(0xFFFFD700)
                            : AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatPrice(skin.price),
                        style: TextStyle(
                          color: canAfford
                              ? const Color(0xFFFFD700)
                              : AppColors.textTertiary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatPrice(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _CellPreview extends StatelessWidget {
  final CellSkin skin;
  final bool isUnlocked;

  const _CellPreview({required this.skin, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    final opacity = isUnlocked ? 1.0 : 0.5;

    return AspectRatio(
      aspectRatio: 1,
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: skin.borderGlow.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: GridView.count(
              crossAxisCount: 3,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _cell(skin.unrevealedColor),
                _cell(skin.unrevealedColor),
                _flagCell(skin),
                _cell(skin.revealedColor),
                _numberCell(skin, '2'),
                _cell(skin.unrevealedColor),
                _numberCell(skin, '1'),
                _cell(skin.revealedColor),
                _numberCell(skin, '3'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
    );
  }

  Widget _flagCell(CellSkin skin) {
    return Container(
      decoration: BoxDecoration(
        color: skin.unrevealedColor,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Center(
        child: Icon(Icons.flag_rounded, size: 14, color: skin.flagColor),
      ),
    );
  }

  Widget _numberCell(CellSkin skin, String number) {
    return Container(
      decoration: BoxDecoration(
        color: skin.revealedColor,
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.12),
          width: 0.5,
        ),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: skin.numberStyleVariant,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
