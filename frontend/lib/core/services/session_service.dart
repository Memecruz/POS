import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static Future<void> save({
    required String token,
    required int userId,
    required String name,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setInt('user_id', userId);
    await prefs.setString('user_name', name);
    await prefs.setString('user_role', role);
  }

  static Future<Map<String, dynamic>?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return null;
    return {
      'token'  : token,
      'user_id': prefs.getInt('user_id'),
      'name'   : prefs.getString('user_name'),
      'role'   : prefs.getString('user_role'),
    };
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}