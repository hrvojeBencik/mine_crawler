# Coding Conventions

**Analysis Date:** 2026-03-24

## Naming Patterns

**Files:**
- Classes and Widgets: `PascalCase` (e.g., `AnimatedButton`, `GamePage`, `AuthBloc`)
- Private/internal files: Prefixed with `_` when private widget state classes (e.g., `_GamePageBody`, `_AnimatedButtonState`)
- Feature files use descriptive names (e.g., `auth_bloc.dart`, `game_event.dart`, `auth_state.dart`)

**Functions:**
- Instance methods: `camelCase` (e.g., `_onStartRun`, `_onRevealCell`, `_onTapDown`, `updateAchievementProgress`)
- Private methods: Prefixed with `_` (e.g., `_onSignIn`, `_initHive`, `_isIOSSimulator`)
- Event handlers: Pattern `_on[EventName]` (e.g., `_onStartRun`, `_onToggleFlag`, `_onUpdateUsername`)
- Getters: `camelCase` without `get` prefix when possible (e.g., `screenSize`, `isSmallScreen`, `_isFlagMode`)

**Variables:**
- Instance variables: `camelCase`, private with `_` prefix (e.g., `_authRepository`, `_soundService`, `_controller`)
- Local variables: `camelCase` (e.g., `currentUser`, `activeIndex`, `errorMessage`)
- Boolean prefixes: Use `is`, `has`, `can` patterns (e.g., `isAuthenticated`, `hasShimmer`, `isDimmed`, `canProceed`)
- Constants: `SCREAMING_SNAKE_CASE` in constants files (e.g., `AppConstants.hiveGameStateBox`)

**Types:**
- Classes: `PascalCase` (e.g., `AppUser`, `GameState`, `Cell`)
- Enums: `camelCase` values (e.g., `CellState.unrevealed`, `LootType.scanner`, `AuthStatus.loading`)
- Sealed classes/interfaces: `PascalCase` with `Failure` suffix pattern (e.g., `ServerFailure`, `CacheFailure`)
- Type parameters: Single letter (e.g., `<T, Params>` in `UseCase<T, Params>`)

## Code Style

**Formatting:**
- Dart's default formatting via IDE/`dart format` (implied by `flutter_lints`)
- Line length: Standard (80-120 characters, enforced by linter)
- Indentation: 2 spaces

**Linting:**
- Framework: `flutter_lints` (strict mode enabled)
- Config file: `analysis_options.yaml`
- Key enforced rules:
  - `avoid_print`: Prefer `debugPrint` for development output
  - Standard Flutter effective Dart rules
  - No custom rule overrides present

**Code organization within files:**
- Import groups in order:
  1. Dart imports (e.g., `dart:async`, `dart:io`)
  2. Package imports (e.g., `package:flutter/`, `package:flutter_bloc/`)
  3. Generated files (e.g., `part 'X.freezed.dart'`, `part 'X.g.dart'`)
  4. Relative imports from same project (e.g., `import '../../core/...'`)
  5. Project barrel imports (e.g., `import 'package:mine_crawler/app/di.dart'`)

**Example from codebase:**
```dart
import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/constants/app_constants.dart';
```

## Import Organization

**Order:**
1. Dart library imports (e.g., `dart:async`, `dart:math`, `dart:ui`)
2. Flutter framework imports (e.g., `package:flutter/material.dart`, `package:flutter/foundation.dart`)
3. Third-party packages (e.g., `package:flutter_bloc/`, `package:auto_route/`, `package:freezed_annotation/`)
4. Generated files as `part` declarations
5. Relative imports from project (starting with `../`)
6. Project package imports (e.g., `package:mine_crawler/`)

**Path Aliases:**
- No path aliases configured. Imports use relative paths (`../`) or full package imports (`package:mine_crawler/...`)
- Examples:
  - Relative: `import '../../../../core/theme/app_colors.dart'`
  - Full package: `import 'package:mine_crawler/core/services/analytics_service.dart'`

## Error Handling

**Patterns:**
- **Exceptions**: Use sealed/specific exception types in `core/errors/exceptions.dart`
  - `ServerException`: For API/server failures
  - `CacheException`: For local storage failures

- **Failures**: Use sealed union types via `Freezed` in `core/errors/failures.dart`
  - `Failure.server()`, `Failure.cache()`, `Failure.network()`, `Failure.subscription()`, `Failure.game()`
  - Enables pattern matching with `switch` statements

