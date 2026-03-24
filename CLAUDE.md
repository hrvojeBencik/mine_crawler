<!-- GSD:project-start source:PROJECT.md -->
## Project

**MineCrawler**

MineCrawler is a mobile minesweeper-exploration game built with Flutter. Players explore a procedurally generated map with biomes (grasslands, desert, tundra, etc.), revealing cells, avoiding mines, and progressing through increasingly difficult terrain. The game features daily/weekly challenges, achievements, skins, leaderboards, and a premium subscription model via RevenueCat.

**Core Value:** The exploration loop — revealing cells, expanding into new biomes, and progressing through the map — must feel satisfying, visually polished, and bug-free.

### Constraints

- **Tech stack**: Flutter + existing architecture (Clean Architecture, BLoC, Hive, Firebase)
- **Compatibility**: Must not break existing saved game data or user progress
- **Performance**: Map rendering and chunk generation must stay smooth on mid-range devices
- **Monetization**: Must not interfere with existing ad/subscription flows
<!-- GSD:project-end -->

<!-- GSD:stack-start source:codebase/STACK.md -->
## Technology Stack

## Languages
- Dart 3.11.0+ - All application code, business logic, and UI
- Kotlin - Android native integration and plugin support
- Swift - iOS native integration and plugin support
## Runtime
- Flutter (latest stable) - Cross-platform mobile framework
- Dart VM - Runtime execution
- pub/pubspec - Dart package management
- Lockfile: pubspec.lock (present)
## Frameworks
- Flutter - Mobile UI framework for Android/iOS
- Clean Architecture - Project organization with BLoC/Cubit pattern
- flutter_bloc ^9.1.1 - State management and event handling
- injectable ^2.5.0 - Dependency injection via code generation
- get_it ^9.2.1 - Service locator for managing dependencies
- auto_route ^11.1.0 - Type-safe routing with nested navigation support
- freezed ^3.0.0 - Immutable data class generation
- json_serializable ^6.9.4 - JSON serialization code generation
- injectable_generator ^2.7.0 - DI code generation
- auto_route_generator ^10.5.0 - Route generation
- build_runner ^2.4.14 - Code generation orchestration
- flutter_test - Flutter widget and unit testing framework
- (No mocking framework configured; tests are minimal)
- google_fonts ^8.0.2 - Google Fonts integration
- flutter_animate ^4.5.2 - Animation utilities
## Key Dependencies
- hive_flutter ^1.1.0 - Local NoSQL storage for offline data (game state, settings, user data)
- firebase_core - Firebase initialization (optional but configured)
- firebase_analytics - Event tracking and analytics
- firebase_crashlytics - Error reporting and crash monitoring
- firebase_remote_config - Feature flags and remote configuration
- purchases_flutter ^9.13.1 - RevenueCat SDK for in-app purchases and subscriptions (Premium features)
- google_mobile_ads ^7.0.0 - Google AdMob for banner, interstitial, and rewarded ads
- flutter_local_notifications ^19.0.0 - Local push notifications for daily reminders
- timezone ^0.10.0 - Timezone handling for scheduled notifications
- audioplayers ^6.6.0 - Audio playback for game sounds and effects
- path_provider ^2.1.5 - Platform-agnostic file paths for storage
- package_info_plus ^9.0.0 - App version and package information
- url_launcher ^6.3.1 - Opening URLs and launching apps
- share_plus ^10.1.4 - Native sharing functionality
- in_app_review ^2.0.10 - In-app rating requests
- uuid ^4.5.3 - UUID generation for unique identifiers
- intl ^0.20.2 - Internationalization support
- json_annotation ^4.9.0 - JSON serialization annotations
- freezed_annotation ^3.0.0 - Immutable class annotations
## Configuration
- Environment variables not used; all configuration via code or remote config
- Firebase Remote Config enabled for feature toggles and runtime configuration
- RevenueCat keys: Stored in `lib/core/constants/app_constants.dart` (requires proper setup with actual keys)
- AdMob IDs: Platform-specific (Android/iOS) in `lib/core/constants/app_constants.dart`
- Firebase API keys: In `lib/firebase_options.dart` (generated via `flutterfire configure`)
- `android/app/build.gradle.kts` - Android build configuration (Kotlin DSL)
- `android/build.gradle.kts` - Gradle plugin management
- `ios/Podfile` - CocoaPods configuration for iOS dependencies
- `pubspec.yaml` - Dart/Flutter package configuration
- `analysis_options.yaml` - Dart analyzer and linter rules (uses flutter_lints)
- Android: minSdk 21 (Flutter default), targetSdk 35 (Flutter default), Kotlin 1.9+, Java 17
- iOS: Minimum deployment target managed via ios/Podfile
- iOS simulator workaround: Path provider FFI issue patched in `lib/main.dart` (lines 22-36)
## Platform Requirements
- Flutter SDK 3.11.0+
- Dart SDK 3.11.0+
- Android: Android SDK, Android Studio or equivalent build tools
- iOS: Xcode 14+, CocoaPods
- IDE: Android Studio, VS Code with Flutter extension, or IntelliJ IDEA
- Android 5.0+ (API 21+)
- iOS 11.0+ (based on Flutter defaults)
- Google Play Store (Android distribution)
- Apple App Store (iOS distribution)
- Firebase projects (Analytics, Crashlytics, Remote Config) - must be configured via Google Cloud Console
- Google AdMob account with app ID and ad unit IDs
- RevenueCat account for subscription management
- Apple developer account for iOS code signing
- Google Play Developer account for Android releases
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->
## Conventions

