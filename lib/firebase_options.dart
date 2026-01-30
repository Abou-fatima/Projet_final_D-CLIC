// lib/firebase_options.dart
// Généré automatiquement par FlutterFire CLI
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDx8oc_T17PlSu7QD8EZGeqUJ6qCYBbyW0',
    appId: '1:561500292698:web:9787b98202b14e97503a63',
    messagingSenderId: '561500292698',
    projectId: 'edusmart-9f269',
    authDomain: 'edusmart-app.firebaseapp.com',
    storageBucket: 'edusmart-app.appspot.com',
    measurementId: 'G-...',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDx8oc_T17PlSu7QD8EZGeqUJ6qCYBbyW0',
    appId: '1:561500292698:android:9787b98202b14e97503a63',
    messagingSenderId: '561500292698',
    projectId: 'edusmart-9f269',
    storageBucket: 'edusmart-app.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDx8oc_T17PlSu7QD8EZGeqUJ6qCYBbyW0',
    appId: '1:561500292698:ios:9787b98202b14e97503a63',
    messagingSenderId: '561500292698',
    projectId: 'edusmart-9f269',
    storageBucket: 'edusmart-app.appspot.com',
    iosBundleId: 'com.edusmart.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDx8oc_T17PlSu7QD8EZGeqUJ6qCYBbyW0',
    appId: '1:561500292698:macos:9787b98202b14e97503a63',
    messagingSenderId: '561500292698',
    projectId: 'edusmart-9f269',
    storageBucket: 'edusmart-app.appspot.com',
    iosBundleId: 'com.edusmart.app',
  );
}