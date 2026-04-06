import '../../../core/network/supabase_service.dart';

class AuthRepository {
  Future<void> signInWithEmail(String email, String password) async {
    await SupabaseService.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUp(String email, String password) async {
    await SupabaseService.client.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() async {
    await SupabaseService.client.auth.signOut();
  }

  bool get isAuthenticated => SupabaseService.isAuthenticated;
}
