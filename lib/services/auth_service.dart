import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Keys used in SharedPreferences
  static const _kLoggedIn = 'auth_logged_in';
  static const _kName = 'auth_name';
  static const _kEmail = 'auth_email';
  static const _kPassword = 'auth_password';

  // Check whether a user is considered logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kLoggedIn) ?? false;
  }

  // Create an account (local-only demo). Returns true on success.
  // NOTE: This demo stores the password in plain text for simplicity.
  // Replace with a secure backend / proper hashing for production.
  static Future<bool> createAccount(
      String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName, name);
    await prefs.setString(_kEmail, email);
    await prefs.setString(_kPassword, password);
    // Do not auto-set logged-in here. Keep account created but require
    // the user to sign in explicitly so tests and UX remain clear.
    return true;
  }

  // Local sign-in: checks against saved credentials
  static Future<bool> signIn(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString(_kEmail);
    final storedPassword = prefs.getString(_kPassword);
    if (storedEmail == null || storedPassword == null) return false;
    final ok = (email == storedEmail && password == storedPassword);
    if (ok) await prefs.setBool(_kLoggedIn, true);
    return ok;
  }

  // Sign out
  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, false);
  }

  // Optional: get saved name/email for display
  static Future<String?> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kName);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kEmail);
  }
}
