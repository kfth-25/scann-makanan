/// Template konfigurasi API — SALIN file ini jadi `api_config.dart`
/// lalu isi nilai sebenarnya. File `api_config.dart` di-gitignore
/// supaya API key tidak pernah ikut ter-push ke GitHub.
///
/// cp lib/config/api_config.example.dart lib/config/api_config.dart
library;

class ApiConfig {
  ApiConfig._();

  // Endpoint OpenAI-compatible (pakai IP komputer, localhost tidak bisa dari HP)
  static const String apiUrl = 'http://IP_KOMPUTER:20128/v1/chat/completions';
  static const String model = 'ag/gemini-3.8-flash-high';
  static const String apiKey = 'ISI_API_KEY_DI_SINI';
}
