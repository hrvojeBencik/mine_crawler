import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'di.dart';
import '../core/services/analytics_service.dart';
import 'router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => RouteType.custom(
    transitionsBuilder: _fadeSlideTransition,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 250),
  );

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(
      page: DashboardRoute.page,
      children: [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(page: AchievementsRoute.page),
        AutoRoute(page: StatisticsRoute.page),
        AutoRoute(page: SettingsRoute.page),
      ],
    ),
    AutoRoute(page: GameRoute.page),
    AutoRoute(page: PaywallRoute.page),
    AutoRoute(page: OnboardingRoute.page),
    AutoRoute(page: DailyChallengeRoute.page),
    AutoRoute(page: SkinsRoute.page),
    AutoRoute(page: UpgradesRoute.page),
    AutoRoute(page: DevOptionsRoute.page),
    AutoRoute(page: LeaderboardRoute.page),
  ];

  @override
  List<AutoRouteGuard> get guards => [];

  NavigatorObserversBuilder get navigatorObserversBuilder =>
      () => [
        if (getIt.isRegistered<AnalyticsService>() &&
            getIt<AnalyticsService>().observer != null)
          getIt<AnalyticsService>().observer!,
      ];
}

final appRouter = AppRouter();

/// Custom page transition: fade + slight horizontal slide
Widget _fadeSlideTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(curved),
      child: child,
    ),
  );
}
