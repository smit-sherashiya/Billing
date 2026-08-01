import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_data.dart';
import 'helpers/image_test_data.dart';

void main() {
  late AppDatabase database;
  late DateTime now;
  late DriftBusinessProfileRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 7, 30);
    repository = DriftBusinessProfileRepository(database, clock: () => now);
  });

  tearDown(() => database.close());

  test('profile edits create new active versions and retain history', () async {
    final first = await repository.completeInitialSetup(validBusinessProfile());
    now = now.add(const Duration(days: 1));
    final second = await repository.createNewVersion(
      validBusinessProfile(addressLine1: '20 New Textile Market'),
    );
    final history = await repository.getVersionHistory();

    expect(first.versionNumber, 1);
    expect(second.versionNumber, 2);
    expect(second.isActive, isTrue);
    expect(history, hasLength(2));
    expect(history.first.versionNumber, 2);
    expect(history.last.isActive, isFalse);
    expect(history.last.data.addressLine1, '10 Textile Market');
  });

  test('legal identity changes create a new profile version', () async {
    await repository.completeInitialSetup(validBusinessProfile());
    final changed = await repository.createNewVersion(
      validBusinessProfile(legalBusinessName: 'JAY TEX PRIVATE LIMITED'),
    );

    expect(changed.versionNumber, 2);
    expect(changed.data.legalBusinessName, 'JAY TEX PRIVATE LIMITED');
  });

  test(
    'company logo change, removal and restore retain immutable history',
    () async {
      final assets = DriftManagedAssetRepository(database);
      final firstLogo = await assets.importImageBytes(
        bytes: transparentPngBytes(),
        originalFilename: 'first.png',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final secondLogo = await assets.importImageBytes(
        bytes: jpegBytes(),
        originalFilename: 'second.jpg',
        type: ManagedAssetType.clientCompanyLogo,
      );
      final first = await repository.completeInitialSetup(
        validBusinessProfile(logoAssetId: firstLogo.id),
      );
      final changed = await repository.createNewVersion(
        validBusinessProfile(logoAssetId: secondLogo.id),
      );
      final identical = await repository.createNewVersion(
        validBusinessProfile(logoAssetId: secondLogo.id),
      );
      final removed = await repository.createNewVersion(validBusinessProfile());
      final restored = await repository.restoreVersion(first.id);

      expect(changed.versionNumber, 2);
      expect(identical.id, changed.id);
      expect(removed.versionNumber, 3);
      expect(removed.data.logoAssetId, isNull);
      expect(restored.versionNumber, 4);
      expect(restored.data.logoAssetId, firstLogo.id);
      expect(await repository.getVersionHistory(), hasLength(4));
      expect(await assets.getById(secondLogo.id), isNotNull);
    },
  );

  test('identical managed logo ignores only its legacy source path', () async {
    final asset = await DriftManagedAssetRepository(database).importImageBytes(
      bytes: transparentPngBytes(),
      originalFilename: 'legacy.png',
      type: ManagedAssetType.clientCompanyLogo,
    );
    final first = await repository.completeInitialSetup(
      validBusinessProfile(
        logoAssetId: asset.id,
        logoPath: r'C:\Old\legacy.png',
      ),
    );
    final unchanged = await repository.createNewVersion(
      validBusinessProfile(logoAssetId: asset.id),
    );

    expect(unchanged.id, first.id);
    expect(await repository.getVersionHistory(), hasLength(1));
  });
}
