import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier() : super(SupabaseConfig.client.auth.currentUser) {
    SupabaseConfig.client.auth.onAuthStateChange.listen((data) {
      state = data.session?.user;
    });
  }

  Future<void> signInWithPassword(String email, String password) async {
    final response = await SupabaseConfig.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    state = response.user;
  }

  Future<void> signUpWithPassword(String email, String password) async {
    final response = await SupabaseConfig.client.auth.signUp(
      email: email,
      password: password,
    );
    state = response.user;
  }

  Future<void> sendOtp(String email) async {
    await SupabaseConfig.client.auth.signInWithOtp(email: email);
  }

  Future<void> verifyOtp(String email, String token) async {
    final response = await SupabaseConfig.client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.email,
    );
    state = response.user;
  }

  Future<void> signOut() async {
    await SupabaseConfig.client.auth.signOut();
    state = null;
  }
}
