/// Application Configuration for LEARN ENGLISH
class AppConfig {
  static const String appName = 'LEARN ENGLISH';
  static const String appTagline = 'Learn. Practice. Improve.';
  static const String appVersion = '1.0.0';

  // Supabase Configuration
  // Provide your project credentials here or pass via --dart-define
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://placeholder-project.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'placeholder-anon-key',
  );

  /// Helper to check if credentials are still placeholder
  static bool get isConfigured =>
      supabaseUrl != 'https://placeholder-project.supabase.co' &&
      supabaseAnonKey != 'placeholder-anon-key' &&
      supabaseUrl.isNotEmpty;
}
