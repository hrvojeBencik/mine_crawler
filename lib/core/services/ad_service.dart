import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';
import '../constants/app_constants.dart';

@lazySingleton
class AdService {
  static bool _initialized = false;
  InterstitialAd? _interstitialAd;
  int _runsCompletedSinceAd = 0;

  /// Show interstitial every 3 runs (from game spec)
  static const int _adIntervalRuns = 3;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadInterstitialAd();
    } catch (_) {
      // Ads not configured
    }
  }

  String get _interstitialAdId => Platform.isIOS
      ? AppConstants.adMobInterstitialIdIos
      : AppConstants.adMobInterstitialIdAndroid;

  String get _bannerAdId => Platform.isIOS
      ? AppConstants.adMobBannerIdIos
      : AppConstants.adMobBannerIdAndroid;

  String get _rewardedAdId => Platform.isIOS
      ? AppConstants.adMobRewardedIdIos
      : AppConstants.adMobRewardedIdAndroid;

  void _loadInterstitialAd() {
    if (!_initialized) return;
    InterstitialAd.load(
      adUnitId: _interstitialAdId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  /// Call after each run ends. Shows interstitial every [_adIntervalRuns] runs.
  void onRunCompleted({required bool isPremium}) {
    if (isPremium || !_initialized) return;
    _runsCompletedSinceAd++;
    if (_runsCompletedSinceAd >= _adIntervalRuns) {
      showInterstitial();
      _runsCompletedSinceAd = 0;
    }
  }

  void showInterstitial() {
    _interstitialAd?.show();
    _interstitialAd = null;
    _loadInterstitialAd();
  }

  BannerAd? createBannerAd() {
    if (!_initialized) return null;
    return BannerAd(
      adUnitId: _bannerAdId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(onAdFailedToLoad: (ad, error) => ad.dispose()),
    )..load();
  }

  /// Load and show a rewarded ad (e.g., continue run, starter loot)
  void loadRewardedAd({required void Function() onRewarded}) {
    if (!_initialized) return;
    RewardedAd.load(
      adUnitId: _rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.show(onUserEarnedReward: (_, _) => onRewarded());
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  void dispose() {
    _interstitialAd?.dispose();
  }
}
