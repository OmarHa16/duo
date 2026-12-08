import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keys of an ARB file that hold messages (not `@` metadata).
Set<String> _messageKeys(String locale) {
  final raw = File('lib/core/localization/arb/app_$locale.arb')
      .readAsStringSync();
  final map = jsonDecode(raw.replaceFirst('﻿', '')) as Map<String, Object?>;
  return map.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('every ARB file has every message key of the English template', () {
    final english = _messageKeys('en');
    for (final locale in ['es', 'fr', 'hi', 'zh', 'ar']) {
      final missing = english.difference(_messageKeys(locale));
      expect(missing, isEmpty, reason: 'app_$locale.arb is missing keys');
    }
  });
}
