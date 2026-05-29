import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageHelper {
  static const String _usersKey = 'spectre_users';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _hasSelectedLanguageKey = 'has_selected_language';
  static const String _isLoggedInKey = 'is_logged_in';

  static Future<List<User>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return [];
    final List<dynamic> decoded = json.decode(usersJson);
    return decoded.map((e) => User.fromJson(e)).toList();
  }

  static Future<void> saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(users.map((e) => e.toJson()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
    if (!isLoggedIn) return null;
    final userId = prefs.getString(_currentUserIdKey);
    if (userId == null) return null;
    final users = await getUsers();
    try {
      return users.firstWhere((u) => u.id == userId);
    } catch (e) {
      return null;
    }
  }

  static Future<void> setCurrentUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, user.id);
    await prefs.setBool(_isLoggedInKey, true);
    final users = await getUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      users[index] = user;
    } else {
      users.add(user);
    }
    await saveUsers(users);
  }

  static Future<void> updateUser(User user) async {
    final users = await getUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      users[index] = user;
      await saveUsers(users);
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  static Future<bool> isUserExists(String email, String username) async {
    final users = await getUsers();
    return users.any((u) => u.email == email || u.username == username);
  }

  static Future<User?> login(String username, String password) async {
    final users = await getUsers();
    try {
      return users.firstWhere((u) => u.username == username && u.password == password);
    } catch (e) {
      return null;
    }
  }

  static Future<void> setHasSelectedLanguage(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSelectedLanguageKey, value);
  }

  static Future<bool> hasSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSelectedLanguageKey) ?? false;
  }
}