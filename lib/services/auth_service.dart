import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_service.dart';
import 'firestore_service.dart';

/// The two account types in ReCart Mart.
///
/// A customer shops; a seller additionally gets the Seller Dashboard
/// (store, listings, add product). The role is chosen at registration,
/// confirmed at login, stored in Firestore `users/{uid}.role` when
/// online and in the local session otherwise. Accounts created before
/// roles existed have no stored role and default to [customer]; they
/// can upgrade from Account with "Become a Seller".
enum UserRole {
  customer,
  seller;

  String get value => name;

  String get label => this == UserRole.seller ? 'Seller' : 'Customer';

  static UserRole fromValue(Object? value) =>
      value == 'seller' ? UserRole.seller : UserRole.customer;
}

/// Authentication: Firebase Auth when Firebase is configured, otherwise
/// a clearly-local demo account stored on the device so the graduation
/// demo never blocks on setup. The password is never stored by the app.
///
/// Persistent session: logging in once is enough. Firebase Auth keeps
/// its own session (web persistence is set to LOCAL in
/// [FirebaseService.initialize]) and the local fallback session lives
/// in shared_preferences, so after Splash the app goes straight to
/// Home / Seller Dashboard until the user explicitly logs out.
class AuthService {
  static const String _emailKey = 'auth_email';
  static const String _nameKey = 'auth_name';
  static const String _roleKey = 'auth_role';
  static const String _storeNameKey = 'auth_store_name';
  static const String _uidKey = 'auth_uid';
  // Account profile survives logout (unlike the session above) so a
  // local demo login can still check Customer vs Seller type.
  static const String _accountEmailKey = 'account_email';
  static const String _accountNameKey = 'account_name';
  static const String _accountRoleKey = 'account_role';
  static const String _accountStoreKey = 'account_store_name';

  static String? currentUser;
  static String? currentUserName;
  static String? currentUserId;
  static UserRole currentRole = UserRole.customer;
  static String? currentStoreName;

  /// Lets Account / AppShell rebuild when the role changes.
  static final ValueNotifier<UserRole> roleNotifier = ValueNotifier<UserRole>(
    UserRole.customer,
  );

  static bool get isFirebaseMode => FirebaseService.isAvailable;
  static bool get isSignedIn => currentUser != null;
  static bool get isSeller => isSignedIn && currentRole == UserRole.seller;

  static String get storeName {
    final store = currentStoreName?.trim();
    if (store != null && store.isNotEmpty) return store;
    return displayName;
  }

  static void _setRole(UserRole role) {
    currentRole = role;
    roleNotifier.value = role;
  }

