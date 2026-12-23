import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration - Updated with provided credentials
class SupaConfig {
  // Public anon key - safe to commit to source control
  static const String projectUrl =
      'https://ebbxvguziftrpmreiqnu.supabase.co';
  static const String anonKey =
      'sb_publishable_Ugd8NDilsMBtAE_Qxu4ZQA_FjmpE-kJ';

  // Service role key - NEVER commit to client apps!
  // Use only in server-side functions or environment variables
  // static const String serviceRoleKey = 'your-service-role-key';
}

/// Initialize Supabase flutter on app startup
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: SupaConfig.projectUrl,
    anonKey: SupaConfig.anonKey,
  );
}

/// Get the Supabase client instance
SupabaseClient get supa => Supabase.instance.client;