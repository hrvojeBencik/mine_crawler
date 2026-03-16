# Mine Crawler - Next Features Implementation Plan

## Context

Mine Crawler v1.1.0 has been submitted for review. The game has solid core mechanics, daily challenges, achievements, leaderboards, cosmetics, and monetization (ads + RevenueCat subscription). The goal is to improve retention and viral growth before scaling subscriptions. These 4 features target: viral sharing (share card), deeper engagement (weekly challenges), habit formation (push notifications), and replayability for advanced players (hardcore mode).

---

## Implementation Order

| # | Feature | Effort | New Dependencies |
|---|---------|--------|-----------------|
| 1 | Hardcore Mode | ~1 day | None |
| 2 | Share Run Result (Visual Card) | ~2 days | None (Flutter native) |
| 3 | Weekly Challenges | ~2-3 days | None |
| 4 | Push Notifications | ~1-2 days | `flutter_local_notifications`, `timezone` |

---

## Feature 1: Hardcore Mode

**What:** Infinite board, 1 life, no power-ups/loot, Zone 3+ difficulty from the start (28% mine density, clusters, shadow mines, hot cells). Zone progression still applies but floor is brutal.

### Files to Create

**`lib/features/game/domain/entities/hardcore_biome.dart`**
- Static method `BiomeConfig forZone(int zone)` returning hardened biome configs
- Zone 1 hardcore: 28% density, 15% cluster, 8% shadow, 6% hot cell, 25s fog, empty loot rates
- Zone 2 hardcore: 31% density, 25% cluster, 10% shadow, 10% hot cell, 20s fog
- Zone 3+ hardcore: shift +2 zones from normal, cap at deep abyss values
- All zones have empty `lootSpawnRates: {}` (no power-ups, no loot)

### Files to Modify

1. **`lib/features/game/presentation/bloc/game_event.dart`**
   - Add: `const factory GameEvent.startHardcoreRun({int? seed}) = StartHardcoreRun;`

2. **`lib/features/game/presentation/bloc/game_state.dart`**
   - Add field: `@Default(false) bool isHardcoreMode`
   - Update `isVanillaMode` getter: `=> classicSize != null || isHardcoreMode`

3. **`lib/features/game/domain/entities/run_summary.dart`**
   - Add: `@Default(false) bool isHardcoreMode`

4. **`lib/features/game/presentation/bloc/game_bloc.dart`**
   - Register `on<StartHardcoreRun>(_onStartHardcoreRun)`
   - Handler: create board with `GameEngine.createBoard(seed)`, player with `hp: 1, maxHp: 1`, emit state with `isHardcoreMode: true, canContinue: false`
   - Modify `_getBiomeForZone()` (or wherever biome is resolved during mine generation): if `state.isHardcoreMode`, use `HardcoreBiome.forZone(zone)` instead of `BiomeConfig.forZone(zone)`
   - Tag `RunSummary` with `isHardcoreMode: true`
   - Submit to leaderboard with mode `'hardcore'`
   - Disable `canContinue` (no ad-continue in hardcore)

5. **`lib/features/game/domain/engine/game_engine.dart`**
   - Add optional `BiomeConfig Function(int)? biomeResolver` parameter to mine generation methods
   - When set, use it instead of `BiomeConfig.forZone(zone)` for density/cluster/shadow/hot lookups

6. **`lib/features/game/presentation/pages/game_page.dart`**
   - Add constructor param: `final bool isHardcoreMode;` (default false)
   - In `BlocProvider.create`: if `isHardcoreMode`, dispatch `StartHardcoreRun(seed: seed)`

7. **`lib/features/home/presentation/pages/home_page.dart`**
   - Add `_buildHardcoreModeButton()` below classic mode button
   - Red/dark accent with skull icon, "Hardcore" label, "1 HP · No power-ups · Max danger" subtitle
   - On tap: `context.router.push(GameRoute(isHardcoreMode: true))`

8. **`lib/app/router.dart`** + run `build_runner` for `router.gr.dart`
   - GameRoute already auto-generates from GamePage params

9. **`lib/features/game/presentation/widgets/run_over_sheet.dart`**
   - Show "HARDCORE" badge if `_summary.isHardcoreMode`

### Build Step
- `dart run build_runner build --delete-conflicting-outputs` (freezed + auto_route)

---

## Feature 2: Share Run Result (Visual Card)

**What:** A styled widget rendered as an image that users can share on social media. Shows score, zone, streak, time, and game branding.

