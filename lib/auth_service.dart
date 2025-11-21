import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // sign up
  Future<bool> signUp(String email, String password) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      return response.user != null;
    } catch (e) {
      print('Sign up error: $e');
      return false;
    }
  }

  // sign in
  Future<bool> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.user != null;
    } catch (e) {
      print('Sign In error: $e');
      return false;
    }
  }

  // sign out
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // get current user
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }
}
