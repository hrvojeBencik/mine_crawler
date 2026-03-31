import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';
import '../constants/app_constants.dart';

@lazySingleton
class AdService {
  static bool _initialized = false;

  RewardedInterstitialAd? _rewardedInterstitialAd;
  int _runsCompletedSinceAd = 0;
  static const int _adIntervalRuns = 2;

  AppOpenAd? _appOpenAd;
  DateTime? _lastAppOpenAdShown;
  static const _appOpenAdCooldown = Duration(minutes: 5);

  VoidCallback? _onRewardedInterstitialCoins;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadRewardedInterstitialAd();
      _loadAppOpenAd();
    } catch (_) {}
  }

  String get _rewardedInterstitialAdId => Platform.isIOS
      ? AppConstants.adMobRewardedInterstitialIdIos
      : AppConstants.adMobRewardedInterstitialIdAndroid;

  String get _nativeAdId => Platform.isIOS
      ? AppConstants.adMobNativeIdIos
      : AppConstants.adMobNativeIdAndroid;

  String get _rewardedAdId => Platform.isIOS
      ? AppConstants.adMobRewardedIdIos
      : AppConstants.adMobRewardedIdAndroid;

  String get _appOpenAdId => Platform.isIOS
      ? AppConstants.adMobAppOpenIdIos
      : AppConstants.adMobAppOpenIdAndroid;

  void _loadRewardedInterstitialAd() {
    if (!_initialized) return;
    RewardedInterstitialAd.load(
      adUnitId: _rewardedInterstitialAdId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) => _rewardedInterstitialAd = ad,
        onAdFailedToLoad: (error) => _rewardedInterstitialAd = null,
      ),
    );
  }

  void onRunCompleted({required bool isPremium, VoidCallback? onCoinsRewarded}) {
    if (isPremium || !_initialized) return;
    _runsCompletedSinceAd++;
    if (_runsCompletedSinceAd >= _adIntervalRuns) {
      _onRewardedInterstitialCoins = onCoinsRewarded;
      _showRewardedInterstitial();
      _runsCompletedSinceAd = 0;
    }
  }

  void _showRewardedInterstitial() {
    final ad = _rewardedInterstitialAd;
    if (ad == null) return;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => ad.dispose(),
      onAdFailedToShowFullScreenContent: (ad, error) => ad.dispose(),
    );
    ad.show(onUserEarnedReward: (_, reward) {
      _onRewardedInterstitialCoins?.call();
      _onRewardedInterstitialCoins = null;
    });
    _rewardedInterstitialAd = null;
    _loadRewardedInterstitialAd();
  }

  NativeAd? createNativeAd({VoidCallback? onAdLoaded, VoidCallback? onAdFailed}) {
    if (!_initialized) return null;
    return NativeAd(
      adUnitId: _nativeAdId,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (_) => onAdLoaded?.call(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailed?.call();
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: const Color(0xFF0A0E21),
        cornerRadius: 14,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: const Color(0xFF4CAF50),
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white70,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
      ),
    )..load();
  }

  void _loadAppOpenAd() {
    if (!_initialized) return;
    AppOpenAd.load(
      adUnitId: _appOpenAdId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) => _appOpenAd = ad,
        onAdFailedToLoad: (error) => _appOpenAd = null,
      ),
    );
  }

  void showAppOpenAd({required bool isPremium}) {
    if (isPremium || !_initialized) return;
    if (_appOpenAd == null) return;
    final now = DateTime.now();
    if (_lastAppOpenAdShown != null && now.difference(_lastAppOpenAdShown!) < _appOpenAdCooldown) return;

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => ad.dispose(),
      onAdFailedToShowFullScreenContent: (ad, error) => ad.dispose(),
    );
    _appOpenAd!.show();
    _appOpenAd = null;
    _lastAppOpenAdShown = now;
    _loadAppOpenAd();
  }

  void loadRewardedAd({required VoidCallback onRewarded, VoidCallback? onFailed}) {
    if (!_initialized) { onFailed?.call(); return; }
    RewardedAd.load(
      adUnitId: _rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          bool rewarded = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) { ad.dispose(); if (!rewarded) onFailed?.call(); },
            onAdFailedToShowFullScreenContent: (ad, error) { ad.dispose(); onFailed?.call(); },
          );
          ad.show(onUserEarnedReward: (_, _) { rewarded = true; onRewarded(); });
        },
        onAdFailedToLoad: (_) => onFailed?.call(),
      ),
    );
  }

  void dispose() {
    _rewardedInterstitialAd?.dispose();
    _appOpenAd?.dispose();
  }
}
