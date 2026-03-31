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
import 'features/subscription/presentation/bloc/subscription_bloc.dart';
import 'features/subscription/presentation/bloc/subscription_state.dart';
import 'core/constants/app_constants.dart';
import 'core/services/analytics_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/remote_config_service.dart';
import 'firebase_options.dart';

bool _firebaseInitialized = false;
// ignore: unused_element — held alive intentionally to keep the listener active
AppLifecycleListener? _appLifecycleListener;

/// iOS 26 simulator ships a broken objective_c.framework dylib.
/// path_provider_foundation uses it, so Hive.initFlutter() crashes.
/// Try the normal path first; fall back to a manual directory on failure.
Future<void> _initHive() async {
  try {
    await Hive.initFlutter();
  } catch (e) {
    debugPrint('Hive.initFlutter() failed ($e), using fallback path');
    final dir = Directory('/tmp/mine_crawler_hive');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    Hive.init(dir.path);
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

      try {
        await getIt<AdService>().initialize();
      } catch (e) {
        debugPrint('AdService init failed: $e');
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

      _appLifecycleListener = AppLifecycleListener(
        onStateChange: (state) {
          if (state == AppLifecycleState.resumed) {
            try {
              final subState = getIt<SubscriptionBloc>().state;
              final isPremium = subState is SubscriptionLoaded && subState.status.isPremium;
              getIt<AdService>().showAppOpenAd(isPremium: isPremium);
            } catch (_) {}
          }
        },
      );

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
