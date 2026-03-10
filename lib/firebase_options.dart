// lib/firebase_options.dart
//
// ⚠️ IMPORTANT: This file contains PLACEHOLDER values.
// You MUST replace these with your actual Firebase project configuration.
//
// Steps to get your config:
// 1. Go to https://console.firebase.google.com
// 2. Create or open your project
// 3. Click the gear icon → Project settings
// 4. Under "Your apps", click "Add app" and choose your platform
// 5. Download `google-services.json` (Android) and/or run `flutterfire configure`
//    to auto-generate this file.
//
// For quick setup, run:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// This will auto-generate the correct firebase_options.dart for all platforms.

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
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ─── REPLACE ALL VALUES BELOW WITH YOUR FIREBASE PROJECT CONFIG ───

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAH_tcIUaFePeIOwfq4XZeZ0TQdsPm4ND4',
    appId: '1:639304670665:web:966ef50a232a56e80d9c18',
    messagingSenderId: '639304670665',
    projectId: 'todo-app-af8e0',
    authDomain: 'todo-app-af8e0.firebaseapp.com',
    databaseURL: 'https://todo-app-af8e0-default-rtdb.firebaseio.com',
    storageBucket: 'todo-app-af8e0.firebasestorage.app',
    measurementId: 'G-CBWNQC0GCB',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDO8N3GZqxNmVWf6kboA-NX80pgdo7v3vs',
    appId: '1:639304670665:android:0b1c388127cfd6400d9c18',
    messagingSenderId: '639304670665',
    projectId: 'todo-app-af8e0',
    databaseURL: 'https://todo-app-af8e0-default-rtdb.firebaseio.com',
    storageBucket: 'todo-app-af8e0.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAstkvAR_arxOTISSz5fMOk0qpD52-EqBo',
    appId: '1:639304670665:ios:825cb1b91b55983a0d9c18',
    messagingSenderId: '639304670665',
    projectId: 'todo-app-af8e0',
    databaseURL: 'https://todo-app-af8e0-default-rtdb.firebaseio.com',
    storageBucket: 'todo-app-af8e0.firebasestorage.app',
    iosBundleId: 'com.example.todoApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    databaseURL: 'https://YOUR_PROJECT_ID-default-rtdb.firebaseio.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.todoApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_WINDOWS_API_KEY',
    appId: 'YOUR_WINDOWS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    databaseURL: 'https://YOUR_PROJECT_ID-default-rtdb.firebaseio.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );
}
