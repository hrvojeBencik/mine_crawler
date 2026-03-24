# Technology Stack

**Analysis Date:** 2026-03-24

## Languages

**Primary:**
- Dart 3.11.0+ - All application code, business logic, and UI

**Secondary:**
- Kotlin - Android native integration and plugin support
- Swift - iOS native integration and plugin support

## Runtime

**Environment:**
- Flutter (latest stable) - Cross-platform mobile framework
- Dart VM - Runtime execution

**Package Manager:**
- pub/pubspec - Dart package management
- Lockfile: pubspec.lock (present)

## Frameworks

**Core:**
- Flutter - Mobile UI framework for Android/iOS
- Clean Architecture - Project organization with BLoC/Cubit pattern

**State Management:**
- flutter_bloc ^9.1.1 - State management and event handling
- injectable ^2.5.0 - Dependency injection via code generation
- get_it ^9.2.1 - Service locator for managing dependencies

**Navigation:**
- auto_route ^11.1.0 - Type-safe routing with nested navigation support

**Code Generation:**
- freezed ^3.0.0 - Immutable data class generation
- json_serializable ^6.9.4 - JSON serialization code generation
- injectable_generator ^2.7.0 - DI code generation
- auto_route_generator ^10.5.0 - Route generation
- build_runner ^2.4.14 - Code generation orchestration

**Testing:**
- flutter_test - Flutter widget and unit testing framework
- (No mocking framework configured; tests are minimal)

**UI & Animation:**
- google_fonts ^8.0.2 - Google Fonts integration
- flutter_animate ^4.5.2 - Animation utilities

## Key Dependencies

**Critical - Storage & State:**
- hive_flutter ^1.1.0 - Local NoSQL storage for offline data (game state, settings, user data)

**Critical - Analytics & Monitoring:**
- firebase_core - Firebase initialization (optional but configured)
- firebase_analytics - Event tracking and analytics
- firebase_crashlytics - Error reporting and crash monitoring
- firebase_remote_config - Feature flags and remote configuration

**Critical - Monetization:**
- purchases_flutter ^9.13.1 - RevenueCat SDK for in-app purchases and subscriptions (Premium features)
- google_mobile_ads ^7.0.0 - Google AdMob for banner, interstitial, and rewarded ads

**Infrastructure:**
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

**Code Utilities:**
- json_annotation ^4.9.0 - JSON serialization annotations
- freezed_annotation ^3.0.0 - Immutable class annotations

## Configuration

**Environment:**
- Environment variables not used; all configuration via code or remote config
- Firebase Remote Config enabled for feature toggles and runtime configuration

**Secrets & Keys:**
- RevenueCat keys: Stored in `lib/core/constants/app_constants.dart` (requires proper setup with actual keys)
- AdMob IDs: Platform-specific (Android/iOS) in `lib/core/constants/app_constants.dart`
  - Debug mode uses Google test ad unit IDs
  - Production uses app-specific ad unit IDs
- Firebase API keys: In `lib/firebase_options.dart` (generated via `flutterfire configure`)

**Build Configuration:**
- `android/app/build.gradle.kts` - Android build configuration (Kotlin DSL)
- `android/build.gradle.kts` - Gradle plugin management
- `ios/Podfile` - CocoaPods configuration for iOS dependencies
- `pubspec.yaml` - Dart/Flutter package configuration
- `analysis_options.yaml` - Dart analyzer and linter rules (uses flutter_lints)

**Platform-Specific:**
- Android: minSdk 21 (Flutter default), targetSdk 35 (Flutter default), Kotlin 1.9+, Java 17
- iOS: Minimum deployment target managed via ios/Podfile
- iOS simulator workaround: Path provider FFI issue patched in `lib/main.dart` (lines 22-36)

## Platform Requirements

**Development:**
- Flutter SDK 3.11.0+
- Dart SDK 3.11.0+
- Android: Android SDK, Android Studio or equivalent build tools
- iOS: Xcode 14+, CocoaPods
- IDE: Android Studio, VS Code with Flutter extension, or IntelliJ IDEA

**Production:**
- Android 5.0+ (API 21+)
- iOS 11.0+ (based on Flutter defaults)
- Google Play Store (Android distribution)
- Apple App Store (iOS distribution)

**Deployment Infrastructure:**
- Firebase projects (Analytics, Crashlytics, Remote Config) - must be configured via Google Cloud Console
- Google AdMob account with app ID and ad unit IDs
- RevenueCat account for subscription management
- Apple developer account for iOS code signing
- Google Play Developer account for Android releases

---

*Stack analysis: 2026-03-24*
