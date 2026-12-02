import 'package:duo/bootstrap.dart';
import 'package:duo/core/config/app_config.dart';

/// Production (store) entry point. Run with:
/// `flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=.env.json`
Future<void> main() => bootstrap(const AppConfig(flavor: Flavor.prod));
