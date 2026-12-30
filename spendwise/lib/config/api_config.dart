/// Where the backend runs.
/// Default: the app backend on this computer (port 5001).
/// Override when building: flutter run -d chrome --dart-define=API_URL=https://your-server.com
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:5001',
  );
}
