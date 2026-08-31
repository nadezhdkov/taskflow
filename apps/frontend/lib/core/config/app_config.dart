class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const excalidrawUrl = String.fromEnvironment(
    'EXCALIDRAW_URL',
    defaultValue: 'http://localhost:5001',
  );
}
