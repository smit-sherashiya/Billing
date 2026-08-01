import 'dart:typed_data';

import 'managed_asset.dart';

abstract interface class ManagedAssetRepository {
  Future<ManagedAsset> importImageFile(
    String sourcePath,
    ManagedAssetType type,
  );

  Future<ManagedAsset> importImageBytes({
    required Uint8List bytes,
    required String originalFilename,
    required ManagedAssetType type,
  });

  Future<ManagedAsset?> getById(String id);

  Future<Uint8List?> getBytes(String? id);

  Future<ManagedAsset?> createDocumentCompanyLogoSnapshot(String? sourceId);

  Future<bool> deleteIfUnreferenced(String id);
}
