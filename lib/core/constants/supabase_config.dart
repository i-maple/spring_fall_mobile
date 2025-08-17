/// Configuration class for Supabase credentials and settings
class SupabaseConfig {
  /// Supabase project URL from environment variables
  /// Set using: --dart-define=SUPABASE_URL=your_url
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'YOUR_SUPABASE_PROJECT_URL',
  );

  /// Supabase anonymous key from environment variables
  /// Set using: --dart-define=SUPABASE_ANON_KEY=your_key
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'YOUR_SUPABASE_ANON_KEY',
  );

  /// Validates that the required environment variables are set
  static bool get isConfigured =>
      supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL' &&
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY';

  // To use with actual Supabase project credentials:
  // 1. Set environment variables when running:
  //    flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
  // 2. Or create launch configurations in your IDE with these variables
  // 3. You can find them in your Supabase Dashboard > Settings > API
}
