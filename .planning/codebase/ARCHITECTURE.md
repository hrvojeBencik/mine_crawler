# Architecture

**Analysis Date:** 2026-03-24

## Pattern Overview

**Overall:** Clean Architecture with Feature-Based Organization

**Key Characteristics:**
- Three distinct layers per feature: data (repositories + datasources), domain (entities + abstract repositories), presentation (BLoC + UI)
- BLoC pattern for state management with Freezed for immutable state/event objects
- GetIt + Injectable for dependency injection with code generation
- Hive for local persistence across all features
- Firebase (optional) for analytics, authentication, and remote configuration
- Feature-based directory structure with explicit separation of concerns

## Layers

**Domain Layer:**
- Purpose: Core business logic and data models, framework-agnostic
- Location: `lib/features/*/domain/`
- Contains: Entities (with Freezed), abstract repositories, use cases, engine logic
- Depends on: Nothing (pure Dart, no external dependencies)
- Used by: Data layer implements these contracts; presentation consumes entities

**Data Layer:**
- Purpose: Concrete repository implementations, local/remote data sources
- Location: `lib/features/*/data/`
- Contains: Repository implementations, local datasources (Hive-backed), remote datasources (Firebase)
- Depends on: Domain layer (implements abstract repositories), Hive, Firebase
- Used by: Presentation layer (injected into BLoCs)

**Presentation Layer:**
- Purpose: User interface and state management
- Location: `lib/features/*/presentation/`
- Contains: BLoC classes, pages (routable screens), widgets (UI components)
- Depends on: Domain/data layers (injected into BLoCs), Flutter UI framework
- Used by: Router directs to pages; pages consume BLoC state

**Core Layer:**
- Purpose: Shared utilities, theme, constants, reusable widgets, and services
- Location: `lib/core/`
- Contains: Theme (colors, typography), constants, errors, extensions, reusable widgets, platform services
- Depends on: Flutter only (no feature-specific code)
- Used by: All features and app-level code

**App Layer:**
- Purpose: Application configuration and wiring
- Location: `lib/app/`
- Contains: Router configuration (AutoRoute), dependency injection setup (Injectable), app root widget
- Depends on: All layers (wires everything together)
- Used by: `main()` entry point

## Data Flow

**Feature: Game (Example)**

1. User taps cell in `GamePage` (presentation)
2. Page dispatches `GameEvent.revealCell(row, col)` to `GameBloc`
3. `GameBloc` consumes event, calls `GameEngine.revealCell()` (domain logic)
4. Engine updates board state and checks win/loss conditions
5. `GameBloc` emits new `GameState` with updated board
6. Page rebuilds with new state, UI reflects changes
7. On run completion, `GameBloc` saves state via `GameSaveDataSource.saveRunSummary()` to Hive
8. `GameBloc` publishes score to `LeaderboardRepository` (remote) via Firebase

**Data Persistence Flow:**

1. Local state changes (game stats, achievements, skins) → saved to Hive immediately
2. User-generated data (leaderboard entries, feedback) → saved to Firebase Remote when authenticated
3. On app launch, `main()` initializes Hive boxes, then features load persisted state via datasources
4. Firebase is optional; app degrades gracefully if offline

**Authentication Flow:**

1. App launches, `AuthBloc` receives `SignIn` event
2. `AuthRepository` attempts Firebase anonymous sign-in
3. If successful, user UID persists locally and is used for leaderboard submissions
4. If offline, existing cached user is restored; leaderboards unavailable but game still playable

## Key Abstractions

**GameEngine:**
- Purpose: Pure game logic (board generation, mine placement, reveal mechanics, biome rules)
- Examples: `lib/features/game/domain/engine/game_engine.dart`
- Pattern: Static utility with no state dependencies; takes seeds and returns deterministic results for reproducible boards

**BLoC Pattern:**
- Purpose: Mediate between presentation and domain/data layers
- Examples: `GameBloc`, `AuthBloc`, `SubscriptionBloc`, `AchievementsBloc`
- Pattern: Listen to events, transform via business logic, emit new state; widgets rebuild on state changes

