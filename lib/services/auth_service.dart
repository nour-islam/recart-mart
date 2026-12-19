class AuthService {
  static String? currentUser;
  static String? currentUserName;

  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    currentUser = email;
    currentUserName = name;
    return true;
  }

  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    if (email.isNotEmpty && password.isNotEmpty) {
      currentUser = email;
      return true;
    }

    return false;
  }

  static void logout() {
    currentUser = null;
    currentUserName = null;
  }

  /// Name shown on the Account screen: the registered name if we have
  /// it, otherwise the part of the email before '@', otherwise Guest.
  static String get displayName {
    final name = currentUserName?.trim();
    if (name != null && name.isNotEmpty) return name;

    final email = currentUser?.trim();
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }

    return 'Guest';
  }
}
