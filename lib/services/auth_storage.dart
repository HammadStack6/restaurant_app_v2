import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

// Simple static wrapper around SharedPreferences
// Keeps token + basic user info across app restarts
class AuthStorage {
  static const _keyToken = 'auth_token';
  static const _keyId    = 'user_id';
  static const _keyName  = 'user_name';
  static const _keyEmail = 'user_email';
  static const _keyRole  = 'user_role';

  static Future<void> save({
    required String token,
    required User user,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setInt(_keyId, user.id);
    await prefs.setString(_keyName, user.name);
    await prefs.setString(_keyEmail, user.email);
    await prefs.setString(_keyRole, user.role);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_keyId);
    if (id == null) return null;
    return User(
      id: id,
      name: prefs.getString(_keyName) ?? '',
      email: prefs.getString(_keyEmail) ?? '',
      role: prefs.getString(_keyRole) ?? 'user',
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
