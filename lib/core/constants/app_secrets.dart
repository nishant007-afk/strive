/// Client configuration supplied at build/run time via `--dart-define`.
///
/// Real values (AI gateway / DB proxy URLs and the app token) are never
/// committed to this public repo. Keep them in a local, gitignored file
/// (see `config/dart_defines.example.json`) and pass it with:
///
///   flutter run --dart-define-from-file=config/dart_defines.local.json
///   flutter build apk --release --dart-define-from-file=config/dart_defines.local.json
///
/// Server-side API keys belong in Cloudflare secrets for the proxy
/// workers (see `proxy/` and `proxy-db/`), never in client code.
class AppSecrets {
  static const String aiUrl = String.fromEnvironment('AI_URL');
  static const String dbUrl = String.fromEnvironment('DB_URL');
  static const String appToken = String.fromEnvironment('APP_TOKEN');
  static const String aiModel = String.fromEnvironment(
    'AI_MODEL',
    defaultValue: 'nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free',
  );
  static const List<String> chatModels = [aiModel];

  /// AI gateway calls carry the signed-in user's JWT (Bearer), so only the
  /// gateway URL gates availability; the legacy app token is no longer used
  /// for AI routes.
  static bool get aiEnabled => aiUrl.isNotEmpty;
}
