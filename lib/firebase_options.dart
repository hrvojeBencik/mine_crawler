import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyALZpw6_RuQSozQsTyGxTJJissL9vsZQvI',
    appId: '1:521786130973:android:b395b7ff657c2f571dfcf4',
    messagingSenderId: '521786130973',
    projectId: 'mine-crawler-d8a7a',
    storageBucket: 'mine-crawler-d8a7a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB7nGm_7Vx-UyHDaRPfZXb7U2VfhCeftpE',
    appId: '1:521786130973:ios:2eec2b67af3eeb491dfcf4',
    messagingSenderId: '521786130973',
    projectId: 'mine-crawler-d8a7a',
    storageBucket: 'mine-crawler-d8a7a.firebasestorage.app',
    iosBundleId: 'dev.hrvojebencik.mineCrawler',
  );
}
