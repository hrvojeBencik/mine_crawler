import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'MineCrawler';
  static const String appVersion = '1.2.0';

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
  static const String adMobBannerIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/9214589741'
      : 'ca-app-pub-7471321356104495/6956034665';

  static const String adMobBannerIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/2435281174'
      : 'ca-app-pub-7471321356104495/3792517994';

  static const String adMobInterstitialIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-7471321356104495/8185355857';

  static const String adMobInterstitialIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-7471321356104495/2815677352';

  static const String adMobRewardedIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-7471321356104495/6754922363';

  static const String adMobRewardedIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-7471321356104495/2653827571';

  // Native Ad IDs
  static const String adMobNativeIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/2247696110'
      : 'ca-app-pub-7471321356104495/NATIVE_ANDROID_ID';

  static const String adMobNativeIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/3986624511'
      : 'ca-app-pub-7471321356104495/NATIVE_IOS_ID';

  // App Open Ad IDs
  static const String adMobAppOpenIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/9257395921'
      : 'ca-app-pub-7471321356104495/APP_OPEN_ANDROID_ID';

  static const String adMobAppOpenIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/5575463023'
      : 'ca-app-pub-7471321356104495/APP_OPEN_IOS_ID';

  // Rewarded Interstitial Ad IDs
  static const String adMobRewardedInterstitialIdAndroid = kDebugMode
      ? 'ca-app-pub-3940256099942544/5354046379'
      : 'ca-app-pub-7471321356104495/REWARDED_INTERSTITIAL_ANDROID_ID';

  static const String adMobRewardedInterstitialIdIos = kDebugMode
      ? 'ca-app-pub-3940256099942544/6978759866'
      : 'ca-app-pub-7471321356104495/REWARDED_INTERSTITIAL_IOS_ID';
}
