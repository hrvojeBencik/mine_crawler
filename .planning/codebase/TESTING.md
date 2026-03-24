# Testing Patterns

**Analysis Date:** 2026-03-24

## Test Framework

**Runner:**
- `flutter_test` (built-in to Flutter SDK)
- Config: Default Flutter test setup (no custom config file)

**Assertion Library:**
- Dart's built-in `expect()` function and matchers (e.g., `isTrue`, `equals()`)

**Run Commands:**
```bash
flutter test                    # Run all tests
flutter test --watch          # Watch mode (re-run on file changes)
flutter test --coverage       # Generate coverage report
flutter test test/widget_test.dart  # Run specific test file
```

## Test File Organization

**Location:**
- Centralized in `/test/` directory (not co-located)
- Single placeholder test file present: `test/widget_test.dart`

**Naming:**
- Pattern: `*.dart` files in test directory
- Current: `widget_test.dart` (placeholder)
- Convention would follow: `{feature}_test.dart` for feature tests

**Structure:**
```
test/
├── widget_test.dart           # Placeholder smoke test
```

**Note:** Test directory is minimal. Only a placeholder test exists:

```dart
void main() {
  testWidgets('App smoke test placeholder', (WidgetTester tester) async {
    expect(true, isTrue);
  });
}
```

This indicates:
- No comprehensive test suite currently implemented
- Opportunity to expand with unit, widget, and integration tests
- Project is in early testing maturity phase

## Test Structure

**BLoC Pattern** (would be used for GameBloc, AuthBloc, etc.):
```dart
void main() {
  group('GameBloc', () {
    late GameBloc gameBloc;

    setUp(() {
      // Initialize BLoC with mocked dependencies
      gameBloc = GameBloc(
        mockSoundService,
        mockStatsSource,
        // ... other dependencies
      );
    });

    tearDown(() {
      gameBloc.close();
    });

    group('StartRun event', () {
      blocTest<GameBloc, GameState>(
        'emits GameState with loading status',
        build: () => gameBloc,
        act: (bloc) => bloc.add(const StartRun(seed: 12345)),
        expect: () => [
          GameState(status: GameStatus.loading),
          GameState(status: GameStatus.running, board: mockBoard),
        ],
      );
    });
  });
}
```

**Widget Test Pattern** (would be used for GamePage, DashboardPage):
```dart
void main() {
  group('GamePage Widget', () {
    testWidgets('renders game board', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: GamePage(),
        ),
      );

      expect(find.byType(GameBoard), findsOneWidget);
      expect(find.byType(GameHUD), findsOneWidget);
    });
  });
}
```

## Mocking

**Framework:** Would use `mocktail` (from `pubspec.yaml` dev deps), but no tests currently use it
- Recommended pattern: Mock repository interfaces (`AuthRepository`, `LeaderboardRepository`)
- Mock service classes (`SoundService`, `AnalyticsService`, `NotificationService`)
- Mock data sources (`StatisticsLocalDataSource`, `AchievementsLocalDataSource`)

**Example mock setup** (recommended pattern):
```dart
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class MockSoundService extends Mock implements SoundService {}

void main() {
  late MockAuthRepository mockAuthRepo;
  late AuthBloc authBloc;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    authBloc = AuthBloc(mockAuthRepo);
  });

  test('AuthBloc emits authenticated on successful sign-in', () async {
    when(() => mockAuthRepo.signInAnonymously()).thenAnswer(
      (_) async => AppUser(uid: 'test-uid', username: 'testuser'),
    );

    // Test emission...
  });
}
```

**What to Mock:**
- Repository implementations (abstract interfaces exist, mock the impl)
- External services (analytics, ads, notifications — they're injectable)
- Data sources (local Hive storage)
- Remote APIs (Firebase, leaderboards)

**What NOT to Mock:**
- Core Freezed entities (immutable value objects)
- Extensions (context_extensions.dart)
- App colors/theme
- Utility functions

## Fixtures and Factories

**Test Data:**
No test fixtures currently exist. Would follow this pattern:

```dart
// test/fixtures/auth_fixtures.dart
class AuthFixtures {
  static final appUser = AppUser(
    uid: 'test-uid-123',
    username: 'testuser',
  );

  static final authState = AuthState(
    status: AuthStatus.authenticated,
    user: appUser,
  );
}

// Usage in tests:
expect(state.user, equals(AuthFixtures.appUser));
```

**Location:**
- Would be in `test/fixtures/` subdirectory
- Organized by feature: `auth_fixtures.dart`, `game_fixtures.dart`, etc.

## Coverage

**Requirements:** Not enforced in `analysis_options.yaml`

**View Coverage:**
```bash
flutter test --coverage
# Generates lcov.info file in coverage/
```

**Tools:**
- `lcov` can convert coverage to HTML:
  ```bash
  genhtml coverage/lcov.info -o coverage/html
  ```

**Current State:** No coverage targets set. Codebase is not currently measured.

## Test Types

**Unit Tests:**
- **Scope:** Core business logic (game engine, BLoC handlers, repository methods)
- **Approach:** Test pure functions and state transitions in isolation
- **Example:** Test `GameBloc._onStartRun` event handler logic without UI

**Integration Tests:**
- **Scope:** Multiple components working together (BLoC + Repository + DataSource)
- **Approach:** Spin up real (or test-stubbed) instances; test data flow
- **Example:** Start a game run end-to-end, verify board state, statistics saved, analytics logged

**E2E Tests:**
- **Framework:** Not currently used (no integration_test/ directory)
- **Would use:** `integration_test` package with `flutter_test`
- **Example:** Full user journey — auth, start game, play, save progress, view leaderboard

## Common Patterns

**Async Testing (BLoC):**

Using `bloc_test` package (recommended but not yet in pubspec.yaml):

```dart
blocTest<GameBloc, GameState>(
  'emits RevealCell state after cell reveal',
  build: () => gameBloc,
  seed: () => GameState(board: initialBoard),
  act: (bloc) => bloc.add(RevealCell(row: 0, col: 0)),
  expect: () => [
    GameState(
      board: boardWithRevealedCell,
      status: GameStatus.running,
    ),
  ],
);
```

**Error Testing:**

```dart
blocTest<AuthBloc, AuthState>(
  'emits error state on failed sign-in',
  build: () => authBloc,
  setUp: () {
    when(() => mockAuthRepo.signInAnonymously())
        .thenThrow(ServerException('Firebase unavailable'));
  },
  act: (bloc) => bloc.add(const SignIn()),
  expect: () => [
    AuthState(status: AuthStatus.error, errorMessage: contains('failed')),
  ],
);
```

## Testing Gap Analysis

**Currently Missing:**
- No unit tests for BLoCs (AuthBloc, GameBloc, SubscriptionBloc, AchievementsBloc)
- No tests for repository implementations (AuthRepositoryImpl, SubscriptionRepositoryImpl)
- No tests for data sources (local Hive storage, Firebase operations)
- No widget tests for pages or reusable components
- No integration tests for feature flows
- No E2E tests

**High-Priority to Implement:**
1. **GameBloc tests:** Complex event logic, multiple state transitions
2. **Cell reveal logic tests:** Core game mechanic validation
3. **Achievement unlock tests:** Business rule validation
4. **Authentication flow tests:** Sign-in, user persistence
5. **Statistics persistence tests:** Hive local storage integration

**Recommended Test Count:**
- Unit tests: 150+ (core game logic, BLoC handlers, repositories)
- Widget tests: 50+ (critical UI paths, animations)
- Integration tests: 20+ (feature workflows)
- Total coverage target: 80% (per global conventions)

---

*Testing analysis: 2026-03-24*
