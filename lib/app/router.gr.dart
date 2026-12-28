// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i15;
import 'package:collection/collection.dart' as _i19;
import 'package:flutter/foundation.dart' as _i16;
import 'package:mine_crawler/features/achievements/presentation/pages/achievements_page.dart'
    as _i1;
import 'package:mine_crawler/features/daily_challenge/presentation/pages/daily_challenge_page.dart'
    as _i2;
import 'package:mine_crawler/features/dashboard/presentation/pages/dashboard_page.dart'
    as _i3;
import 'package:mine_crawler/features/game/domain/entities/classic_config.dart'
    as _i17;
import 'package:mine_crawler/features/game/domain/entities/run_boost.dart'
    as _i18;
import 'package:mine_crawler/features/game/presentation/pages/game_page.dart'
    as _i5;
import 'package:mine_crawler/features/home/presentation/pages/home_page.dart'
    as _i6;
import 'package:mine_crawler/features/leaderboard/presentation/pages/leaderboard_page.dart'
    as _i7;
import 'package:mine_crawler/features/onboarding/presentation/pages/onboarding_page.dart'
    as _i8;
import 'package:mine_crawler/features/settings/presentation/pages/dev_options_page.dart'
    as _i4;
import 'package:mine_crawler/features/settings/presentation/pages/settings_page.dart'
    as _i10;
import 'package:mine_crawler/features/skins/presentation/pages/skins_page.dart'
    as _i11;
import 'package:mine_crawler/features/splash/presentation/pages/splash_page.dart'
    as _i12;
import 'package:mine_crawler/features/statistics/presentation/pages/statistics_page.dart'
    as _i13;
import 'package:mine_crawler/features/subscription/presentation/pages/paywall_page.dart'
    as _i9;
import 'package:mine_crawler/features/upgrades/presentation/pages/upgrades_page.dart'
    as _i14;

/// generated route for
/// [_i1.AchievementsPage]
class AchievementsRoute extends _i15.PageRouteInfo<void> {
  const AchievementsRoute({List<_i15.PageRouteInfo>? children})
    : super(AchievementsRoute.name, initialChildren: children);

  static const String name = 'AchievementsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i1.AchievementsPage();
    },
  );
}

/// generated route for
/// [_i2.DailyChallengePage]
class DailyChallengeRoute extends _i15.PageRouteInfo<void> {
  const DailyChallengeRoute({List<_i15.PageRouteInfo>? children})
    : super(DailyChallengeRoute.name, initialChildren: children);

  static const String name = 'DailyChallengeRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i2.DailyChallengePage();
    },
  );
}

/// generated route for
/// [_i3.DashboardPage]
class DashboardRoute extends _i15.PageRouteInfo<void> {
  const DashboardRoute({List<_i15.PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i3.DashboardPage();
    },
  );
}

/// generated route for
/// [_i4.DevOptionsPage]
class DevOptionsRoute extends _i15.PageRouteInfo<void> {
  const DevOptionsRoute({List<_i15.PageRouteInfo>? children})
    : super(DevOptionsRoute.name, initialChildren: children);

  static const String name = 'DevOptionsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i4.DevOptionsPage();
    },
  );
}

/// generated route for
/// [_i5.GamePage]
class GameRoute extends _i15.PageRouteInfo<GameRouteArgs> {
  GameRoute({
    _i16.Key? key,
    int? seed,
    bool isDailyChallenge = false,
    bool isWeeklyChallenge = false,
    bool resumeSaved = false,
    _i17.ClassicSize? classicSize,
    DateTime? dailyChallengeDate,
    DateTime? weeklyChallengeDate,
    bool isHardcoreMode = false,
    List<_i18.RunBoostType> boosts = const [],
    bool hasCoinMultiplier = false,
    List<_i15.PageRouteInfo>? children,
  }) : super(
         GameRoute.name,
         args: GameRouteArgs(
           key: key,
           seed: seed,
           isDailyChallenge: isDailyChallenge,
           isWeeklyChallenge: isWeeklyChallenge,
           resumeSaved: resumeSaved,
           classicSize: classicSize,
           dailyChallengeDate: dailyChallengeDate,
           weeklyChallengeDate: weeklyChallengeDate,
           isHardcoreMode: isHardcoreMode,
           boosts: boosts,
           hasCoinMultiplier: hasCoinMultiplier,
         ),
         initialChildren: children,
       );

  static const String name = 'GameRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<GameRouteArgs>(
        orElse: () => const GameRouteArgs(),
      );
      return _i5.GamePage(
        key: args.key,
        seed: args.seed,
        isDailyChallenge: args.isDailyChallenge,
        isWeeklyChallenge: args.isWeeklyChallenge,
        resumeSaved: args.resumeSaved,
        classicSize: args.classicSize,
        dailyChallengeDate: args.dailyChallengeDate,
        weeklyChallengeDate: args.weeklyChallengeDate,
        isHardcoreMode: args.isHardcoreMode,
        boosts: args.boosts,
        hasCoinMultiplier: args.hasCoinMultiplier,
      );
    },
  );
}

