import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../domain/managed_asset.dart';
import '../domain/managed_asset_repository.dart';
import '../domain/managed_image_validator.dart';

class DriftManagedAssetRepository implements ManagedAssetRepository {
  DriftManagedAssetRepository(
    this._database, {
    ManagedImageValidator validator = const ManagedImageValidator(),
    DateTime Function()? clock,
  }) : _validator = validator,
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final ManagedImageValidator _validator;
  final DateTime Function() _clock;

  @override
  Future<ManagedAsset> importImageFile(
    String sourcePath,
    ManagedAssetType type,
  ) async {
    final file = File(sourcePath);
    if (!await file.exists()) {
      throw const FileSystemException('The selected image no longer exists.');
    }
    if (await file.length() > ManagedImageValidator.maximumFileBytes) {
      throw const FormatException('The image must be 5 MB or smaller.');
    }
    return importImageBytes(
      bytes: await file.readAsBytes(),
      originalFilename: p.basename(sourcePath),
      type: type,
    );
  }

  @override
  Future<ManagedAsset> importImageBytes({
    required Uint8List bytes,
    required String originalFilename,
    required ManagedAssetType type,
  }) async {
    final validated = _validator.validate(
      bytes: bytes,
      originalFilename: originalFilename,
    );
    final id = _idFor(type, validated.sha256);
    final existing = await getById(id);
    if (existing != null) return existing;
    final now = _clock().toUtc();
    try {
      await _database
          .into(_database.managedAssets)
          .insert(
            ManagedAssetsCompanion.insert(
              id: id,
              assetType: type.storageValue,
              mimeType: validated.mimeType,
              originalFilename: validated.originalFilename,
              imageBytes: validated.bytes,
              sha256: validated.sha256,
              width: validated.width,
              height: validated.height,
              createdAt: now,
            ),
          );
    } on Object {
      final raced = await getById(id);
      if (raced != null) return raced;
      rethrow;
    }
    return (await getById(id))!;
  }

  @override
  Future<ManagedAsset?> createDocumentCompanyLogoSnapshot(
    String? sourceId,
  ) async {
    if (sourceId == null) return null;
    final source = await getById(sourceId);
    if (source == null) return null;
    return importImageBytes(
      bytes: source.bytes,
      originalFilename: source.originalFilename,
      type: ManagedAssetType.documentCompanyLogoSnapshot,
    );
  }

  @override
  Future<bool> deleteIfUnreferenced(String id) async {
    return _database.transaction(() async {
      final asset = await getById(id);
      if (asset == null) return false;
      if (asset.type == ManagedAssetType.documentCompanyLogoSnapshot) {
        return false;
      }
      final businessReference =
          await (_database.select(_database.businessProfileVersions)
                ..where((row) => row.logoAssetId.equals(id))
                ..limit(1))
              .getSingleOrNull();
      if (businessReference != null) return false;
      final userReference =
          await (_database.select(_database.userProfileRevisions)
                ..where((row) => row.photoAssetId.equals(id))
                ..limit(1))
              .getSingleOrNull();
      if (userReference != null) return false;
      return (_database.delete(
        _database.managedAssets,
      )..where((row) => row.id.equals(id))).go().then((count) => count == 1);
    });
  }

  @override
  Future<Uint8List?> getBytes(String? id) async =>
      id == null ? null : (await getById(id))?.bytes;

  @override
  Future<ManagedAsset?> getById(String id) async {
    final row = await (_database.select(
      _database.managedAssets,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  String _idFor(ManagedAssetType type, String checksum) =>
      sha256.convert(utf8.encode('${type.storageValue}:$checksum')).toString();

  ManagedAsset _map(ManagedAssetRow row) => ManagedAsset(
    id: row.id,
    type: ManagedAssetType.fromStorage(row.assetType),
    mimeType: row.mimeType,
    originalFilename: row.originalFilename,
    bytes: Uint8List.fromList(row.imageBytes),
    sha256: row.sha256,
    width: row.width,
    height: row.height,
    createdAt: row.createdAt,
    isActive: row.isActive,
  );
}
