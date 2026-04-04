import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_client.dart';

/// Streams auth state changes (login, logout, token refresh).
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseClientHelper.auth.onAuthStateChange;
});

/// Sign up with email and password.
Future<AuthResponse> signUp({
  required String email,
  required String password,
  String? username,
}) async {
  final response = await SupabaseClientHelper.auth.signUp(
    email: email,
    password: password,
    data: username != null ? {'username': username} : null,
  );
  return response;
}

/// Sign in with email and password.
Future<AuthResponse> signIn({
  required String email,
  required String password,
}) async {
  final response = await SupabaseClientHelper.auth.signInWithPassword(
    email: email,
    password: password,
  );
  return response;
}

/// Sign out.
Future<void> signOut() async {
  await SupabaseClientHelper.auth.signOut();
}