### Approach
Use Flutter's native `RepaintBoundary` + `RenderRepaintBoundary.toImage()`. No new packages needed. `share_plus` already supports `Share.shareXFiles` for image sharing. Render the card widget off-screen via `Offstage`, capture as PNG, write to temp dir, share.

### Files to Create

**`lib/features/game/presentation/widgets/share_card.dart`**
- `ShareCardWidget(RunSummary summary, {bool isDailyChallenge, DailyChallengeGoal? goal, int dailyStreak})`
- Sized at 1080x1920 (9:16 aspect for stories)
- Layout:
  - Dark gradient background (AppColors.background -> surface)
  - Top: "MINE CRAWLER" branding + bug icon
  - Score section: large score number, biome name with zone color
  - Stats grid (2x2): cells revealed, longest streak, deepest zone, time
  - Coins earned badge
  - If daily challenge: challenge name, day #, completion badge, streak
  - Footer: "How deep can you crawl?" tagline
- Use `TextPainter` or standard Flutter widgets — must work without being visible on screen

**`lib/core/services/share_image_service.dart`**
- Static utility class (not injectable)
- `static Future<void> shareRunAsImage(GlobalKey cardKey)`:
  1. `RenderRepaintBoundary boundary = cardKey.currentContext!.findRenderObject()`
  2. `ui.Image image = await boundary.toImage(pixelRatio: 2.0)`
  3. `ByteData byteData = await image.toByteData(format: ui.ImageByteFormat.png)`
  4. Write PNG to `getTemporaryDirectory()/mine_crawler_share.png`
  5. `Share.shareXFiles([XFile(path)], subject: 'Mine Crawler')`

### Files to Modify

1. **`lib/features/game/presentation/widgets/run_over_sheet.dart`**
   - Add `GlobalKey _shareCardKey = GlobalKey()`
   - In `build()`, add `Offstage` child with `RepaintBoundary(key: _shareCardKey, child: SizedBox(width: 1080, height: 1920, child: ShareCardWidget(...)))`
   - Replace `_shareRun()` body: capture image via `ShareImageService.shareRunAsImage(_shareCardKey)`, fallback to text share on error

2. **`lib/features/daily_challenge/domain/daily_challenge_share.dart`**
   - Update `share()` to accept optional `GlobalKey` for image sharing
   - Keep text fallback

3. **`lib/features/daily_challenge/presentation/pages/daily_challenge_page.dart`**
   - Add share card key and offstage card widget for daily share
   - Update "Share Results" button to use image sharing

4. **`lib/core/services/analytics_service.dart`**
   - Update `logRunShared` to include `format: 'image'` vs `'text'` param

