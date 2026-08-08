import 'dart:typed_data';

abstract interface class SalesRegisterFileService {
  Future<String?> chooseSavePath(String suggestedFileName);

  Future<bool> exists(String path);

  Future<void> save(String path, Uint8List bytes, {required bool overwrite});

  Future<void> openFile(String savedFilePath);

  Future<void> openFolder(String savedFilePath);
}

class SalesRegisterFileAlreadyExistsException implements Exception {
  const SalesRegisterFileAlreadyExistsException(this.path);

  final String path;

  @override
  String toString() => 'A file already exists at $path.';
}
