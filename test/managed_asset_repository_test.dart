import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_image_validator.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/image_test_data.dart';

void main() {
  late AppDatabase database;
  late DriftManagedAssetRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftManagedAssetRepository(database);
  });

  tearDown(() => database.close());

  test(
    'valid transparent PNG and JPG are decoded and stored as BLOBs',
    () async {
      final pngBytes = transparentPngBytes();
      final png = await repository.importImageBytes(
        bytes: pngBytes,
        originalFilename: 'transparent.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final jpg = await repository.importImageBytes(
        bytes: jpegBytes(),
        originalFilename: 'photo.JPEG',
        type: ManagedAssetType.userProfilePhoto,
      );

      expect(png.mimeType, 'image/png');
      expect(png.width, 8);
      expect(png.height, 4);
      expect(png.bytes, pngBytes);
      expect(jpg.mimeType, 'image/jpeg');
      expect(jpg.width, 9);
      expect(jpg.height, 5);
      expect(
        (await database.select(database.managedAssets).get())
            .map((row) => row.imageBytes)
            .every((bytes) => bytes.isNotEmpty),
        isTrue,
      );
    },
  );

  test('corrupt, oversized, and misleading files are rejected', () async {
    await expectLater(
      repository.importImageBytes(
        bytes: Uint8List.fromList([1, 2, 3]),
        originalFilename: 'broken.png',
        type: ManagedAssetType.clientCompanyLogo,
      ),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.importImageBytes(
        bytes: Uint8List.fromList([
          0x89,
          0x50,
          0x4e,
          0x47,
          0x0d,
          0x0a,
          0x1a,
          0x0a,
          0x00,
        ]),
        originalFilename: 'truncated.png',
        type: ManagedAssetType.clientCompanyLogo,
      ),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.importImageBytes(
        bytes: jpegBytes(),
        originalFilename: 'misleading.png',
        type: ManagedAssetType.clientCompanyLogo,
      ),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      repository.importImageBytes(
        bytes: Uint8List(ManagedImageValidator.maximumFileBytes + 1),
        originalFilename: 'oversized.jpg',
        type: ManagedAssetType.userProfilePhoto,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'byte-identical imports reuse a stable asset and document snapshots use a distinct type',
    () async {
      final bytes = transparentPngBytes();
      final first = await repository.importImageBytes(
        bytes: bytes,
        originalFilename: 'logo.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final second = await repository.importImageBytes(
        bytes: bytes,
        originalFilename: 'renamed.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final snapshot = await repository.createDocumentCompanyLogoSnapshot(
        first.id,
      );

      expect(second.id, first.id);
      expect(snapshot!.id, isNot(first.id));
      expect(snapshot.type, ManagedAssetType.documentCompanyLogoSnapshot);
      expect(snapshot.bytes, first.bytes);
      expect(await database.select(database.managedAssets).get(), hasLength(2));
    },
  );

  test(
    'only unreferenced temporary profile assets can be cleaned up',
    () async {
      final temporary = await repository.importImageBytes(
        bytes: transparentPngBytes(width: 5, height: 5),
        originalFilename: 'temporary.png',
        type: ManagedAssetType.userProfilePhoto,
      );
      expect(await repository.deleteIfUnreferenced(temporary.id), isTrue);
      expect(await repository.getById(temporary.id), isNull);

      final source = await repository.importImageBytes(
        bytes: transparentPngBytes(width: 6, height: 3),
        originalFilename: 'company.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final snapshot = await repository.createDocumentCompanyLogoSnapshot(
        source.id,
      );
      expect(await repository.deleteIfUnreferenced(snapshot!.id), isFalse);
      expect(await repository.getById(snapshot.id), isNotNull);
    },
  );
}
