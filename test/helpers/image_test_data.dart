import 'dart:typed_data';

import 'package:image/image.dart' as image;

Uint8List transparentPngBytes({int width = 8, int height = 4}) {
  final picture = image.Image(width: width, height: height, numChannels: 4);
  image.fill(picture, color: image.ColorRgba8(22, 92, 120, 110));
  picture.setPixelRgba(0, 0, 255, 40, 20, 0);
  return Uint8List.fromList(image.encodePng(picture));
}

Uint8List jpegBytes({int width = 9, int height = 5}) {
  final picture = image.Image(width: width, height: height, numChannels: 3);
  image.fill(picture, color: image.ColorRgb8(210, 90, 30));
  return Uint8List.fromList(image.encodeJpg(picture, quality: 90));
}