## Naming Patterns
- Classes and Widgets: `PascalCase` (e.g., `AnimatedButton`, `GamePage`, `AuthBloc`)
- Private/internal files: Prefixed with `_` when private widget state classes (e.g., `_GamePageBody`, `_AnimatedButtonState`)
- Feature files use descriptive names (e.g., `auth_bloc.dart`, `game_event.dart`, `auth_state.dart`)
- Instance methods: `camelCase` (e.g., `_onStartRun`, `_onRevealCell`, `_onTapDown`, `updateAchievementProgress`)
- Private methods: Prefixed with `_` (e.g., `_onSignIn`, `_initHive`, `_isIOSSimulator`)
- Event handlers: Pattern `_on[EventName]` (e.g., `_onStartRun`, `_onToggleFlag`, `_onUpdateUsername`)
- Getters: `camelCase` without `get` prefix when possible (e.g., `screenSize`, `isSmallScreen`, `_isFlagMode`)
- Instance variables: `camelCase`, private with `_` prefix (e.g., `_authRepository`, `_soundService`, `_controller`)
- Local variables: `camelCase` (e.g., `currentUser`, `activeIndex`, `errorMessage`)
- Boolean prefixes: Use `is`, `has`, `can` patterns (e.g., `isAuthenticated`, `hasShimmer`, `isDimmed`, `canProceed`)
- Constants: `SCREAMING_SNAKE_CASE` in constants files (e.g., `AppConstants.hiveGameStateBox`)
- Classes: `PascalCase` (e.g., `AppUser`, `GameState`, `Cell`)
- Enums: `camelCase` values (e.g., `CellState.unrevealed`, `LootType.scanner`, `AuthStatus.loading`)
- Sealed classes/interfaces: `PascalCase` with `Failure` suffix pattern (e.g., `ServerFailure`, `CacheFailure`)
- Type parameters: Single letter (e.g., `<T, Params>` in `UseCase<T, Params>`)
## Code Style
- Dart's default formatting via IDE/`dart format` (implied by `flutter_lints`)
- Line length: Standard (80-120 characters, enforced by linter)
- Indentation: 2 spaces
- Framework: `flutter_lints` (strict mode enabled)
- Config file: `analysis_options.yaml`
- Key enforced rules:
- Import groups in order:
## Import Organization
- No path aliases configured. Imports use relative paths (`../`) or full package imports (`package:mine_crawler/...`)
- Examples:
## Error Handling
- **Exceptions**: Use sealed/specific exception types in `core/errors/exceptions.dart`
- **Failures**: Use sealed union types via `Freezed` in `core/errors/failures.dart`
- **Try-catch pattern**: In BLoCs and repositories
- **Silent failures with catchError**: Used for non-critical operations
- **No null safety violations**: Use `?` for nullable, `!` only when certain after null checks
## Logging
- Development: Use `debugPrint()` for app setup logs (e.g., Firebase init, service failures)
- Errors: Log exceptions with context (e.g., `debugPrint('Anonymous sign-in failed: $e')`)
- Analytics: Use `AnalyticsService` for user-facing event tracking, not `debugPrint`
## Comments
- Non-obvious workarounds or platform-specific code
- Complex business logic or game mechanics
- Temporary disables (mark with reason)
- Not widely used in this codebase
- BLoCs and core services lack documentation comments
- Freezed entities auto-generate factory constructors, so inline docs not needed
## Function Design
- BLoC event handlers: 50-300 lines (complex game logic justified)
- Utility/service methods: 10-50 lines preferred
- Widget build methods: Extract when exceeds ~100 lines (practice observed in `GamePage`, `DashboardPage`)
- Use named parameters for functions with multiple arguments
- Positional parameters only for single parameter functions
- Private class constructors used for DI (e.g., `AuthBloc(this._authRepository, ...)`)
- BLoC event handlers: Return `Future<void>`, emit state changes instead of returning values
- Repository methods: Return `Future<T>` or `Future<List<T>>` for async operations
- Services: Return `Future<void>` for initialization, `void` for getters
- Nullable returns: Use `?` syntax (e.g., `AppUser?`, `LootType?`)
## Module Design
- Classes are exported at feature level, not barrels
- No `__init__.dart` or `index.dart` barrel files observed
- Imports reference full paths to specific files
- `/data/repositories/`: Implementations of domain interfaces
- `/data/datasources/`: Local (Hive) or remote data access
- `/domain/repositories/`: Abstract interfaces
- `/domain/entities/`: Freezed immutable models
- `/presentation/bloc/`: BLoC, Events, States
- `/presentation/pages/`: Full-screen pages with `@RoutePage()`
- `/presentation/widgets/`: Reusable components
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->
## Architecture