**Repository Pattern:**
- Purpose: Abstract data access (local vs. remote)
- Examples: `lib/features/auth/domain/repositories/auth_repository.dart` (interface), `lib/features/auth/data/repositories/auth_repository_impl.dart` (implementation)
- Pattern: Domain defines interface; data layer implements with Hive/Firebase; BLoC injects concrete implementation

**Datasource Pattern:**
- Purpose: Low-level data access (Hive boxes, Firebase collections)
- Examples: `GameSaveDataSource`, `StatisticsLocalDataSource`, `AchievementsLocalDataSource`
- Pattern: Single responsibility (one datasource per data source type); handles serialization/deserialization

**Entity Pattern:**
- Purpose: Immutable data models with business logic
- Examples: `lib/features/game/domain/entities/board.dart`, `lib/features/achievements/domain/entities/achievement.dart`
- Pattern: Freezed-generated classes with value equality, optional copy-with methods, JSON serialization

## Entry Points

**main():**
- Location: `lib/main.dart`
- Triggers: App launch (by Flutter runtime)
- Responsibilities: Initialize Hive, Firebase, DI (GetIt), platform services (ads, analytics, notifications), set up error handlers, run root widget

**AppRouter:**
- Location: `lib/app/router.dart`
- Triggers: Navigation via `context.router.pushRoute()` or initial route on launch
- Responsibilities: Define navigation routes (Splash → Dashboard/Game → Paywall/Skins), apply page transitions, attach analytics observer

**MineCrawlerApp:**
- Location: `lib/app/app.dart`
- Triggers: Called by `main()`
- Responsibilities: Provide global BLoCs (AuthBloc, SubscriptionBloc, AchievementsBloc), configure theme, attach router

**Splash → Dashboard → Features:**
- Splash Page: Check authentication and remote config; route to onboarding or dashboard
- Dashboard: Tabbed bottom navigation with Home, Achievements, Statistics, Settings
- Feature Pages: Game, Daily Challenge, Skins, Leaderboard, Paywall

## Error Handling

**Strategy:** Graceful degradation with user feedback

**Patterns:**
- BLoC state includes `status` enum (idle, loading, success, error) and optional `errorMessage`
- Firebase services wrapped in try-catch with fallbacks (e.g., AuthBloc falls back to cached user)
- Errors logged to Firebase Crashlytics if configured; otherwise printed to debug console
- UI shows error toast or snackbar for user-facing failures (e.g., "Sign-in failed")
- Game continues offline; leaderboard and premium features gracefully disabled

## Cross-Cutting Concerns

**Logging:**
- `debugPrint()` for development; Firebase Crashlytics for production crashes
- `AnalyticsService` tracks key events (sign-in, game started, achievement unlocked, revenue events)

**Validation:**
- Domain entities validate invariants in constructors (e.g., `progressPercentage` clamped 0-1)
- Datasources validate serialized data during deserialization (e.g., JSON parsing with Freezed)
- No validation needed at BLoC layer—domain/data layers handle it

**Authentication:**
- `AuthRepository` manages Firebase anonymous auth and cached user state
- `AuthBloc` provides global auth status; features check auth status before sensitive operations
- Leaderboard, subscription, and feedback features require authentication

**Analytics:**
- `AnalyticsService` initialized after Firebase setup in `main()`
- Key flows tracked: app opened, sign-in completed, game started, achievement unlocked, subscription purchased
- User ID set after successful auth for user-scoped analytics

**Sound/Audio:**
- `SoundService` manages audio playback for game events (reveal, mine explosion, streak milestone)
- Initialized lazily on first game start; respects device mute switch

**Notifications:**
- `NotificationService` handles local push for daily/weekly challenge reminders
- Scheduled via background task system; integrated with `DailyChallengeLocalDataSource`

---

*Architecture analysis: 2026-03-24*
