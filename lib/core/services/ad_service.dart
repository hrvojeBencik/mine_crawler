import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';
import '../constants/app_constants.dart';

@lazySingleton
class AdService {
  static bool _initialized = false;

  RewardedInterstitialAd? _rewardedInterstitialAd;
  RewardedAd? _rewardedAd;
  bool _isLoadingRewarded = false;
  bool _isLoadingRewardedInterstitial = false;
  int _rewardedRetryAttempt = 0;
  int _interstitialRetryAttempt = 0;
  Timer? _rewardedRetryTimer;
  Timer? _interstitialRetryTimer;

  int _runsCompletedSinceAd = 0;
  static const int _adIntervalRuns = 2;

  VoidCallback? _onRewardedInterstitialCoins;

  bool get isRewardedAdReady => _rewardedAd != null;

  Future<void> initialize() async {
    try {
      await _requestConsentIfNeeded();
      await MobileAds.instance.initialize();
      _initialized = true;
      _loadRewardedInterstitialAd();
      _preloadRewardedAd();
    } catch (e) {
      debugPrint('AdService.initialize error: $e');
    }
  }

  /// Requests Google UMP (GDPR / EEA / UK) consent info and displays the
  /// consent form when required. Bounded by a short timeout so offline
  /// launches are never blocked.
  Future<void> _requestConsentIfNeeded() async {
    final completer = Completer<void>();
    try {
      final params = ConsentRequestParameters();
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              if (formError != null) {
                debugPrint('UMP form error: ${formError.message}');
              }
            });
          } catch (e) {
            debugPrint('UMP form exception: $e');
          } finally {
            if (!completer.isCompleted) completer.complete();
          }
        },
        (error) {
          debugPrint('UMP consent info update failed: ${error.message}');
          if (!completer.isCompleted) completer.complete();
        },
      );
      await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    } catch (e) {
      debugPrint('UMP consent skipped: $e');
    }
  }

  /// Whether the UMP privacy options entry point should be shown in Settings.
  Future<bool> isPrivacyOptionsRequired() async {
    try {
      final status =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  /// Opens the UMP privacy options form (GDPR consent management).
  Future<void> showPrivacyOptionsForm() async {
    final completer = Completer<void>();
    try {
      ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) {
          debugPrint('Privacy options form error: ${error.message}');
        }
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {},
      );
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

  void _loadRewardedInterstitialAd() {
    if (!_initialized || _isLoadingRewardedInterstitial) return;
    if (_rewardedInterstitialAd != null) return;
    _isLoadingRewardedInterstitial = true;

    RewardedInterstitialAd.load(
      adUnitId: _rewardedInterstitialAdId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingRewardedInterstitial = false;
          _interstitialRetryAttempt = 0;
          _rewardedInterstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoadingRewardedInterstitial = false;
          _rewardedInterstitialAd = null;
          _scheduleInterstitialRetry();
        },
      ),
    );
  }

  void _scheduleInterstitialRetry() {
    _interstitialRetryTimer?.cancel();
    _interstitialRetryAttempt = (_interstitialRetryAttempt + 1).clamp(1, 4);
    final delaySeconds = 5 * _interstitialRetryAttempt;
    _interstitialRetryTimer = Timer(
      Duration(seconds: delaySeconds),
      _loadRewardedInterstitialAd,
    );
  }

  void _preloadRewardedAd() {
    if (!_initialized || _isLoadingRewarded || _rewardedAd != null) return;
    _isLoadingRewarded = true;

    RewardedAd.load(
      adUnitId: _rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoadingRewarded = false;
          _rewardedRetryAttempt = 0;
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoadingRewarded = false;
          _rewardedAd = null;
          _scheduleRewardedRetry();
        },
      ),
    );
  }

  void _scheduleRewardedRetry() {
    _rewardedRetryTimer?.cancel();
    _rewardedRetryAttempt = (_rewardedRetryAttempt + 1).clamp(1, 4);
    final delaySeconds = 5 * _rewardedRetryAttempt;
    _rewardedRetryTimer = Timer(
      Duration(seconds: delaySeconds),
      _preloadRewardedAd,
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
    if (ad == null) {
      // Trigger a fresh load so the next eligible run has an ad ready
      _loadRewardedInterstitialAd();
      return;
    }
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

  /// Shows a preloaded rewarded ad immediately if available; otherwise falls
  /// back to an on-demand load. Always preloads the next ad afterwards.
  void loadRewardedAd({required VoidCallback onRewarded, VoidCallback? onFailed}) {
    if (!_initialized) {
      onFailed?.call();
      return;
    }

    final preloaded = _rewardedAd;
    if (preloaded != null) {
      _rewardedAd = null;
      _showRewarded(preloaded, onRewarded: onRewarded, onFailed: onFailed);
      _preloadRewardedAd();
      return;
    }

    // Fallback: load on demand
    RewardedAd.load(
      adUnitId: _rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _showRewarded(ad, onRewarded: onRewarded, onFailed: onFailed);
          _preloadRewardedAd();
        },
        onAdFailedToLoad: (_) {
          onFailed?.call();
          _scheduleRewardedRetry();
        },
      ),
    );
  }

  void _showRewarded(
    RewardedAd ad, {
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
  }) {
    bool rewarded = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!rewarded) onFailed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        onFailed?.call();
      },
    );
    ad.show(onUserEarnedReward: (_, _) {
      rewarded = true;
      onRewarded();
    });
  }

  void dispose() {
    _rewardedRetryTimer?.cancel();
    _interstitialRetryTimer?.cancel();
    _rewardedInterstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