- **Try-catch pattern**: In BLoCs and repositories
  ```dart
  try {
    final user = await _authRepository.signInAnonymously();
    emit(state.copyWith(status: AuthStatus.authenticated, user: user));
  } catch (e) {
    debugPrint('Sign-in failed: $e');
    emit(state.copyWith(status: AuthStatus.error, errorMessage: message));
  }
  ```

- **Silent failures with catchError**: Used for non-critical operations
  ```dart
  _leaderboardRepository
      .updateUsername(uid: currentUser.uid, newUsername: event.username)
      .catchError((_) {});
  ```

- **No null safety violations**: Use `?` for nullable, `!` only when certain after null checks

## Logging

**Framework:** `debugPrint()` from `package:flutter/foundation.dart`

**Patterns:**
- Development: Use `debugPrint()` for app setup logs (e.g., Firebase init, service failures)
- Errors: Log exceptions with context (e.g., `debugPrint('Anonymous sign-in failed: $e')`)
- Analytics: Use `AnalyticsService` for user-facing event tracking, not `debugPrint`

**Examples from codebase:**
```dart
debugPrint('Firebase not configured: $e');
debugPrint('Running in offline mode.');
debugPrint('AdService init failed: $e');
debugPrint('Skipping AdService on iOS simulator');
debugPrint('Uncaught error: $error');
```

## Comments

**When to Comment:**
- Non-obvious workarounds or platform-specific code
- Complex business logic or game mechanics
- Temporary disables (mark with reason)

**Examples from codebase:**
```dart
/// iOS 26 simulator ships a broken objective_c.framework dylib.
/// path_provider_foundation uses it, so Hive.initFlutter() crashes.
/// Detect simulator and provide a fallback path.
bool get _isIOSSimulator { ... }

// Ads temporarily disabled for release without premium
if (!_isIOSSimulator) { ... }

// TODO: Replace with your RevenueCat API keys
static const String revenueCatApiKeyIos = 'YOUR_REVENUECAT_IOS_KEY';
```

**JSDoc/Documentation:**
- Not widely used in this codebase
- BLoCs and core services lack documentation comments
- Freezed entities auto-generate factory constructors, so inline docs not needed

## Function Design

**Size:**
- BLoC event handlers: 50-300 lines (complex game logic justified)
- Utility/service methods: 10-50 lines preferred
- Widget build methods: Extract when exceeds ~100 lines (practice observed in `GamePage`, `DashboardPage`)

**Parameters:**
- Use named parameters for functions with multiple arguments
- Positional parameters only for single parameter functions
- Private class constructors used for DI (e.g., `AuthBloc(this._authRepository, ...)`)

**Return Values:**
- BLoC event handlers: Return `Future<void>`, emit state changes instead of returning values
- Repository methods: Return `Future<T>` or `Future<List<T>>` for async operations
- Services: Return `Future<void>` for initialization, `void` for getters
- Nullable returns: Use `?` syntax (e.g., `AppUser?`, `LootType?`)

## Module Design

**Exports:**
- Classes are exported at feature level, not barrels
- No `__init__.dart` or `index.dart` barrel files observed
- Imports reference full paths to specific files

**Feature Structure** (enforced pattern):
- `/data/repositories/`: Implementations of domain interfaces
- `/data/datasources/`: Local (Hive) or remote data access
- `/domain/repositories/`: Abstract interfaces
- `/domain/entities/`: Freezed immutable models
- `/presentation/bloc/`: BLoC, Events, States
- `/presentation/pages/`: Full-screen pages with `@RoutePage()`
- `/presentation/widgets/`: Reusable components

**Example from `game` feature:**
```
lib/features/game/
├── data/datasources/game_save_datasource.dart
├── domain/engine/game_engine.dart
├── domain/entities/
│   ├── board.dart
│   ├── cell.dart
│   ├── classic_config.dart
│   ├── power_up.dart
├── presentation/bloc/
│   ├── game_bloc.dart
│   ├── game_event.dart
│   ├── game_state.dart
├── presentation/pages/game_page.dart
└── presentation/widgets/
    ├── game_board.dart
    ├── game_hud.dart
    ├── inventory_bar.dart
```

---

*Convention analysis: 2026-03-24*
