// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../core/services/ad_service.dart' as _i770;
import '../core/services/analytics_service.dart' as _i267;
import '../core/services/notification_service.dart' as _i570;
import '../core/services/remote_config_service.dart' as _i90;
import '../core/services/sound_service.dart' as _i173;
import '../features/achievements/data/datasources/achievements_local_datasource.dart'
    as _i807;
import '../features/achievements/data/repositories/achievements_repository_impl.dart'
    as _i970;
import '../features/achievements/domain/repositories/achievements_repository.dart'
    as _i638;
import '../features/achievements/presentation/bloc/achievements_bloc.dart'
    as _i506;
import '../features/auth/data/datasources/username_local_datasource.dart'
    as _i60;
import '../features/auth/data/repositories/auth_repository_impl.dart' as _i570;
import '../features/auth/domain/repositories/auth_repository.dart' as _i869;
import '../features/auth/presentation/bloc/auth_bloc.dart' as _i59;
import '../features/coins/data/datasources/coins_local_datasource.dart'
    as _i412;
import '../features/daily_challenge/data/datasources/daily_challenge_local_datasource.dart'
    as _i1070;
import '../features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart'
    as _i347;
import '../features/feedback/data/repositories/feedback_repository_impl.dart'
    as _i326;
import '../features/feedback/domain/repositories/feedback_repository.dart'
    as _i1011;
import '../features/game/data/datasources/game_save_datasource.dart' as _i1014;
import '../features/game/presentation/bloc/game_bloc.dart' as _i744;
import '../features/leaderboard/data/repositories/leaderboard_repository_impl.dart'
    as _i919;
import '../features/leaderboard/domain/repositories/leaderboard_repository.dart'
    as _i589;
import '../features/leaderboard/presentation/bloc/leaderboard_bloc.dart'
    as _i239;
import '../features/onboarding/data/datasources/onboarding_local_datasource.dart'
    as _i869;
import '../features/quests/data/datasources/daily_quests_local_datasource.dart'
    as _i729;
import '../features/skins/data/datasources/skins_local_datasource.dart'
    as _i945;
import '../features/statistics/data/datasources/statistics_local_datasource.dart'
    as _i356;
import '../features/streak_rewards/data/datasources/streak_rewards_local_datasource.dart'
    as _i125;
import '../features/subscription/data/repositories/subscription_repository_impl.dart'
    as _i221;
import '../features/subscription/domain/repositories/subscription_repository.dart'
    as _i291;
import '../features/subscription/presentation/bloc/subscription_bloc.dart'
    as _i1066;
import '../features/upgrades/data/datasources/upgrades_local_datasource.dart'
    as _i1041;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i770.AdService>(() => _i770.AdService());
    gh.lazySingleton<_i267.AnalyticsService>(() => _i267.AnalyticsService());
    gh.lazySingleton<_i570.NotificationService>(
      () => _i570.NotificationService(),
    );
    gh.lazySingleton<_i90.RemoteConfigService>(
      () => _i90.RemoteConfigService(),
    );
    gh.lazySingleton<_i173.SoundService>(() => _i173.SoundService());
    gh.lazySingleton<_i807.AchievementsLocalDataSource>(
      () => _i807.AchievementsLocalDataSource(),
    );
    gh.lazySingleton<_i60.UsernameLocalDataSource>(
      () => _i60.UsernameLocalDataSource(),
    );
    gh.lazySingleton<_i412.CoinsLocalDataSource>(
      () => _i412.CoinsLocalDataSource(),
    );
    gh.lazySingleton<_i1070.DailyChallengeLocalDataSource>(
      () => _i1070.DailyChallengeLocalDataSource(),
    );
    gh.lazySingleton<_i347.WeeklyChallengeLocalDataSource>(
      () => _i347.WeeklyChallengeLocalDataSource(),
    );
    gh.lazySingleton<_i1014.GameSaveDataSource>(
      () => _i1014.GameSaveDataSource(),
    );
    gh.lazySingleton<_i869.OnboardingLocalDataSource>(
      () => _i869.OnboardingLocalDataSource(),
    );
    gh.lazySingleton<_i356.StatisticsLocalDataSource>(
      () => _i356.StatisticsLocalDataSource(),
    );
    gh.lazySingleton<_i125.StreakRewardsLocalDataSource>(
      () => _i125.StreakRewardsLocalDataSource(),
    );
    gh.lazySingleton<_i291.SubscriptionRepository>(
      () => _i221.SubscriptionRepositoryImpl(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i1066.SubscriptionBloc>(
      () => _i1066.SubscriptionBloc(
        gh<_i291.SubscriptionRepository>(),
        gh<_i267.AnalyticsService>(),
      ),
    );
    gh.lazySingleton<_i1011.FeedbackRepository>(
      () => _i326.FeedbackRepositoryImpl(),
    );
    gh.lazySingleton<_i638.AchievementsRepository>(
      () => _i970.AchievementsRepositoryImpl(
        gh<_i807.AchievementsLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i589.LeaderboardRepository>(
      () => _i919.LeaderboardRepositoryImpl(),
    );
    gh.factory<_i239.LeaderboardBloc>(
      () => _i239.LeaderboardBloc(gh<_i589.LeaderboardRepository>()),
    );
    gh.lazySingleton<_i869.AuthRepository>(
      () => _i570.AuthRepositoryImpl(gh<_i60.UsernameLocalDataSource>()),
    );
    gh.lazySingleton<_i729.DailyQuestsLocalDataSource>(
      () => _i729.DailyQuestsLocalDataSource(gh<_i412.CoinsLocalDataSource>()),
    );
    gh.lazySingleton<_i945.SkinsLocalDataSource>(
      () => _i945.SkinsLocalDataSource(gh<_i412.CoinsLocalDataSource>()),
    );
    gh.lazySingleton<_i1041.UpgradesLocalDataSource>(
      () => _i1041.UpgradesLocalDataSource(gh<_i412.CoinsLocalDataSource>()),
    );
    gh.factory<_i506.AchievementsBloc>(
      () => _i506.AchievementsBloc(gh<_i638.AchievementsRepository>()),
    );
    gh.lazySingleton<_i59.AuthBloc>(
      () => _i59.AuthBloc(
        gh<_i869.AuthRepository>(),
        gh<_i589.LeaderboardRepository>(),
        gh<_i267.AnalyticsService>(),
      ),
    );
    gh.factory<_i744.GameBloc>(
      () => _i744.GameBloc(
        gh<_i173.SoundService>(),
        gh<_i356.StatisticsLocalDataSource>(),
        gh<_i807.AchievementsLocalDataSource>(),
        gh<_i1070.DailyChallengeLocalDataSource>(),
        gh<_i347.WeeklyChallengeLocalDataSource>(),
        gh<_i1014.GameSaveDataSource>(),
        gh<_i589.LeaderboardRepository>(),
        gh<_i869.AuthRepository>(),
        gh<_i412.CoinsLocalDataSource>(),
        gh<_i1041.UpgradesLocalDataSource>(),
        gh<_i729.DailyQuestsLocalDataSource>(),
        gh<_i770.AdService>(),
        gh<_i267.AnalyticsService>(),
        gh<_i570.NotificationService>(),
      ),
    );
    return this;
  }
}
