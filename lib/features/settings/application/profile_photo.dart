import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Longest side of a stored profile photo, in pixels. Avatars are shown small,
/// so this keeps the photo light.
const double profilePhotoMaxSide = 256;

/// Largest stored photo, in base64 characters. Keeps the profile document far
/// below Firestore's 1 MiB limit.
const int profilePhotoMaxChars = 200 * 1024;

/// Thrown when a picked photo is still too large after resizing.
class PhotoTooLargeException implements Exception {
  /// Creates the exception.
  const PhotoTooLargeException();
}

/// Encodes photo [bytes] for storage. Throws [PhotoTooLargeException] when the
/// result would exceed [profilePhotoMaxChars].
String encodeProfilePhoto(Uint8List bytes) {
  final encoded = base64Encode(bytes);
  if (encoded.length > profilePhotoMaxChars) {
    throw const PhotoTooLargeException();
  }
  return encoded;
}

/// Decodes a stored photo, or null when there is none or it is unreadable.
Uint8List? decodeProfilePhoto(String? data) {
  if (data == null || data.isEmpty) return null;
  try {
    return base64Decode(data);
  } on FormatException {
    return null;
  }
}

/// Opens the gallery and returns the chosen photo, resized and encoded for
/// storage. Returns null when the user cancels.
Future<String?> pickProfilePhoto() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: profilePhotoMaxSide,
    maxHeight: profilePhotoMaxSide,
    imageQuality: 75,
  );
  if (file == null) return null;
  return encodeProfilePhoto(await file.readAsBytes());
}
