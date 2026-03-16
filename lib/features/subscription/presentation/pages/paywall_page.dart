import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/di.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_button.dart';
import '../bloc/subscription_bloc.dart';
import '../bloc/subscription_event.dart';
import '../bloc/subscription_state.dart';

@RoutePage()
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  final _analytics = getIt<AnalyticsService>();

  @override
  void initState() {
    super.initState();
    _analytics.logPaywallOpened();
  }

  @override
  void dispose() {
    _analytics.logPaywallClosed();
    super.dispose();
  }

  static const _features = [
    (Icons.block_rounded, 'Ad-free experience'),
    (Icons.inventory_2_rounded, '4th power-up inventory slot'),
    (Icons.favorite_rounded, '1 free continue per run'),
    (Icons.palette_rounded, 'Exclusive cell skins'),
    (Icons.bar_chart_rounded, 'Full run statistics'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SubscriptionBloc, SubscriptionState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => context.router.maybePop(),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 16),
                      // Title
                      Text(
                        'Mine Crawler Pro',
                        style: context.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Unlock the full Mine Crawler experience',
                        style: context.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // Features
                      ..._features.map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(30),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  f.$1,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  f.$2,
                                  style: context.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Purchase button
                      state.maybeWhen(
                        loaded: (status, offerings) {
                          if (status.isPremium) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.success.withAlpha(20),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.success.withAlpha(60),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'You\'re a Pro!',
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(color: AppColors.success),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            children: [
                              ...offerings.map(
                                (offering) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: AnimatedButton(
                                    gradient: offering.isMostPopular
                                        ? AppColors.premiumGradient
                                        : null,
                                    backgroundColor: AppColors.surface,
                                    onPressed: () => context
                                        .read<SubscriptionBloc>()
                                        .add(PurchaseSubscription(offering.id)),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${offering.title} — ${offering.price}',
                                          style: context.textTheme.labelLarge
                                              ?.copyWith(
                                                color: offering.isMostPopular
                                                    ? AppColors.background
                                                    : AppColors.textPrimary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => context
                                    .read<SubscriptionBloc>()
                                    .add(const RestorePurchases()),
                                child: const Text('Restore Purchases'),
                              ),
                            ],
                          );
                        },
                        purchasing: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (message) => Column(
                          children: [
                            Text(
                              message,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => context
                                  .read<SubscriptionBloc>()
                                  .add(const LoadSubscription()),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                        orElse: () =>
                            const Center(child: CircularProgressIndicator()),
                      ),

                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
