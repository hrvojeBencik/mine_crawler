import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mine_crawler/core/services/ad_service.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/constants/app_constants.dart';
import 'core/services/analytics_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/remote_config_service.dart';
import 'firebase_options.dart';

bool _firebaseInitialized = false;

/// iOS 26 simulator ships a broken objective_c.framework dylib.
/// path_provider_foundation uses it, so Hive.initFlutter() crashes.
/// Detect simulator and provide a fallback path.
bool get _isIOSSimulator {
  if (!Platform.isIOS) return false;
  return Platform.environment.containsKey('SIMULATOR_DEVICE_NAME');
}

Future<void> _initHive() async {
  if (_isIOSSimulator) {
    // On iOS simulator with broken objective_c FFI, use a temp directory
    // that doesn't require path_provider.
    final dir = Directory('${Platform.environment['HOME']}/Documents/hive');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    Hive.init(dir.path);
  } else {
    await Hive.initFlutter();
  }
  await Hive.openBox(AppConstants.hiveGameStateBox);
  await Hive.openBox(AppConstants.hiveSettingsBox);
  await Hive.openBox(AppConstants.hiveUserBox);
}

void main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Lock to portrait
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // System UI styling
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF0A0E21),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      );

      // Initialize Hive local storage
      await _initHive();

      // Initialize Firebase (optional — app works without it)
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        _firebaseInitialized = true;
      } catch (e) {
        debugPrint('Firebase not configured: $e');
        debugPrint('Running in offline mode.');
      }

      // Initialize dependencies (Injectable)
      configureDependencies();

      // Ads temporarily disabled for release without premium
      if (!_isIOSSimulator) {
        try {
          await getIt<AdService>().initialize();
        } catch (e) {
          debugPrint('AdService init failed: $e');
        }
      } else {
        debugPrint('Skipping AdService on iOS simulator');
      }

      try {
        await getIt<AnalyticsService>().initialize();
        getIt<AnalyticsService>().logAppOpened();
      } catch (_) {}

      // Route Flutter framework errors to Crashlytics
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        if (_firebaseInitialized) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        }
      };

      try {
        await getIt<RemoteConfigService>().initialize();
      } catch (_) {}

      try {
        await getIt<NotificationService>().initialize();
      } catch (e) {
        debugPrint('NotificationService init failed: $e');
      }

      runApp(const MineCrawlerApp());
    },
    (error, stack) {
      debugPrint('Uncaught error: $error');
      debugPrint('Stack: $stack');
      // Route async errors to Crashlytics
      if (_firebaseInitialized) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      }
    },
  );
}