## Pattern Overview
- Three distinct layers per feature: data (repositories + datasources), domain (entities + abstract repositories), presentation (BLoC + UI)
- BLoC pattern for state management with Freezed for immutable state/event objects
- GetIt + Injectable for dependency injection with code generation
- Hive for local persistence across all features
- Firebase (optional) for analytics, authentication, and remote configuration
- Feature-based directory structure with explicit separation of concerns
## Layers
- Purpose: Core business logic and data models, framework-agnostic
- Location: `lib/features/*/domain/`
- Contains: Entities (with Freezed), abstract repositories, use cases, engine logic
- Depends on: Nothing (pure Dart, no external dependencies)
- Used by: Data layer implements these contracts; presentation consumes entities
- Purpose: Concrete repository implementations, local/remote data sources
- Location: `lib/features/*/data/`
- Contains: Repository implementations, local datasources (Hive-backed), remote datasources (Firebase)
- Depends on: Domain layer (implements abstract repositories), Hive, Firebase
- Used by: Presentation layer (injected into BLoCs)
- Purpose: User interface and state management
- Location: `lib/features/*/presentation/`
- Contains: BLoC classes, pages (routable screens), widgets (UI components)
- Depends on: Domain/data layers (injected into BLoCs), Flutter UI framework
- Used by: Router directs to pages; pages consume BLoC state
- Purpose: Shared utilities, theme, constants, reusable widgets, and services
- Location: `lib/core/`
- Contains: Theme (colors, typography), constants, errors, extensions, reusable widgets, platform services
- Depends on: Flutter only (no feature-specific code)
- Used by: All features and app-level code
- Purpose: Application configuration and wiring
- Location: `lib/app/`
- Contains: Router configuration (AutoRoute), dependency injection setup (Injectable), app root widget
- Depends on: All layers (wires everything together)
- Used by: `main()` entry point
## Data Flow
## Key Abstractions
- Purpose: Pure game logic (board generation, mine placement, reveal mechanics, biome rules)
- Examples: `lib/features/game/domain/engine/game_engine.dart`
- Pattern: Static utility with no state dependencies; takes seeds and returns deterministic results for reproducible boards
- Purpose: Mediate between presentation and domain/data layers
- Examples: `GameBloc`, `AuthBloc`, `SubscriptionBloc`, `AchievementsBloc`
- Pattern: Listen to events, transform via business logic, emit new state; widgets rebuild on state changes
- Purpose: Abstract data access (local vs. remote)
- Examples: `lib/features/auth/domain/repositories/auth_repository.dart` (interface), `lib/features/auth/data/repositories/auth_repository_impl.dart` (implementation)
- Pattern: Domain defines interface; data layer implements with Hive/Firebase; BLoC injects concrete implementation
- Purpose: Low-level data access (Hive boxes, Firebase collections)
- Examples: `GameSaveDataSource`, `StatisticsLocalDataSource`, `AchievementsLocalDataSource`
- Pattern: Single responsibility (one datasource per data source type); handles serialization/deserialization
- Purpose: Immutable data models with business logic
- Examples: `lib/features/game/domain/entities/board.dart`, `lib/features/achievements/domain/entities/achievement.dart`
- Pattern: Freezed-generated classes with value equality, optional copy-with methods, JSON serialization
## Entry Points
- Location: `lib/main.dart`
- Triggers: App launch (by Flutter runtime)
- Responsibilities: Initialize Hive, Firebase, DI (GetIt), platform services (ads, analytics, notifications), set up error handlers, run root widget
- Location: `lib/app/router.dart`
- Triggers: Navigation via `context.router.pushRoute()` or initial route on launch
- Responsibilities: Define navigation routes (Splash → Dashboard/Game → Paywall/Skins), apply page transitions, attach analytics observer
- Location: `lib/app/app.dart`
- Triggers: Called by `main()`
- Responsibilities: Provide global BLoCs (AuthBloc, SubscriptionBloc, AchievementsBloc), configure theme, attach router
- Splash Page: Check authentication and remote config; route to onboarding or dashboard
- Dashboard: Tabbed bottom navigation with Home, Achievements, Statistics, Settings
- Feature Pages: Game, Daily Challenge, Skins, Leaderboard, Paywall
## Error Handling
- BLoC state includes `status` enum (idle, loading, success, error) and optional `errorMessage`
- Firebase services wrapped in try-catch with fallbacks (e.g., AuthBloc falls back to cached user)
- Errors logged to Firebase Crashlytics if configured; otherwise printed to debug console
- UI shows error toast or snackbar for user-facing failures (e.g., "Sign-in failed")
- Game continues offline; leaderboard and premium features gracefully disabled
## Cross-Cutting Concerns
- `debugPrint()` for development; Firebase Crashlytics for production crashes
- `AnalyticsService` tracks key events (sign-in, game started, achievement unlocked, revenue events)
- Domain entities validate invariants in constructors (e.g., `progressPercentage` clamped 0-1)
- Datasources validate serialized data during deserialization (e.g., JSON parsing with Freezed)
- No validation needed at BLoC layer—domain/data layers handle it
- `AuthRepository` manages Firebase anonymous auth and cached user state
- `AuthBloc` provides global auth status; features check auth status before sensitive operations
- Leaderboard, subscription, and feedback features require authentication
- `AnalyticsService` initialized after Firebase setup in `main()`
- Key flows tracked: app opened, sign-in completed, game started, achievement unlocked, subscription purchased
- User ID set after successful auth for user-scoped analytics
- `SoundService` manages audio playback for game events (reveal, mine explosion, streak milestone)
- Initialized lazily on first game start; respects device mute switch
- `NotificationService` handles local push for daily/weekly challenge reminders
- Scheduled via background task system; integrated with `DailyChallengeLocalDataSource`
<!-- GSD:architecture-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd:quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd:debug` for investigation and bug fixing
- `/gsd:execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->



<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd:profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
