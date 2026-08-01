import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum ManagedImageKind { logo, signature }

abstract interface class ManagedFileStorageService {
  Future<String> importImage(String sourcePath, ManagedImageKind kind);
}

class LocalManagedFileStorageService implements ManagedFileStorageService {
  static const _maximumBytes = 5 * 1024 * 1024;
  static const _allowedExtensions = {'.png', '.jpg', '.jpeg'};

  @override
  Future<String> importImage(String sourcePath, ManagedImageKind kind) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('The selected image no longer exists.');
    }
    final extension = p.extension(source.path).toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      throw const FormatException('Only PNG and JPEG images are supported.');
    }
    if (await source.length() > _maximumBytes) {
      throw const FormatException('The image must be 5 MB or smaller.');
    }

    final supportDirectory = await getApplicationSupportDirectory();
    final assetDirectory = Directory(
      p.join(supportDirectory.path, 'profile_assets'),
    );
    await assetDirectory.create(recursive: true);
    final destinationName =
        '${kind.name}_${DateTime.now().microsecondsSinceEpoch}$extension';
    final destination = File(p.join(assetDirectory.path, destinationName));
    await source.copy(destination.path);
    return destination.path;
  }
}
