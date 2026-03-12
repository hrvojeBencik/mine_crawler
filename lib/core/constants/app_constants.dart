import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Mine Crawler';
  static const String appVersion = '0.1.0';

  // Hive box names
  static const String hiveGameStateBox = 'game_state';
  static const String hiveSettingsBox = 'settings';
  static const String hiveUserBox = 'user';

  // RevenueCat API keys
  // TODO: Replace with your RevenueCat API keys
  static const String revenueCatApiKeyIos = 'YOUR_REVENUECAT_IOS_KEY';
  static const String revenueCatApiKeyAndroid = 'YOUR_REVENUECAT_ANDROID_KEY';
  static const String revenueCatEntitlementId = 'Mine Crawler Pro';

  // AdMob IDs — debug IDs used automatically in debug mode
  // TODO: Replace production IDs with your AdMob unit IDs
  static const String adMobBannerIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/9214589741'
      : 'YOUR_ADMOB_BANNER_ANDROID';

  static const String adMobBannerIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/2435281174'
      : 'YOUR_ADMOB_BANNER_IOS';

  static const String adMobInterstitialIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'YOUR_ADMOB_INTERSTITIAL_ANDROID';

  static const String adMobInterstitialIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'YOUR_ADMOB_INTERSTITIAL_IOS';

  static const String adMobRewardedIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'YOUR_ADMOB_REWARDED_ANDROID';

  static const String adMobRewardedIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'YOUR_ADMOB_REWARDED_IOS';
}
