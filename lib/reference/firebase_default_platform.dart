
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'MOCK_API_KEY',
    authDomain: 'mock-project.firebaseapp.com',
    databaseURL: 'https://mock-project-default-rtdb.firebaseio.com',
    projectId: 'mock-project',
    storageBucket: 'mock-project.appspot.com',
    messagingSenderId: '000000000000',
    appId: '1:000000000000:web:mock0000000000000000',
    measurementId: 'G-MOCK000000',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'MOCK_API_KEY',
    appId: '1:000000000000:android:mock000000000000',
    authDomain: 'mock-project.firebaseapp.com',
    messagingSenderId: '000000000000',
    projectId: 'mock-project',
    storageBucket: 'mock-project.appspot.com',
    databaseURL: 'https://mock-project-default-rtdb.firebaseio.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'MOCK_API_KEY',
    appId: '1:000000000000:ios:mock000000000000',
    authDomain: 'mock-project.firebaseapp.com',
    messagingSenderId: '000000000000',
    projectId: 'mock-project',
    databaseURL: 'https://mock-project-default-rtdb.firebaseio.com',
    storageBucket: 'mock-project.appspot.com',
    androidClientId: 'MOCK_ANDROID_CLIENT_ID',
    iosClientId: 'MOCK_IOS_CLIENT_ID',
    iosBundleId: 'com.example.mock',
  );
}
