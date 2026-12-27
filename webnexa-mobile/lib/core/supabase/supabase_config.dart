import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration
class SupaConfig {
  static const String projectUrl = 'https://ebbxvguziftrpmreiqnu.supabase.co';
  static const String publishableKey = 'sb_publishable_Ugd8NDilsMBtAE_Qxu4ZQA_FjmpE-kJ';

  /// Storage bucket for business images
  static const String imagesBucket = 'business-images';

  /// Get organization slug from storage path
  static String getPublicImageUrl(String bucket, String path) {
    return '$projectUrl/storage/v1/object/public/$bucket/$path';
  }
}

/// Initialize Supabase flutter on app startup
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: SupaConfig.projectUrl,
    publishableKey: SupaConfig.publishableKey,
  );
}

/// Get the Supabase client instance
SupabaseClient get supa => Supabase.instance.client;