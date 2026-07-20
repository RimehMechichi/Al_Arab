class AppConfig {
  const AppConfig._();

  // API
  static const String apiBaseUrl = 'https://api.alarab.co.uk';
  static const int apiTimeoutSeconds = 30;

  // Cache
  static const int cacheMaxAgeDays = 7;
  static const int maxCachedArticles = 100;

  // Pagination
  static const int pageSize = 20;
  static const int preloadThreshold = 500;

  // Features
  static const bool enableAnalytics = true;
  static const bool enablePushNotifications = true;
}
