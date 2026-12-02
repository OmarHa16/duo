import 'package:duo/bootstrap.dart';
import 'package:duo/core/config/app_config.dart';

/// Development entry point. Run with:
/// `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=.env.json`
Future<void> main() => bootstrap(const AppConfig(flavor: Flavor.dev));
