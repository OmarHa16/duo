import 'dart:typed_data';

import 'package:duo/features/settings/application/profile_photo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('profile photo storage', () {
    test('round-trips bytes through base64', () {
      final bytes = Uint8List.fromList([1, 2, 3, 250, 255]);

      final encoded = encodeProfilePhoto(bytes);

      expect(decodeProfilePhoto(encoded), bytes);
    });

    test('refuses a photo too large to store', () {
      final tooBig = Uint8List(profilePhotoMaxChars);

      expect(
        () => encodeProfilePhoto(tooBig),
        throwsA(isA<PhotoTooLargeException>()),
      );
    });

    test('reads a missing or broken photo as none', () {
      expect(decodeProfilePhoto(null), isNull);
      expect(decodeProfilePhoto(''), isNull);
      expect(decodeProfilePhoto('not base64!!'), isNull);
    });
  });
}
