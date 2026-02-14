// lib/core/preload/preload_config.dart

/// Configuration for app preload behavior
class PreloadConfig {
  /// Whether to show debug logs during preload
  static const bool enableDebugLogs = true;

  /// Timeout for critical service initialization
  static const Duration initializationTimeout = Duration(seconds: 30);

  /// Whether to retry failed initialization
  static const bool retryOnFailure = true;

  /// Number of retry attempts
  static const int maxRetryAttempts = 3;

  /// Delay between retry attempts
  static const Duration retryDelay = Duration(seconds: 2);

  /// Services that are critical for app startup
  /// If any of these fail, the app should not proceed
  static const List<String> criticalServices = [
    'SharedPreferences',
    'DioClient',
  ];

  /// Services that are optional
  /// The app can still run if these fail
  static const List<String> optionalServices = [
    // 'Firebase',
    // 'Analytics',
    // 'Notifications',
  ];
}
