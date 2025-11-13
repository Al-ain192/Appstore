// File generated for Firebase project: storeapp-621f6
// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Configuración predeterminada de Firebase para cada plataforma.
/// Usada al inicializar Firebase en main.dart.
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
          'DefaultFirebaseOptions no está configurado para Linux.',
        );
      default:
        throw UnsupportedError(
          'Plataforma no soportada por FirebaseOptions.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD-pde8xJxZ2zBQAMyIjiJsSWV32JUTO9c',
    appId: '1:822416287669:web:2f638ff900ba25f6041bfc',
    messagingSenderId: '822416287669',
    projectId: 'storeapp-621f6',
    authDomain: 'storeapp-621f6.firebaseapp.com',
    storageBucket: 'storeapp-621f6.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD-pde8xJxZ2zBQAMyIjiJsSWV32JUTO9c',
    appId: '1:822416287669:android:2f638ff900ba25f6041bfc',
    messagingSenderId: '822416287669',
    projectId: 'storeapp-621f6',
    storageBucket: 'storeapp-621f6.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD-pde8xJxZ2zBQAMyIjiJsSWV32JUTO9c',
    appId: '1:822416287669:ios:2f638ff900ba25f6041bfc',
    messagingSenderId: '822416287669',
    projectId: 'storeapp-621f6',
    storageBucket: 'storeapp-621f6.firebasestorage.app',
    iosBundleId: 'com.example.storeapp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyD-pde8xJxZ2zBQAMyIjiJsSWV32JUTO9c',
    appId: '1:822416287669:ios:2f638ff900ba25f6041bfc',
    messagingSenderId: '822416287669',
    projectId: 'storeapp-621f6',
    storageBucket: 'storeapp-621f6.firebasestorage.app',
    iosBundleId: 'com.example.storeapp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyD-pde8xJxZ2zBQAMyIjiJsSWV32JUTO9c',
    appId: '1:822416287669:web:2f638ff900ba25f6041bfc',
    messagingSenderId: '822416287669',
    projectId: 'storeapp-621f6',
    storageBucket: 'storeapp-621f6.firebasestorage.app',
  );
}