  /// Restore the previous session, if any. Called at startup and again
  /// from Splash so a returning user never sees Login again.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    if (FirebaseService.isAvailable) {
      User? user;
      try {
        // authStateChanges waits for web persistence to restore the
        // session; currentUser alone can still be null on first frame.
        user = await FirebaseAuth.instance.authStateChanges().first.timeout(
          const Duration(seconds: 4),
        );
      } catch (_) {
        user = FirebaseAuth.instance.currentUser;
      }
      if (user != null) {
        currentUser = user.email;
        currentUserName = user.displayName;
        currentUserId = user.uid;
        // Local copy first (instant, works offline), then Firestore
        // profile wins when it answers.
        _restoreLocalProfile(prefs, expectedUid: user.uid);
        final profile = await FirestoreService.fetchUserProfile(
          user.uid,
        ).timeout(const Duration(seconds: 4), onTimeout: () => null);
        if (profile != null) {
          _setRole(UserRole.fromValue(profile['role']));
          currentStoreName = profile['storeName'] as String?;
          final name = profile['name'] as String?;
          if (name != null && name.isNotEmpty) currentUserName = name;
        }
        await _saveLocalSession();
        return;
      }
      // Firebase is online but nobody is signed in: any stale local
      // copy must not resurrect a logged-out session.
      await _clearSession(prefs);
      return;
    }

    currentUser = prefs.getString(_emailKey);
    currentUserName = prefs.getString(_nameKey);
    currentUserId =
        currentUser == null ? null : (prefs.getString(_uidKey) ?? 'local-demo');
    _setRole(UserRole.fromValue(prefs.getString(_roleKey)));
    currentStoreName = prefs.getString(_storeNameKey);
  }

  static void _restoreLocalProfile(
    SharedPreferences prefs, {
    required String expectedUid,
  }) {
    if (prefs.getString(_uidKey) != expectedUid) {
      _setRole(UserRole.customer);
      currentStoreName = null;
      return;
    }
    _setRole(UserRole.fromValue(prefs.getString(_roleKey)));
    currentStoreName = prefs.getString(_storeNameKey);
    currentUserName ??= prefs.getString(_nameKey);
  }

  /// Returns null on success, or a friendly error message.
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.customer,
    String? storeName,
  }) async {
    final cleanStore =
        role == UserRole.seller
            ? ((storeName?.trim().isNotEmpty ?? false)
                ? storeName!.trim()
                : name)
            : null;
    if (FirebaseService.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);
        await credential.user?.updateDisplayName(name);
        currentUser = email;
        currentUserName = name;
        currentUserId = credential.user?.uid;
        _setRole(role);
        currentStoreName = cleanStore;
        if (currentUserId != null) {
          await FirestoreService.saveUserProfile(
            uid: currentUserId!,
            name: name,
            email: email,
            role: role.value,
            storeName: cleanStore,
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
    _setRole(role);
    currentStoreName = cleanStore;
    await _saveLocalSession();
    return null;
  }

  /// Returns null on success, or a friendly error message.
  ///
  /// [role] is the account type picked on the login screen. It must
  /// match the account's stored role; a mismatch signs the user back
  /// out and tells them which type to choose instead of silently
  /// opening the wrong experience.
  static Future<String?> login({
    required String email,
    required String password,
    UserRole role = UserRole.customer,
  }) async {
    if (FirebaseService.isAvailable) {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);
        final user = credential.user;
        currentUser = user?.email ?? email;
        currentUserName = user?.displayName;
        currentUserId = user?.uid;

        final profile =
            currentUserId == null
                ? null
                : await FirestoreService.fetchUserProfile(
                  currentUserId!,
                ).timeout(const Duration(seconds: 4), onTimeout: () => null);
        // No stored role = account from before roles existed = customer.
        final storedRole = UserRole.fromValue(profile?['role']);
        if (storedRole != role) {
          await FirebaseAuth.instance.signOut();
          final prefs = await SharedPreferences.getInstance();
          await _clearSession(prefs);
          return 'This account is registered as a ${storedRole.label}. '
              'Please choose ${storedRole.label} above and log in again.';
        }
        _setRole(storedRole);
        currentStoreName = profile?['storeName'] as String?;
        final name = profile?['name'] as String?;
        if (name != null && name.isNotEmpty) currentUserName = name;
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
    // Local demo: if this device already has an account for the same
    // email, its stored role must match the picked type.
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_accountEmailKey);
    final savedRole = prefs.getString(_accountRoleKey);
    if (savedEmail == email && savedRole != null) {
      final storedRole = UserRole.fromValue(savedRole);
      if (storedRole != role) {
        return 'This account is registered as a ${storedRole.label}. '
            'Please choose ${storedRole.label} above and log in again.';
      }
      currentUserName = prefs.getString(_accountNameKey);
      currentStoreName = prefs.getString(_accountStoreKey);
    } else {
      currentStoreName =
          role == UserRole.seller ? email.split('@').first : null;
    }
    currentUser = email;
    currentUserId = 'local-demo';
    _setRole(role);
    await _saveLocalSession();
    return null;
  }

  /// Switch the signed-in account between Customer and Seller
  /// (Account > Become a Seller / Switch to Customer). Persisted to
  /// Firestore when online and to the local session always.
  static Future<void> switchRole(UserRole role, {String? storeName}) async {
    _setRole(role);
    if (role == UserRole.seller) {
      final clean = storeName?.trim();
      currentStoreName =
          (clean != null && clean.isNotEmpty) ? clean : storeNameFallback;
    }
    await _saveLocalSession();
    if (FirebaseService.isAvailable && currentUserId != null) {
      await FirestoreService.saveUserProfile(
        uid: currentUserId!,
        name: currentUserName ?? displayName,
        email: currentUser ?? '',
        role: role.value,
        storeName: currentStoreName,
      );
    }
  }

  static String get storeNameFallback {
    final store = currentStoreName?.trim();
    if (store != null && store.isNotEmpty) return store;
    return displayName;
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
    final prefs = await SharedPreferences.getInstance();
    await _clearSession(prefs);
  }

  static Future<void> _clearSession(SharedPreferences prefs) async {
    currentUser = null;
    currentUserName = null;
    currentUserId = null;
    currentStoreName = null;
    _setRole(UserRole.customer);
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_storeNameKey);
    await prefs.remove(_uidKey);
  }

  static Future<void> _saveLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (currentUser != null) await prefs.setString(_emailKey, currentUser!);
    if (currentUserName != null) {
      await prefs.setString(_nameKey, currentUserName!);
    }
    if (currentUserId != null) await prefs.setString(_uidKey, currentUserId!);
    await prefs.setString(_roleKey, currentRole.value);
    final store = currentStoreName?.trim();
    if (store != null && store.isNotEmpty) {
      await prefs.setString(_storeNameKey, store);
    } else {
      await prefs.remove(_storeNameKey);
    }
    if (currentUser != null) {
      await prefs.setString(_accountEmailKey, currentUser!);
      await prefs.setString(_accountRoleKey, currentRole.value);
      if (currentUserName != null) {
        await prefs.setString(_accountNameKey, currentUserName!);
      }
      if (store != null && store.isNotEmpty) {
        await prefs.setString(_accountStoreKey, store);
      } else {
        await prefs.remove(_accountStoreKey);
      }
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
