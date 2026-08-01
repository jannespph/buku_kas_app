import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Key untuk menyimpan status login di SharedPreferences
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUsername = 'username';

  // Menyimpan status bahwa pengguna berhasil login
  static Future<void> login(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUsername, username);
  }

  // Mengecek apakah pengguna sedang login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Mengambil nama pengguna yang sedang aktif
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  // Menghapus sesi login (Logout)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUsername);
    // Atau jika ingin menghapus seluruh data SharedPreferences:
    // await prefs.clear();
  }
}