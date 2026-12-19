import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_service.dart';
import 'firestore_service.dart';

/// Authentication: Firebase Auth when Firebase is configured, otherwise
/// a clearly-local demo account stored on the device so the graduation
/// demo never blocks on setup. The demo password is never stored.
class AuthService {
  static const String _emailKey = 'auth_email';
  static const String _nameKey = 'auth_name';

  static String? currentUser;
  static String? currentUserName;
  static String? currentUserId;

  static bool get isFirebaseMode => FirebaseService.isAvailable;
  static bool get isSignedIn => currentUser != null;

  static Future<void> load() async {
    if (FirebaseService.isAvailable) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        currentUser = user.email;
        currentUserName = user.displayName;
        currentUserId = user.uid;
        return;
      }
    }
    final prefs = await SharedPreferences.getInstance();
    currentUser = prefs.getString(_emailKey);
    currentUserName = prefs.getString(_nameKey);
    currentUserId = currentUser == null ? null : 'local-demo';
  }

  /// Returns null on success, or a friendly error message.
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (FirebaseService.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        await credential.user?.updateDisplayName(name);
        currentUser = email;
        currentUserName = name;
        currentUserId = credential.user?.uid;
        if (currentUserId != null) {
          await FirestoreService.saveUserProfile(
            uid: currentUserId!,
            name: name,
            email: email,
          );
        }
        await _saveLocalSession();
        return null;
      } on FirebaseAuthException catch (error) {
        return _friendly(error);
      } catch (_) {
        return 'Registration failed. Check your connection and try again.';
      }
    }
    currentUser = email;
    currentUserName = name;
    currentUserId = 'local-demo';
    await _saveLocalSession();
    return null;
  }

  /// Returns null on success, or a friendly error message.
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (FirebaseService.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        currentUser = credential.user?.email ?? email;
        currentUserName = credential.user?.displayName;
        currentUserId = credential.user?.uid;
        await _saveLocalSession();
        return null;
      } on FirebaseAuthException catch (error) {
        return _friendly(error);
      } catch (_) {
        return 'Login failed. Check your connection and try again.';
      }
    }
    if (email.isEmpty || password.isEmpty) {
      return 'Please enter your email and password.';
    }
    currentUser = email;
    currentUserId = 'local-demo';
    await _saveLocalSession();
    return null;
  }

  static Future<String> sendPasswordReset(String email) async {
    if (!FirebaseService.isAvailable) {
      return 'Password reset needs Firebase. The app is in local demo '
          'mode right now (see docs/FIREBASE_SETUP.md), so just log in '
          'with any password of 6+ characters for the demo.';
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return 'Password reset link sent to $email. Check your inbox.';
    } on FirebaseAuthException catch (error) {
      return _friendly(error);
    } catch (_) {
      return 'Could not send the reset email. Try again.';
    }
  }

  static Future<void> logout() async {
    if (FirebaseService.isAvailable) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    currentUser = null;
    currentUserName = null;
    currentUserId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
  }

  static Future<void> _saveLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (currentUser != null) await prefs.setString(_emailKey, currentUser!);
    if (currentUserName != null) {
      await prefs.setString(_nameKey, currentUserName!);
    }
  }

  static String _friendly(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email already has an account. Try logging in.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a little and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and retry.';
      case 'operation-not-allowed':
        return 'Email/password login is not enabled in Firebase yet. '
            'Enable it in Firebase Console > Authentication.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  static String get displayName {
    final name = currentUserName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = currentUser?.trim();
    if (email != null && email.isNotEmpty) return email.split('@').first;
    return 'Guest';
  }
}
