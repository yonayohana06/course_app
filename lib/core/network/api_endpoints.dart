/// Centralized API endpoint constants and network configuration values.
class ApiEndpoints {
  const ApiEndpoints._();

  /// Default API base URL (configurable or injectable per environment)
  static const String defaultBaseUrl = 'https://api.e-learning.example.com/v1';

  /// Connection and receive timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // Common Endpoints
  static const String courses = '/courses';
  static const String lessons = '/lessons';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';
  static const String userProfile = '/user/profile';
}
