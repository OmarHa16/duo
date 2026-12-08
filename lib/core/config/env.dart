/// Reads non-secret build configuration passed with `--dart-define-from-file`.
///
/// Values come from the JSON file you pass when running the app, for example:
/// `flutter run --dart-define-from-file=.env.json`
/// Never hardcode keys in Dart source. See `.env.example` and the README.
String envString(String name, {String fallback = ''}) {
  final value = String.fromEnvironment(name);
  return value.isEmpty ? fallback : value;
}

/// Backend region used by Cloud Functions and Firestore (set in `.env.json`).
String get backendRegion =>
    envString('DUO_BACKEND_REGION', fallback: 'us-central1');

/// Web OAuth client ID from `google-services.json` (client_type 3). Google
/// sign-in on Android needs it. Empty until Google sign-in is enabled.
String get googleServerClientId => envString('GOOGLE_SERVER_CLIENT_ID');