### Design Spec (for Figma)
- Canvas: 1080x1920px, dark background (#0D1117 -> #161B22 gradient)
- Top bar: Bug icon + "MINE CRAWLER" in white, bold, letter-spaced
- Hero section: Score in large bold text (48px+), zone name in biome accent color
- Stats: 2x2 grid with icon + label + value for each stat
- Daily variant: Replace hero with challenge info + completion badge
- Footer: Tagline + subtle app store badge/link

---

## Feature 3: Weekly Challenges

**What:** 50 harder challenges, one random per week (Monday-Sunday). Separate streak tracking, integrated into the daily challenge page as a tab.

### Files to Create

**`lib/features/daily_challenge/domain/weekly_challenge_pool.dart`**
- `const List<DailyChallengeGoal> weeklyChallengePool = [...]` — 50 challenges
- Distribution: 15 revealCells, 12 reachScore, 10 achieveStreak, 8 reachZone, 5 correctFlags
- Targets (significantly harder than daily):
  - revealCells: 800, 1000, 1200, 1500, 1800, 2000, 2200, 2500, 2800, 3000, 3500, 4000, 4500, 5000, 6000
  - reachScore: 20000, 25000, 30000, 35000, 40000, 45000, 50000, 60000, 70000, 80000, 90000, 100000
  - achieveStreak: 60, 70, 80, 90, 100, 120, 140, 160, 180, 200
  - reachZone: 4, 4, 5, 5, 5, 6, 6, 7
  - correctFlags: 25, 30, 35, 40, 50
- `DailyChallengeGoal getThisWeekChallenge(DateTime date)`:
  - Compute ISO week: `int weekNum = ((date.difference(DateTime(date.year, 1, 4)).inDays + DateTime(date.year, 1, 4).weekday) / 7).ceil()`
  - `final weekHash = date.year * 100 + weekNum`
  - `final index = (weekHash * 104729) % weeklyChallengePool.length`
- `DateTime weekStart(DateTime d)` — Monday 00:00
- `DateTime weekEnd(DateTime d)` — Sunday 23:59:59
- `int weekNumber(DateTime d)` — for display "#W12"

**`lib/features/daily_challenge/data/datasources/weekly_challenge_local_datasource.dart`**
- `@lazySingleton class WeeklyChallengeLocalDataSource`
- Mirror `DailyChallengeLocalDataSource` exactly
- Hive keys prefixed with `weekly_` (e.g., `weekly_attempted_2026-W12`)
- `_weekKey(DateTime date)` returns `yyyy-Www` format
- Methods: `hasAttemptedThisWeek()`, `hasCompletedThisWeek()`, `getThisWeekBestScore()`, `recordAttempt(score, {completed})`, `markCompleted()`, `getCurrentStreak()`, `getBestStreak()`, `getLeaderboard()`
- Streak: increments on completion, checks if *previous week* was completed

### Files to Modify

1. **`lib/features/game/presentation/bloc/game_event.dart`**
   - Add: `const factory GameEvent.startWeeklyChallenge({required DateTime date}) = StartWeeklyChallenge;`

2. **`lib/features/game/presentation/bloc/game_state.dart`**
   - Add: `@Default(false) bool isWeeklyChallenge`
   - Add: `DailyChallengeGoal? weeklyChallengeGoal`
   - Add: `DateTime? weeklyChallengeDate`

3. **`lib/features/game/domain/entities/run_summary.dart`**
   - Add: `@Default(false) bool isWeeklyChallenge`

4. **`lib/features/game/presentation/bloc/game_bloc.dart`**
   - Inject `WeeklyChallengeLocalDataSource` via constructor
   - Register `on<StartWeeklyChallenge>(_onStartWeeklyChallenge)`
   - Handler: mirror daily logic but use weekly pool, weekly datasource, set `isWeeklyChallenge: true`
   - Add `_isWeeklyChallengeComplete()` check in `_emitSafeReveal`
   - Update `_recordRunEnd` to handle weekly: record attempt, update stats, log analytics
   - Weekly uses same seed approach: `date.year * 100 + weekNumber` for board seed

5. **`lib/features/daily_challenge/presentation/pages/daily_challenge_page.dart`**
   - Add `DefaultTabController` with 2 tabs: "Daily" / "Weekly"
   - Refactor existing daily content into a reusable card builder
   - Weekly tab shows: this week's challenge, weekly streak, weekly leaderboard, play button
   - Play button navigates to `GameRoute(isWeeklyChallenge: true, weeklyChallengeDate: weekStart)`
   - Show days remaining in the week

6. **`lib/features/game/presentation/pages/game_page.dart`**
   - Add params: `final bool isWeeklyChallenge;` (default false), `final DateTime? weeklyChallengeDate;`
   - Dispatch `StartWeeklyChallenge(date:)` when `isWeeklyChallenge`

7. **`lib/features/game/presentation/widgets/run_over_sheet.dart`**
   - Add `_buildWeeklyChallengeProgress()` similar to daily progress card
   - Show when `_summary.isWeeklyChallenge`

8. **`lib/features/home/presentation/pages/home_page.dart`**
   - Add weekly completion tracking to `_loadData()`
   - Show weekly status in the challenge card (e.g., "Weekly: In Progress" badge)

9. **`lib/core/services/analytics_service.dart`**
   - Add weekly events: `logWeeklyStarted`, `logWeeklyCompleted`, `logWeeklyAttempted`

### Build Step
- `dart run build_runner build --delete-conflicting-outputs`

---

## Feature 4: Push Notifications for Daily Challenges

**What:** Local scheduled notifications reminding users to play daily challenges. Includes streak info. Configurable time, toggleable in settings.

### New Dependencies (pubspec.yaml)
```yaml
flutter_local_notifications: ^19.0.0
timezone: ^0.10.0
```

### Files to Create

**`lib/core/services/notification_service.dart`**
- `@lazySingleton class NotificationService`
- Fields: `FlutterLocalNotificationsPlugin _plugin`, Hive settings for enabled/hour/minute
- `Future<void> initialize()`:
  - Init plugin with Android/iOS settings
  - Init timezone data via `tz.initializeTimeZones()`
  - If enabled, reschedule notification (handles app restart)
- `Future<bool> requestPermission()`: request iOS permission, check Android 13+ permission
- `Future<void> scheduleDailyReminder({int hour, int minute})`:
  - Cancel existing notification (ID: 1001)
  - Schedule daily repeating via `zonedSchedule` with `matchDateTimeComponents: DateTimeComponents.time`
  - Notification title: "Mine Crawler Daily Challenge"
  - Body: "Your daily challenge is waiting! Keep your {streak}-day streak alive!" (or "Start a new streak today!")
  - Channel: `daily_reminder`, importance: high
- `Future<void> cancelDailyReminder()`: cancel notification ID 1001
- `bool get isEnabled` / `Future<void> setEnabled(bool)`: Hive `notification_enabled` key
- `int get reminderHour` / `int get reminderMinute`: Hive keys, default 9:00
- `Future<void> setReminderTime(int hour, int minute)`: save + reschedule
- `void updateStreakText(int streak)`: reschedule with updated streak count

### Platform Setup

**`android/app/src/main/AndroidManifest.xml`**
- Add: `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `POST_NOTIFICATIONS` permissions
- Add boot receiver for `flutter_local_notifications`

**`ios/Runner/AppDelegate.swift`**
- Add notification authorization request in `didFinishLaunchingWithOptions`

### Files to Modify

1. **`pubspec.yaml`**
   - Add `flutter_local_notifications: ^19.0.0` and `timezone: ^0.10.0`

2. **`lib/main.dart`**
   - After `configureDependencies()`, call `getIt<NotificationService>().initialize()`

3. **`lib/features/settings/presentation/pages/settings_page.dart`**
   - Add "NOTIFICATIONS" section after "GAMEPLAY" section
   - Toggle: "Daily Challenge Reminder" — calls `NotificationService.setEnabled()`
   - Tile: "Reminder Time" — opens time picker, calls `NotificationService.setReminderTime()`

4. **`lib/features/game/presentation/bloc/game_bloc.dart`**
   - In `_recordRunEnd`, after daily challenge completion, call `notificationService.updateStreakText(streak)`

5. **`lib/features/daily_challenge/presentation/pages/daily_challenge_page.dart`**
   - After first daily completion, show one-time prompt: "Get reminded about daily challenges?"
   - If accepted, enable notifications and request permission
   - Store "notification_prompt_shown" flag in Hive

### Build Step
- `flutter pub get`
- `dart run build_runner build --delete-conflicting-outputs` (for DI codegen)

---

## Verification Plan

### Hardcore Mode
- Start hardcore run from home page
- Verify 1 HP, no inventory bar, no loot spawns
- Verify zone 1 has high mine density (~28%), clusters, shadow mines
- Hit a mine -> immediate run over (no continue button)
- Score appears on leaderboard under 'hardcore' mode
- Retry works correctly

### Share Card
- Complete a run, tap "Share Run"
- Verify image is generated (not just text)
- Check image quality and layout on both iOS and Android
- Share to Messages/Instagram/Twitter and verify preview
- Test daily challenge share variant
- Fallback to text if image capture fails

### Weekly Challenges
- Open daily challenge page, verify "Daily" / "Weekly" tabs
- Weekly tab shows this week's challenge with correct goal
- Play weekly, verify harder targets
- Complete weekly, verify streak increments
- Wait for Monday rollover, verify new challenge appears
- Weekly leaderboard tracks scores separately

### Push Notifications
- Enable in settings, set time
- Background the app, wait for scheduled time
- Verify notification appears with streak info
- Tap notification, verify app opens
- Disable in settings, verify no more notifications
- Test on both iOS and Android

---

## Future Recommendations

### Speed Run Mode
- Timed mode: reveal max cells in 60/120/180 seconds
- Reuse infinite board, add countdown timer to `GameState`
- New `StartSpeedRun(duration)` event
- Separate leaderboard category
- Consider as a daily challenge type variant

### Seasonal Content
- Time-limited biome skins via `RemoteConfigService` flags
- Seasonal challenge pools (e.g., Halloween, Christmas themes)
- Limited-edition cell skins purchasable during events
- Config: `seasonal_event_id`, `seasonal_start_date`, `seasonal_end_date`

### Friend Challenges
- Share a specific seed via deep link — both play same board, compare scores
- Firebase Dynamic Links to pass seed
- "Challenge a Friend" button on run over sheet
- Results comparison page with side-by-side stats

### Subscription Value Expansion
- Subscriber-exclusive seasonal skins
- Ad-free gameplay
- Extra continue per run
- Early access to new modes
- Exclusive weekly challenge rewards
