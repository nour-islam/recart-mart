class AuthService {
  static String? currentUser;

  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {

    currentUser = email;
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
}