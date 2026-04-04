import 'package:supabase_flutter/supabase_flutter.dart';

/// Central access point for Supabase services.
class SupabaseClientHelper {
  SupabaseClientHelper._();

  static SupabaseClient get client => Supabase.instance.client;

  static GoTrueClient get auth => client.auth;

  static SupabaseQueryBuilder table(String name) => client.from(name);

  static SupabaseStorageClient get storage => client.storage;

  static FunctionsClient get functions => client.functions;

  /// Current authenticated user, or null.
  static User? get currentUser => auth.currentUser;

  /// Current session, or null.
  static Session? get currentSession => auth.currentSession;

  /// Whether the user is currently logged in.
  static bool get isAuthenticated => currentUser != null;
}
