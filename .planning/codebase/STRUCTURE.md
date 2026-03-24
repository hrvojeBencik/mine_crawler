# Codebase Structure

**Analysis Date:** 2026-03-24

## Directory Layout

```
mine_crawler/
├── lib/
│   ├── app/                              # App-level configuration and wiring
│   │   ├── app.dart                      # Root widget with BLoC providers
│   │   ├── router.dart                   # Route configuration (AutoRoute)
│   │   ├── router.gr.dart                # Generated routes (auto_route_generator)
│   │   ├── di.dart                       # DI setup exports (GetIt + Injectable)
│   │   └── di.config.dart                # Generated DI configuration
│   ├── core/                             # Shared, cross-feature code
│   │   ├── constants/
│   │   │   └── app_constants.dart        # Global constants (Hive box names, AdMob/RevenueCat IDs)
│   │   ├── errors/                       # Custom exception classes
│   │   ├── extensions/                   # Dart extension methods
│   │   ├── services/                     # Platform/external services
│   │   │   ├── analytics_service.dart    # Firebase Analytics + Crashlytics
│   │   │   ├── analytics_events.dart     # Event definitions for analytics
│   │   │   ├── sound_service.dart        # Audio playback (AudioPlayers)
│   │   │   ├── ad_service.dart           # AdMob integration
│   │   │   ├── notification_service.dart # Local push notifications
│   │   │   ├── remote_config_service.dart# Firebase Remote Config
│   │   │   ├── rate_app_service.dart     # In-app rating prompts
│   │   │   ├── flag_mode_service.dart    # Game flag mode preference
│   │   │   └── share_image_service.dart  # Share game results
│   │   ├── theme/
│   │   │   ├── app_theme.dart            # Global ThemeData (dark theme)
│   │   │   ├── app_colors.dart           # Color palette constants
│   │   │   └── app_typography.dart       # TextTheme definitions
│   │   ├── usecases/                     # Base use case classes
│   │   └── widgets/                      # Reusable UI components
│   │       ├── glass_card.dart           # Glassmorphism card container
│   │       ├── animated_button.dart      # Reusable animated button
│   │       ├── premium_badge.dart        # "Pro" badge widget
│   │       └── app_toast.dart            # Toast/snackbar helper
│   ├── features/                         # Feature modules (by domain)
│   │   ├── auth/                         # Anonymous Firebase auth
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── auth_remote_datasource.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── user.dart
│   │   │   │   └── repositories/
│   │   │   │       └── auth_repository.dart (interface)
│   │   │   └── presentation/
│   │   │       └── bloc/
│   │   │           ├── auth_bloc.dart
│   │   │           ├── auth_event.dart
│   │   │           └── auth_state.dart
│   │   ├── game/                         # Core gameplay engine and UI
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       └── game_save_datasource.dart (Hive)
│   │   │   ├── domain/
│   │   │   │   ├── engine/
│   │   │   │   │   └── game_engine.dart  # Pure game logic (deterministic, seed-based)
│   │   │   │   └── entities/
│   │   │   │       ├── board.dart
│   │   │   │       ├── cell.dart
│   │   │   │       ├── chunk.dart
│   │   │   │       ├── player_state.dart
│   │   │   │       ├── power_up.dart
│   │   │   │       ├── classic_config.dart
│   │   │   │       ├── hardcore_biome.dart
│   │   │   │       ├── biome_config.dart
│   │   │   │       └── run_summary.dart
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── game_bloc.dart
│   │   │       │   ├── game_event.dart
│   │   │       │   └── game_state.dart
│   │   │       ├── pages/
│   │   │       │   └── game_page.dart
│   │   │       └── widgets/
│   │   │           ├── game_board.dart
│   │   │           ├── game_hud.dart
│   │   │           ├── cell_widget.dart
│   │   │           ├── inventory_bar.dart
│   │   │           ├── loot_popup.dart
│   │   │           ├── loot_toast.dart
│   │   │           ├── run_over_sheet.dart
│   │   │           ├── pause_dialog.dart
│   │   │           ├── zone_transition_overlay.dart
│   │   │           ├── biome_cleared_overlay.dart
│   │   │           └── game_onboarding_overlay.dart
│   │   ├── home/                         # Home/hub screen
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── home_page.dart
│   │   ├── dashboard/                    # Tabbed bottom-nav container
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── dashboard_page.dart
│   │   ├── achievements/                 # Achievement tracking & unlocks
│   │   │   ├── data/
│   │   │   │   ├── datasources/
│   │   │   │   │   └── achievements_local_datasource.dart (Hive)
│   │   │   │   └── repositories/
│   │   │   │       └── achievements_repository_impl.dart
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── achievement.dart
│   │   │   │   └── repositories/
│   │   │   │       └── achievements_repository.dart (interface)
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── achievements_bloc.dart
│   │   │       │   ├── achievements_event.dart
│   │   │       │   └── achievements_state.dart
│   │   │       └── pages/
│   │   │           └── achievements_page.dart
│   │   ├── statistics/                   # Game stats & history
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       └── statistics_local_datasource.dart (Hive)
│   │   │   ├── domain/
│   │   │   │   └── entities/
│   │   │   │       └── game_stats.dart
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── statistics_page.dart
│   │   ├── settings/                     # User preferences & options
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           ├── settings_page.dart
│   │   │           └── dev_options_page.dart
│   │   ├── subscription/                 # IAP & premium features
│   │   │   ├── data/
│   │   │   │   └── repositories/
│   │   │   │       └── subscription_repository_impl.dart (RevenueCat)
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── subscription_status.dart
│   │   │   │   └── repositories/
│   │   │   │       └── subscription_repository.dart (interface)
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── subscription_bloc.dart
│   │   │       │   ├── subscription_event.dart
│   │   │       │   └── subscription_state.dart
│   │   │       └── pages/
│   │   │           └── paywall_page.dart
│   │   ├── skins/                        # Character/board visual customization
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       └── skins_local_datasource.dart (Hive)
│   │   │   ├── domain/
│   │   │   │   └── entities/
│   │   │   │       └── cell_skin.dart
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── skins_page.dart
│   │   ├── coins/                        # In-game currency
│   │   │   └── data/
│   │   │       └── datasources/
│   │   │           └── coins_local_datasource.dart (Hive)
│   │   ├── daily_challenge/              # Daily & weekly challenge modes
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       ├── daily_challenge_local_datasource.dart (Hive)
│   │   │   │       └── weekly_challenge_local_datasource.dart (Hive)
│   │   │   ├── domain/
│   │   │   │   ├── daily_challenge_pool.dart (challenge seed/config)
│   │   │   │   └── weekly_challenge_pool.dart
│   │   │   └── presentation/
│   │   │       └── pages/
│   │   │           └── daily_challenge_page.dart
│   │   ├── streak_rewards/               # Streak milestone rewards
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       └── streak_rewards_local_datasource.dart (Hive)
│   │   │   ├── domain/
│   │   │   │   └── entities/
│   │   │   │       └── streak_reward.dart
│   │   │   └── presentation/
│   │   │       └── widgets/
│   │   │           └── streak_reward_popup.dart
│   │   ├── leaderboard/                  # Global/friend leaderboards
│   │   │   ├── data/
│   │   │   │   └── repositories/
│   │   │   │       └── leaderboard_repository_impl.dart (Firebase)
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── leaderboard_entry.dart
│   │   │   │   └── repositories/
│   │   │   │       └── leaderboard_repository.dart (interface)
│   │   │   └── presentation/
│   │   │       ├── bloc/
│   │   │       │   ├── leaderboard_bloc.dart
│   │   │       │   ├── leaderboard_event.dart
│   │   │       │   └── leaderboard_state.dart
│   │   │       └── pages/
│   │   │           └── leaderboard_page.dart
│   │   ├── feedback/                     # User feedback form
│   │   │   ├── data/
│   │   │   │   └── repositories/
│   │   │   │       └── feedback_repository_impl.dart (Firebase)
│   │   │   ├── domain/
│   │   │   │   ├── enums/
│   │   │   │   │   └── feedback_type.dart
│   │   │   │   └── repositories/
│   │   │   │       └── feedback_repository.dart (interface)
│   │   │   └── presentation/
│   │   │       └── widgets/
│   │   │           └── feedback_bottom_sheet.dart
│   │   ├── onboarding/                   # First-run tutorial
│   │   │   ├── data/
│   │   │   │   └── datasources/
│   │   │   │       └── onboarding_local_datasource.dart (Hive)
│   │   │   └── presentation/
│   │   │       ├── pages/
│   │   │       │   └── onboarding_page.dart
│   │   │       └── widgets/
│   │   │           └── tutorial_overlay.dart
│   │   └── splash/                       # Splash/loading screen
│   │       └── presentation/
│   │           └── pages/
│   │               └── splash_page.dart
│   ├── main.dart                         # App entry point
│   └── firebase_options.dart             # Generated Firebase config
├── test/                                 # Unit and widget tests
├── android/                              # Android native code
├── ios/                                  # iOS native code
├── web/                                  # Web build config
├── pubspec.yaml                          # Flutter dependencies and metadata
├── pubspec.lock                          # Locked dependency versions
├── analysis_options.yaml                 # Linter rules configuration
├── firebase.json                         # Firebase CLI config
├── .flutter-plugins-dependencies         # Generated plugins metadata
├── .metadata                             # Flutter project metadata
├── .gitignore                            # Git ignore rules
├── README.md                             # Project README
└── STORE_LISTING.md                      # App store copy
```

