// Placeholder replaced by `flutterfire configure`.
//
// Do NOT put invented Firebase values here. Follow docs/FIREBASE_SETUP.md:
// create the Firebase project, then run `flutterfire configure` from the
// project root. The FlutterFire CLI overwrites this file with the real
// DefaultFirebaseOptions for Nour's project. Until then, this getter
// throws and FirebaseService falls back to local demo mode, so the app
// still runs for the graduation demo.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase is not configured yet. Run flutterfire configure '
        '(see docs/FIREBASE_SETUP.md).',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase is not configured yet. Run flutterfire configure '
          '(see docs/FIREBASE_SETUP.md).',
        );
    }
  }
}
