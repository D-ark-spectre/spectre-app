import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/storage_helper.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;

  Future<bool> register(String email, String username, String password, String repeatPassword) async {
    if (password != repeatPassword) return false;
    if (email.isEmpty || username.isEmpty || password.length < 4) return false;
    
    final exists = await StorageHelper.isUserExists(email, username);
    if (exists) return false;

    _currentUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      username: username,
      password: password,
    );
    await StorageHelper.setCurrentUser(_currentUser!);
    notifyListeners();
    return true;
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    
    final user = await StorageHelper.login(username, password);
    if (user != null) {
      _currentUser = user;
      await StorageHelper.setCurrentUser(user);
      _isLoading = false;
      notifyListeners();
      return true;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await StorageHelper.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateUser(User user) async {
    _currentUser = user;
    await StorageHelper.updateUser(user);
    notifyListeners();
  }

  Future<void> refreshUser() async {
    _currentUser = await StorageHelper.getCurrentUser();
    notifyListeners();
  }
}