## Directory Purposes

**lib/app/**
- Purpose: Application root configuration
- Contains: Router setup (AutoRoute), dependency injection (GetIt + Injectable), root widget
- Key files: `app.dart` (MineCrawlerApp), `router.dart` (AppRouter + route list), `di.dart` (DI exports)

**lib/core/**
- Purpose: Shared, non-feature-specific code
- Contains: Theme (colors, typography), constants, reusable widgets, platform services
- Key files: `app_theme.dart`, `app_colors.dart`, `app_constants.dart`

**lib/features/*/data/**
- Purpose: Data access and repository implementations
- Contains: Local datasources (Hive), remote datasources (Firebase), repository implementations
- Key files: `*_local_datasource.dart` (Hive), `*_remote_datasource.dart` (Firebase), `*_repository_impl.dart`

**lib/features/*/domain/**
- Purpose: Business logic and domain models
- Contains: Entity definitions (Freezed), abstract repository interfaces, use cases, engine logic
- Key files: `entities/`, `repositories/` (interfaces), `engine/` (for game feature)

**lib/features/*/presentation/**
- Purpose: UI and state management
- Contains: BLoC classes (state management), pages (full screens), widgets (reusable UI)
- Key files: `bloc/`, `pages/`, `widgets/`

## Key File Locations

**Entry Points:**
- `lib/main.dart`: App initialization, platform service setup (Hive, Firebase, DI)
- `lib/app/router.dart`: Navigation route definition (AutoRoute config)
- `lib/app/app.dart`: Root widget with BLoC providers

**Configuration:**
- `lib/core/constants/app_constants.dart`: Hive box names, AdMob IDs, RevenueCat keys
- `lib/core/theme/app_theme.dart`: Global theme (colors, typography)
- `lib/firebase_options.dart`: Firebase initialization (generated by Firebase CLI)

**Core Logic:**
- `lib/features/game/domain/engine/game_engine.dart`: Minesweeper game engine (chunk generation, reveal logic, mine placement)
- `lib/features/auth/domain/repositories/auth_repository.dart`: Auth interface (Firebase anonymous auth)
- `lib/features/subscription/domain/repositories/subscription_repository.dart`: IAP/subscription interface (RevenueCat)

**Testing:**
- `test/`: Unit and widget tests (currently minimal)

## Naming Conventions

**Files:**
- Dart files: `snake_case.dart` (e.g., `game_bloc.dart`, `auth_repository.dart`)
- Pages: `*_page.dart` (e.g., `home_page.dart`, `game_page.dart`)
- BLoCs: `*_bloc.dart`, with `*_event.dart` and `*_state.dart` (e.g., `game_bloc.dart`)
- Datasources: `*_local_datasource.dart` or `*_remote_datasource.dart`
- Repositories: `*_repository.dart` (interface) or `*_repository_impl.dart` (implementation)
- Entities: `*.dart` in `domain/entities/` (e.g., `achievement.dart`, `board.dart`)
- Widgets: `*.dart` in `presentation/widgets/` (e.g., `game_board.dart`, `inventory_bar.dart`)

**Directories:**
- Features: `features/<feature_name>/` (e.g., `features/game/`, `features/achievements/`)
- Layers: `data/`, `domain/`, `presentation/` within each feature
- Data subdirs: `datasources/`, `repositories/`
- Domain subdirs: `entities/`, `repositories/`, `engine/` (for game)
- Presentation subdirs: `bloc/`, `pages/`, `widgets/`

**Classes:**
- Pages: `ClassName` + `Page` (e.g., `GamePage`, `HomePage`)
- BLoCs: `ClassName` + `Bloc` (e.g., `GameBloc`, `AuthBloc`)
- Events: `ClassName` (freezed union type; cases are implicit)
- States: `ClassName` + `State` (e.g., `GameState`, `AuthState`)
- Entities: `ClassName` (e.g., `Board`, `Achievement`)
- Repositories: `ClassName` + `Repository` (interface) or `ClassName` + `RepositoryImpl` (implementation)
- Datasources: `ClassName` + `LocalDataSource` or `ClassName` + `RemoteDataSource`
- Services: `ClassName` + `Service` (e.g., `AnalyticsService`, `SoundService`)

## Where to Add New Code

**New Feature:**
- Create folder: `lib/features/<feature_name>/data/`, `domain/`, `presentation/`
- Primary code: `lib/features/<feature_name>/domain/entities/` (models), `presentation/bloc/` (state management), `presentation/pages/` (screen)
- Tests: `test/features/<feature_name>/` (mirror feature structure)
- Register in DI: Add `@injectable` annotation to BLoC or service; run `flutter pub run build_runner build`

**New Component/Module:**
- If reusable UI only: Add to `lib/core/widgets/`
- If feature-specific UI: Add to `lib/features/<feature>/presentation/widgets/`
- If shared service: Add to `lib/core/services/`

**Utilities:**
- Shared helpers: `lib/core/extensions/` (extension methods) or `lib/core/usecases/` (base use case classes)
- Constants: Add to `lib/core/constants/app_constants.dart`

**New Page/Route:**
- Create file: `lib/features/<feature>/presentation/pages/<page_name>_page.dart`
- Add route to: `lib/app/router.dart` in `AppRouter.routes`
- Decorate page with: `@RoutePage()`
- Run: `flutter pub run build_runner build` to generate route

## Special Directories

**lib/features/game/domain/engine/**
- Purpose: Pure, deterministic game logic (no Flutter dependencies)
- Generated: No
- Committed: Yes
- Notes: Contains `GameEngine` static class for board generation, reveal mechanics, mine placement. Used by `GameBloc` to drive game state.

**lib/app/di.config.dart**
- Purpose: Generated dependency injection configuration by `injectable_generator`
- Generated: Yes
- Committed: Yes
- Notes: Do not edit directly; run `flutter pub run build_runner build` after modifying DI annotations

**lib/app/router.gr.dart**
- Purpose: Generated route configuration by `auto_route_generator`
- Generated: Yes
- Committed: Yes
- Notes: Do not edit directly; run `flutter pub run build_runner build` after modifying router config

**test/**
- Purpose: Unit and widget tests
- Generated: No
- Committed: Yes
- Notes: Currently minimal coverage; follow example patterns (mock BLoCs with Mocktail, test state changes)

---

*Structure analysis: 2026-03-24*
