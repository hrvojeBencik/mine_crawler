import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class RemoteConfigService {
  FirebaseRemoteConfig? _remoteConfig;

  static const _defaultPrivacyUrl = 'https://example.com/privacy';
  static const _defaultTermsUrl = 'https://example.com/terms';

  Future<void> initialize() async {
    try {
      _remoteConfig = FirebaseRemoteConfig.instance;
      await _remoteConfig!.setDefaults({
        'privacy_policy_url': _defaultPrivacyUrl,
        'terms_of_service_url': _defaultTermsUrl,
      });
      await _remoteConfig!.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval:
            kDebugMode ? const Duration(minutes: 5) : const Duration(hours: 1),
      ));
      await _remoteConfig!.fetchAndActivate();
    } catch (e) {
      debugPrint('RemoteConfig init failed: $e');
    }
  }

  String get privacyPolicyUrl =>
      _remoteConfig?.getString('privacy_policy_url').isNotEmpty == true
          ? _remoteConfig!.getString('privacy_policy_url')
          : _defaultPrivacyUrl;

  String get termsOfServiceUrl =>
      _remoteConfig?.getString('terms_of_service_url').isNotEmpty == true
          ? _remoteConfig!.getString('terms_of_service_url')
          : _defaultTermsUrl;
}
