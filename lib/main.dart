import 'package:duo/main_dev.dart' as dev;

/// Default entry point. Delegates to the development flavor so a plain
/// `flutter run` works. Store builds must use `lib/main_prod.dart`.
Future<void> main() => dev.main();
