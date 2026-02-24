import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';

class AuthService {
  final GoTrueClient _auth = SupabaseService.auth;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final response = await _auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': role,
      },
    );

    // The on_auth_user_created trigger auto-creates the profiles row.
    // We only need to create the role-specific profile if the user
    // has an active session (email confirmation might be off).
    if (response.session != null && response.user != null) {
      try {
        final now = DateTime.now().toIso8601String();
        if (role == 'student') {
          await SupabaseService.client.from('student_profiles').upsert({
            'user_id': response.user!.id,
            'full_name': fullName,
            'created_at': now,
            'updated_at': now,
          }, onConflict: 'user_id');
        } else {
          await SupabaseService.client.from('company_profiles').upsert({
            'user_id': response.user!.id,
            'company_name': fullName,
            'created_at': now,
            'updated_at': now,
          }, onConflict: 'user_id');
        }
      } catch (e) {
        // Profile creation is non-critical here; can be done later
        debugPrint('Profile creation deferred: $e');
      }
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.resetPasswordForEmail(email);
  }

  String? getUserRole() {
    return currentUser?.userMetadata?['role'] as String?;
  }

  String? getUserName() {
    return currentUser?.userMetadata?['full_name'] as String?;
  }
}
