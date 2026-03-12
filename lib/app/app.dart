import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/theme/app_theme.dart';
import '../features/achievements/presentation/bloc/achievements_bloc.dart';
import '../features/achievements/presentation/bloc/achievements_event.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/subscription/presentation/bloc/subscription_bloc.dart';
import '../features/subscription/presentation/bloc/subscription_event.dart';
import 'di.dart';
import 'router.dart';

class MineCrawlerApp extends StatelessWidget {
  const MineCrawlerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => getIt<AuthBloc>()..add(const SignIn()),
        ),
        BlocProvider<SubscriptionBloc>(
          create: (_) =>
              getIt<SubscriptionBloc>()..add(const LoadSubscription()),
        ),
        BlocProvider<AchievementsBloc>(
          create: (_) =>
              getIt<AchievementsBloc>()..add(const LoadAchievements()),
        ),
      ],
      child: MaterialApp.router(
        title: 'Mine Crawler',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerDelegate: appRouter.delegate(),
        routeInformationParser: appRouter.defaultRouteParser(),
      ),
    );
  }
}
