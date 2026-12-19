import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Defensive Firebase bootstrap.
///
/// ReCart Mart must always open for the demo, even before Nour finishes
/// creating the Firebase project / running `flutterfire configure`.
/// So initialisation failures are caught and the app continues in
/// local demo mode (shared_preferences + built-in catalogue).
class FirebaseService {
  static bool _available = false;
  static String? _lastError;

  static bool get isAvailable => _available;

  /// Human-readable mode shown in Account / docs.
  static String get modeLabel =>
      _available ? 'Firebase / Firestore (online)' : 'Local demo mode';

  static String? get lastError => _lastError;

  /// Test hook: force demo mode without touching platform channels.
  @visibleForTesting
  static void debugSetAvailable(bool value) => _available = value;

  static Future<bool> initialize() async {
    if (_available) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      if (kIsWeb) {
        // Keep the user signed in across browser restarts: log in
        // once, then Splash goes straight into the app.
        try {
          await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
        } catch (_) {}
      }
      _available = true;
      _lastError = null;
    } catch (error) {
      // Not configured yet (placeholder firebase_options.dart), missing
      // google-services.json / GoogleService-Info.plist, or no network
      // plugin on this platform: fall back instead of crashing.
      _available = false;
      _lastError = error.toString();
      debugPrint(
        'Firebase not configured, running in local demo mode. '
        'See docs/FIREBASE_SETUP.md. ($error)',
      );
    }
    return _available;
  }
}
