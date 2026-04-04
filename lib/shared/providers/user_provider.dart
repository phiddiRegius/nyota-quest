import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/supabase_client.dart';
import '../models/app_user.dart';

/// Mock user for dev/testing mode.
final _mockUser = AppUser.fromJson({
  'id': 'dev-user-001',
  'username': 'NyotaDev',
  'xp': 420,
  'stardust': 1250,
  'nova_coins': 50,
  'rank_index': 1,
  'tier': 4,
  'prestige_stars': 0,
  'active_title': 'Early Explorer',
  'avatar_config': {},
  'created_at': '2026-04-04T00:00:00Z',
});

/// Provides the current user's profile, fetched from Supabase.
/// In dev mode, returns a mock user with sample data.
final userProvider = FutureProvider<AppUser?>((ref) async {
  if (AppConstants.devMode) return _mockUser;

  final authUser = SupabaseClientHelper.currentUser;
  if (authUser == null) return null;

  final response = await SupabaseClientHelper.table('users')
      .select()
      .eq('id', authUser.id)
      .maybeSingle();

  if (response == null) {
    // First login — create user profile
    final newUser = {
      'id': authUser.id,
      'username': authUser.userMetadata?['username'],
      'xp': 0,
      'stardust': 0,
      'nova_coins': 0,
      'rank_index': 0,
      'tier': 1,
      'prestige_stars': 0,
    };
    await SupabaseClientHelper.table('users').insert(newUser);
    return AppUser.fromJson({...newUser, 'created_at': DateTime.now().toIso8601String()});
  }

  return AppUser.fromJson(response);
});

/// Force-refresh user data (call after quest completion, item acquisition, etc.)
final userRefreshProvider = Provider<void Function()>((ref) {
  return () => ref.invalidate(userProvider);
});
