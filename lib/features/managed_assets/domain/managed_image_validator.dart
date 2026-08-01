import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as p;

import 'managed_asset.dart';

class ManagedImageValidator {
  const ManagedImageValidator();

  static const maximumFileBytes = 5 * 1024 * 1024;
  static const maximumDimension = 8192;
  static const maximumDecodedPixels = 25 * 1000 * 1000;
  static const _allowedExtensions = {'.png', '.jpg', '.jpeg'};

  ValidatedImageAsset validate({
    required Uint8List bytes,
    required String originalFilename,
  }) {
    if (bytes.isEmpty || bytes.length > maximumFileBytes) {
      throw const FormatException('The image must be 5 MB or smaller.');
    }
    final safeName = sanitizeFilename(originalFilename);
    final extension = p.extension(safeName).toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      throw const FormatException(
        'Only PNG, JPG, and JPEG images are supported.',
      );
    }
    final mimeType = _detectMimeType(bytes);
    final extensionMatches = mimeType == 'image/png'
        ? extension == '.png'
        : extension == '.jpg' || extension == '.jpeg';
    if (!extensionMatches) {
      throw const FormatException(
        'The filename extension does not match the image content.',
      );
    }
    try {
      final decoder = image.findDecoderForData(bytes);
      final info = decoder?.startDecode(bytes);
      if (decoder == null ||
          info == null ||
          info.width <= 0 ||
          info.height <= 0) {
        throw const FormatException(
          'The selected file is not a decodable image.',
        );
      }
      if (info.width > maximumDimension ||
          info.height > maximumDimension ||
          info.width * info.height > maximumDecodedPixels) {
        throw const FormatException(
          'The decoded image dimensions are too large.',
        );
      }
      if (decoder.decodeFrame(0) == null) {
        throw const FormatException(
          'The selected file is not a decodable image.',
        );
      }
      return ValidatedImageAsset(
        bytes: Uint8List.fromList(bytes),
        mimeType: mimeType,
        originalFilename: safeName,
        sha256: sha256.convert(bytes).toString(),
        width: info.width,
        height: info.height,
      );
    } on FormatException {
      rethrow;
    } on Object {
      throw const FormatException(
        'The selected file is not a decodable image.',
      );
    }
  }

  String sanitizeFilename(String value) {
    final basename = p
        .basename(value)
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '');
    final safe = basename.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_').trim();
    if (safe.isEmpty || safe == '.' || safe == '..') {
      throw const FormatException('The image filename is invalid.');
    }
    return safe.length <= 180 ? safe : safe.substring(safe.length - 180);
  }

  String _detectMimeType(Uint8List bytes) {
    const png = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    if (bytes.length >= png.length) {
      var matches = true;
      for (var index = 0; index < png.length; index++) {
        if (bytes[index] != png[index]) {
          matches = false;
          break;
        }
      }
      if (matches) return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    throw const FormatException(
      'The selected file is not a PNG or JPEG image.',
    );
  }
}
