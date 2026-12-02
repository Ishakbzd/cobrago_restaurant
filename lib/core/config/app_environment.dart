class AppEnvironment {
  AppEnvironment({
    required this.name,
    required this.apiBaseUrl,
  }) : assert(name != '', 'Environment name must not be empty.'),
       assert(apiBaseUrl != '', 'API base URL must not be empty.') {
    if (!apiBaseUrl.startsWith('https://')) {
      throw ArgumentError('API base URL must use HTTPS.');
    }
  }

  factory AppEnvironment.fromDartDefines() {
    const name = String.fromEnvironment(nameKey, defaultValue: 'dev');
    const apiBaseUrl = String.fromEnvironment(
      apiBaseUrlKey,
      defaultValue: 'https://localhost/api/v1/restaurant',
    );
    return AppEnvironment(name: name, apiBaseUrl: apiBaseUrl);
  }

  static const String nameKey = 'APP_ENV';
  static const String apiBaseUrlKey = 'API_BASE_URL';

  final String name;
  final String apiBaseUrl;
}
