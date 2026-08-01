import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:dreamt_billing/features/user_profile/data/drift_user_profile_repository.dart';
import 'package:dreamt_billing/features/user_profile/domain/user_profile.dart';
import 'package:dreamt_billing/features/user_profile/domain/user_profile_validation.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/image_test_data.dart';

void main() {
  late AppDatabase database;
  late DriftAuthenticationRepository authentication;
  late DriftUserProfileRepository profiles;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    authentication = DriftAuthenticationRepository(
      database,
      const _PlainTestHasher(),
    );
    profiles = DriftUserProfileRepository(database);
  });

  tearDown(() => database.close());

  test(
    'profile edits create immutable revisions and skip no-op changes',
    () async {
      final user = await authentication.provisionInitialUser(
        username: 'owner',
        password: 'current-password',
      );
      final initial = await profiles.getCurrent(user.id);
      final photo = await DriftManagedAssetRepository(database)
          .importImageBytes(
            bytes: transparentPngBytes(),
            originalFilename: 'operator.png',
            type: ManagedAssetType.userProfilePhoto,
          );
      final edited = await profiles.update(
        user.id,
        UserProfileData(
          displayName: 'Dreamt Operator',
          phoneNumber: '9876543210',
          email: 'operator@example.com',
          photoAssetId: photo.id,
        ),
      );
      final unchanged = await profiles.update(user.id, edited.data);
      final history = await profiles.getHistory(user.id);

      expect(initial!.revisionNumber, 1);
      expect(edited.revisionNumber, 2);
      expect(unchanged.id, edited.id);
      expect(history, hasLength(2));
      expect(history.last.isCurrent, isFalse);
      expect(history.last.data.displayName, 'owner');
    },
  );

  test('restoring an old profile creates a new current revision', () async {
    final user = await authentication.provisionInitialUser(
      username: 'owner',
      password: 'current-password',
    );
    final initial = (await profiles.getCurrent(user.id))!;
    await profiles.update(
      user.id,
      const UserProfileData(displayName: 'Changed Operator'),
    );
    final restored = await profiles.restore(user.id, initial.id);

    expect(restored.revisionNumber, 3);
    expect(restored.data.displayName, 'owner');
    expect(await profiles.getHistory(user.id), hasLength(3));
  });

  test('display name, Indian phone and email validation is enforced', () {
    const validation = UserProfileValidation();
    expect(
      validation.validate(const UserProfileData(displayName: '   ')),
      contains('displayName'),
    );
    final invalid = validation.validate(
      const UserProfileData(
        displayName: 'Owner',
        phoneNumber: '123',
        email: 'bad-email',
      ),
    );
    expect(invalid.keys, containsAll(['phoneNumber', 'email']));
    expect(
      validation.validate(
        const UserProfileData(
          displayName: ' Owner ',
          phoneNumber: '9876543210',
          email: 'owner@example.com',
        ),
      ),
      isEmpty,
    );
  });

  test(
    'password change requires the current password and remains separate',
    () async {
      final user = await authentication.provisionInitialUser(
        username: 'owner',
        password: 'current-password',
      );
      expect(
        await authentication.changePassword(
          userId: user.id,
          currentPassword: 'wrong-password',
          newPassword: 'next-password-123',
        ),
        isFalse,
      );
      expect(
        await authentication.changePassword(
          userId: user.id,
          currentPassword: 'current-password',
          newPassword: 'next-password-123',
        ),
        isTrue,
      );
      expect(
        (await authentication.authenticate(
          username: 'owner',
          password: 'next-password-123',
        )).isSuccess,
        isTrue,
      );
    },
  );
}

class _PlainTestHasher implements PasswordHasher {
  const _PlainTestHasher();

  @override
  Future<String> hash(String password) async => 'test:$password';

  @override
  Future<bool> verify(String password, String encodedHash) async =>
      encodedHash == 'test:$password';
}
