import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for Web platform.',
        );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for iOS platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDe4iR99cttTjVX9oGrFh9a6dIZpSG5hxk',
    appId: '1:837300129282:android:818db5ddf061f3135e211b',
    messagingSenderId: '837300129282',
    projectId: 'to-do-list-fbdf9',
    databaseURL: 'https://to-do-list-fbdf9-default-rtdb.firebaseio.com',
    storageBucket: 'to-do-list-fbdf9.firebasestorage.app',
  );
}