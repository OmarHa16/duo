import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Pixel ratio for exported cards. Three gives a sharp image on phones.
const double shareCardPixelRatio = 3;

/// Raised when a card cannot be captured or encoded.
class ShareCardException implements Exception {
  /// Creates the exception with a developer-facing [message].
  const ShareCardException(this.message);

  /// What went wrong. Not shown to users; the UI shows a localized message.
  final String message;

  @override
  String toString() => 'ShareCardException: $message';
}

/// Captures the widget under [key] (wrapped in a [RepaintBoundary]) as PNG
/// bytes. Throws [ShareCardException] if the card is not on screen.
Future<Uint8List> captureShareCardPng(GlobalKey key) async {
  final render = key.currentContext?.findRenderObject();
  if (render is! RenderRepaintBoundary) {
    throw const ShareCardException('Card is not on screen.');
  }
  final image = await render.toImage(pixelRatio: shareCardPixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) {
      throw const ShareCardException('Card could not be encoded.');
    }
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Writes [png] to the app's temporary folder as [fileName], then opens the
/// system share sheet with it and [text].
Future<void> shareCardPng({
  required Uint8List png,
  required String fileName,
  required String text,
}) async {
  final dir = await getTemporaryDirectory();
  final path = '${dir.path}${Platform.pathSeparator}$fileName';
  await File(path).writeAsBytes(png, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'image/png', name: fileName)],
      text: text,
    ),
  );
}
