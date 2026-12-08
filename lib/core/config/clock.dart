import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current time. Overridden in tests to pin times of day and pairing expiry.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
