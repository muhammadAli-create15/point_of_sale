class ApiConfig {
  static const String baseUrl = 'http://localhost:8000';
  static const String apiVersion = 'v1';

  static String get apiBaseUrl => '$baseUrl/api/$apiVersion';

  // Update this to your actual server URL
  static const String productionUrl = 'https://your-domain.com';

  static String get currentBaseUrl {
    // You can switch between development and production
    return baseUrl; // or productionUrl for production
  }
}