class GameRouteArgs {
  const GameRouteArgs({
    this.key,
    this.seed,
    this.isDailyChallenge = false,
    this.isWeeklyChallenge = false,
    this.resumeSaved = false,
    this.classicSize,
    this.dailyChallengeDate,
    this.weeklyChallengeDate,
    this.isHardcoreMode = false,
    this.boosts = const [],
    this.hasCoinMultiplier = false,
  });

  final _i16.Key? key;

  final int? seed;

  final bool isDailyChallenge;

  final bool isWeeklyChallenge;

  final bool resumeSaved;

  final _i17.ClassicSize? classicSize;

  final DateTime? dailyChallengeDate;

  final DateTime? weeklyChallengeDate;

  final bool isHardcoreMode;

  final List<_i18.RunBoostType> boosts;

  final bool hasCoinMultiplier;

  @override
  String toString() {
    return 'GameRouteArgs{key: $key, seed: $seed, isDailyChallenge: $isDailyChallenge, isWeeklyChallenge: $isWeeklyChallenge, resumeSaved: $resumeSaved, classicSize: $classicSize, dailyChallengeDate: $dailyChallengeDate, weeklyChallengeDate: $weeklyChallengeDate, isHardcoreMode: $isHardcoreMode, boosts: $boosts, hasCoinMultiplier: $hasCoinMultiplier}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! GameRouteArgs) return false;
    return key == other.key &&
        seed == other.seed &&
        isDailyChallenge == other.isDailyChallenge &&
        isWeeklyChallenge == other.isWeeklyChallenge &&
        resumeSaved == other.resumeSaved &&
        classicSize == other.classicSize &&
        dailyChallengeDate == other.dailyChallengeDate &&
        weeklyChallengeDate == other.weeklyChallengeDate &&
        isHardcoreMode == other.isHardcoreMode &&
        const _i19.ListEquality<_i18.RunBoostType>().equals(
          boosts,
          other.boosts,
        ) &&
        hasCoinMultiplier == other.hasCoinMultiplier;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      seed.hashCode ^
      isDailyChallenge.hashCode ^
      isWeeklyChallenge.hashCode ^
      resumeSaved.hashCode ^
      classicSize.hashCode ^
      dailyChallengeDate.hashCode ^
      weeklyChallengeDate.hashCode ^
      isHardcoreMode.hashCode ^
      const _i19.ListEquality<_i18.RunBoostType>().hash(boosts) ^
      hasCoinMultiplier.hashCode;
}

/// generated route for
/// [_i6.HomePage]
class HomeRoute extends _i15.PageRouteInfo<void> {
  const HomeRoute({List<_i15.PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i6.HomePage();
    },
  );
}

/// generated route for
/// [_i7.LeaderboardPage]
class LeaderboardRoute extends _i15.PageRouteInfo<void> {
  const LeaderboardRoute({List<_i15.PageRouteInfo>? children})
    : super(LeaderboardRoute.name, initialChildren: children);

  static const String name = 'LeaderboardRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i7.LeaderboardPage();
    },
  );
}

/// generated route for
/// [_i8.OnboardingPage]
class OnboardingRoute extends _i15.PageRouteInfo<void> {
  const OnboardingRoute({List<_i15.PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i8.OnboardingPage();
    },
  );
}

/// generated route for
/// [_i9.PaywallPage]
class PaywallRoute extends _i15.PageRouteInfo<void> {
  const PaywallRoute({List<_i15.PageRouteInfo>? children})
    : super(PaywallRoute.name, initialChildren: children);

  static const String name = 'PaywallRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i9.PaywallPage();
    },
  );
}

/// generated route for
/// [_i10.SettingsPage]
class SettingsRoute extends _i15.PageRouteInfo<void> {
  const SettingsRoute({List<_i15.PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i10.SettingsPage();
    },
  );
}

/// generated route for
/// [_i11.SkinsPage]
class SkinsRoute extends _i15.PageRouteInfo<void> {
  const SkinsRoute({List<_i15.PageRouteInfo>? children})
    : super(SkinsRoute.name, initialChildren: children);

  static const String name = 'SkinsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i11.SkinsPage();
    },
  );
}

/// generated route for
/// [_i12.SplashPage]
class SplashRoute extends _i15.PageRouteInfo<void> {
  const SplashRoute({List<_i15.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i12.SplashPage();
    },
  );
}

/// generated route for
/// [_i13.StatisticsPage]
class StatisticsRoute extends _i15.PageRouteInfo<void> {
  const StatisticsRoute({List<_i15.PageRouteInfo>? children})
    : super(StatisticsRoute.name, initialChildren: children);

  static const String name = 'StatisticsRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i13.StatisticsPage();
    },
  );
}

/// generated route for
/// [_i14.UpgradesPage]
class UpgradesRoute extends _i15.PageRouteInfo<void> {
  const UpgradesRoute({List<_i15.PageRouteInfo>? children})
    : super(UpgradesRoute.name, initialChildren: children);

  static const String name = 'UpgradesRoute';

  static _i15.PageInfo page = _i15.PageInfo(
    name,
    builder: (data) {
      return const _i14.UpgradesPage();
    },
  );
}
