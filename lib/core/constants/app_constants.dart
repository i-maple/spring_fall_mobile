/// Application-wide constants.
///
/// This class contains all the constant values used throughout the application,
/// including API endpoints, cache keys, timeouts, and configuration values.
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  /// API Configuration
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.springfall.com/v1/',
  );

  /// Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Network Timeouts (in seconds)
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
  static const int sendTimeout = 30;

  /// Cache Configuration
  static const int defaultCacheMaxAge = 24; // hours
  static const int userDataCacheMaxAge = 12; // hours
  static const int authTokenCacheMaxAge = 1; // hours

  /// Cache Keys
  static const String userDataCacheKey = 'user_data';
  static const String authTokenCacheKey = 'auth_token';
  static const String refreshTokenCacheKey = 'refresh_token';
  static const String lastSyncCacheKey = 'last_sync';

  /// Shared Preferences Keys
  static const String isFirstLaunchKey = 'is_first_launch';
  static const String themePreferenceKey = 'theme_preference';
  static const String languagePreferenceKey = 'language_preference';

  /// Error Messages
  static const String networkErrorMessage =
      'Please check your internet connection';
  static const String serverErrorMessage =
      'Server error occurred. Please try again later';
  static const String cacheErrorMessage = 'Failed to access local data';
  static const String validationErrorMessage =
      'Please check your input and try again';
  static const String authErrorMessage = 'Authentication failed';
  static const String notFoundErrorMessage = 'Requested data not found';

  /// Validation Rules
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 64;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;

  /// Animation Durations (in milliseconds)
  static const int shortAnimationDuration = 300;
  static const int mediumAnimationDuration = 500;
  static const int longAnimationDuration = 1000;

  /// Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  /// File Upload
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'gif'];
  static const List<String> allowedDocumentFormats = [
    'pdf',
    'doc',
    'docx',
    'txt',
  ];

  /// Feature Flags
  static const bool enableOfflineMode = true;
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enableDebugMode = bool.fromEnvironment(
    'DEBUG_MODE',
    defaultValue: false,
  );

  /// App Information
  static const String appName = 'SpringFall Mobile';
  static const String appVersion = '1.0.0';
  static const String supportEmail = 'support@springfall.com';
  static const String privacyPolicyUrl = 'https://springfall.com/privacy';
  static const String termsOfServiceUrl = 'https://springfall.com/terms';

  /// Database
  static const String databaseName = 'springfall_local.db';
  static const int databaseVersion = 1;

  /// Sync Configuration
  static const int syncIntervalMinutes = 15;
  static const int maxRetryAttempts = 3;
  static const int retryDelaySeconds = 2;
}
