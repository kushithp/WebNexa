import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase configuration
class SupaConfig {
  static const String projectUrl = 'https://ebbxvguziftrpmreiqnu.supabase.co';
  static const String publishableKey = 'sb_publishable_Ugd8NDilsMBtAE_Qxu4ZQA_FjmpE-kJ';
  static const String supabaseUrl = 'postgres:kushith%40123@db.ebbxvguziftrpmreiqnu.supabase.co:5432/postgres';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImViYnh2Z3V6aWZ0cnBtcmVpcW51Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTgwMzY2NjgsImV4cCI6MjExMzYxMjY2OH0.wtDH3x1DGiKKnaahvlSnR_DuqgSC6WKxVYC4uHnVBIw';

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