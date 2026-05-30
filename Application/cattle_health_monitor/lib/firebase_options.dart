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
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAyJaaQV_4GPN3dMBmuAPh9h9aLUVw9Hlk',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'cattle-health-monitoring-chms',
    databaseURL:
        'https://cattle-health-monitoring-chms-default-rtdb.firebaseio.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAyJaaQV_4GPN3dMBmuAPh9h9aLUVw9Hlk',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'cattle-health-monitoring-chms',
    databaseURL:
        'https://cattle-health-monitoring-chms-default-rtdb.firebaseio.com',
    iosBundleId: 'com.chms.cattleHealthMonitor',
  );
}
