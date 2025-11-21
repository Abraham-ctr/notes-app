import 'package:flutter/material.dart';
import 'package:notes_app/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;

  User? get user => _user;
  bool get isLoggedIn => _user != null;

  Future<bool> signIn(String email, String password) async {
    bool success = await _authService.signIn(email, password);
    if (success) {
      _user = _authService.getCurrentUser();
      notifyListeners();
    }
    return success;
  }

  Future<bool> signUp(String email, String password) async {
    bool success = await _authService.signUp(email, password);
    if (success) {
      _user = _authService.getCurrentUser();
      notifyListeners();
    }
    return success;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }
}
