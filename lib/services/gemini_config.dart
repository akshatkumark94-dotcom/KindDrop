/// Settings for the Gemini API.
///
/// The key is supplied at build time:
/// `flutter run --dart-define-from-file=.env`
class GeminiConfig {
  static const String apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String model = 'gemini-1.5-flash';

  static bool get isConfigured => apiKey.isNotEmpty;
}
