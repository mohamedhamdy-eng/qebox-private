import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;

import '../../firebase_options.dart';

enum AppEnvironment { development, demo, production }

abstract final class AppFirebaseOptions {
  static const _environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: kReleaseMode ? 'production' : 'development',
  );

  static AppEnvironment get environment => switch (_environment) {
    'production' => AppEnvironment.production,
    'demo' => AppEnvironment.demo,
    _ => AppEnvironment.development,
  };

  /// The demo environment (`--dart-define=APP_ENV=demo`): a separate Firebase project on
  /// the free plan, with the functions on the demo server instead of Cloud Functions.
  /// Every value comes from the build, so a demo build never falls back to a real project.
  static const _demoProject = String.fromEnvironment('DEMO_FIREBASE_PROJECT');
  static const _demoApiKey = String.fromEnvironment('DEMO_FIREBASE_API_KEY');
  static const _demoAppId = String.fromEnvironment('DEMO_FIREBASE_APP_ID');
  static const _demoSenderId = String.fromEnvironment(
    'DEMO_FIREBASE_SENDER_ID',
  );

  /// Where the functions answer in the demo: `https://<host>/<project>/us-central1`.
  /// Empty outside the demo: the app then calls Cloud Functions as before.
  static String get functionsUrl => environment == AppEnvironment.demo
      ? const String.fromEnvironment('FUNCTIONS_URL')
      : '';

  static FirebaseOptions get _demoOptions {
    const realProjects = {'qeboxprivate', 'qeboxprivate-dev'};
    if (_demoProject.isEmpty ||
        _demoApiKey.isEmpty ||
        _demoAppId.isEmpty ||
        functionsUrl.isEmpty) {
      throw StateError(
        'A demo build needs DEMO_FIREBASE_PROJECT, DEMO_FIREBASE_API_KEY, '
        'DEMO_FIREBASE_APP_ID and FUNCTIONS_URL.',
      );
    }
    if (realProjects.contains(_demoProject)) {
      throw StateError('$_demoProject is a real Qebox project, not a demo.');
    }
    return const FirebaseOptions(
      apiKey: _demoApiKey,
      appId: _demoAppId,
      messagingSenderId: _demoSenderId,
      projectId: _demoProject,
      authDomain: '$_demoProject.firebaseapp.com',
    );
  }

  /// The computer that runs the Firebase emulators, for example
  /// `--dart-define=EMULATOR_HOST=192.168.1.20`. Ignored in release builds.
  static const emulatorHost = kReleaseMode
      ? ''
      : String.fromEnvironment('EMULATOR_HOST');

  static bool get usesEmulators => emulatorHost.isNotEmpty;

  /// The ports in firebase.json.
  static const authEmulatorPort = 9098;
  static const firestoreEmulatorPort = 8086;
  static const functionsEmulatorPort = 5002;

  static FirebaseOptions get currentPlatform {
    if (environment == AppEnvironment.demo && !usesEmulators) {
      return _demoOptions;
    }
    if (environment == AppEnvironment.production && !usesEmulators) {
      return DefaultFirebaseOptions.currentPlatform;
    }

    return FirebaseOptions(
      apiKey: 'AIzaSyCPEjF0P8fBtAAwuuTQbM-9a1w-3AyHpWI',
      appId: '1:351461836187:android:45b864ca9bd85229f60d3e',
      messagingSenderId: '351461836187',
      // demo- projects exist only on the emulators.
      projectId: usesEmulators ? 'demo-qebox' : 'qeboxprivate-dev',
      authDomain: 'qeboxprivate-dev.firebaseapp.com',
      storageBucket: 'qeboxprivate-dev.firebasestorage.app',
    );
  }
}
