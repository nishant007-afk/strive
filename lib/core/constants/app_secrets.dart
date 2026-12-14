/// Public placeholder secrets.
///
/// Real values (AI gateway / DB proxy URLs and the app token) are
/// intentionally NOT committed to this public repo. Fill them in locally
/// when running the app, and do not commit that change. Server-side keys
/// belong in Cloudflare secrets for the proxy workers (see `proxy/` and
/// `proxy-db/`), never in client code.
class AppSecrets {
  static const String aiModel = 'nvidia/nemotron-nano-12b-v2-vl:free';
  static const List<String> chatModels = [aiModel];

  static String get aiUrl => '';
  static String get dbUrl => '';
  static String get appToken => '';
  static bool get aiEnabled => false;
}
