/// Compile-time configuration.
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );
  static const env = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
}
