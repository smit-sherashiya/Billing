import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/business_profile/presentation/business_profile_settings_screen.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';
import 'package:dreamt_billing/features/transactions/presentation/yearly_transactions_screen.dart';
import 'package:dreamt_billing/features/user_profile/data/drift_user_profile_repository.dart';
import 'package:dreamt_billing/features/user_profile/domain/user_profile.dart';
import 'package:dreamt_billing/features/user_profile/presentation/user_profile_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/image_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets('shell separates product, business, and operator identities', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create(withImages: true);
    addTearDown(fixture.dispose);
    await _pumpDashboard(tester, fixture, const Size(1280, 820));

    expect(find.byKey(const Key('dashboard-company-identity')), findsNothing);
    final operatorAction = find.byKey(const Key('account-menu-action'));
    expect(operatorAction, findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(
      find.descendant(of: operatorAction, matching: find.byType(CircleAvatar)),
    );
    expect(avatar.foregroundImage, isA<MemoryImage>());
    final businessName = find.byKey(const Key('business-identity-name'));
    expect(businessName, findsOneWidget);
    expect(tester.widget<Text>(businessName).data, 'JAY TEX');
    expect(find.bySemanticsLabel('SpeedyBill logo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shell business identity follows Business Profile updates', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create();
    addTearDown(fixture.dispose);
    await _pumpDashboard(tester, fixture, const Size(1280, 820));

    final businessName = find.byKey(const Key('business-identity-name'));
    expect(businessName, findsOneWidget);
    expect(tester.widget<Text>(businessName).data, 'JAY TEX');

    expect(
      await fixture.coordinator.updateBusinessProfile(
        data: validBusinessProfile(
          legalBusinessName: 'ABC TEXTILES',
          displayName: 'ABC TEXTILES',
        ),
        passwordConfirmation: 'current-password',
      ),
      isTrue,
    );
    await tester.pumpAndSettle();

    expect(fixture.coordinator.activeProfile!.data.displayName, 'ABC TEXTILES');
    expect(tester.widget<Text>(businessName).data, 'ABC TEXTILES');
    expect(find.text('JAY TEX'), findsNothing);
    expect(find.bySemanticsLabel('SpeedyBill logo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account popover opens the dedicated Profile route', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create(withImages: true);
    addTearDown(fixture.dispose);
    tester.view.physicalSize = const Size(1200, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer(overrides: fixture.overrides);
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-my-profile')));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/profile');
    expect(find.text('Change Password'), findsOneWidget);
  });

  testWidgets(
    'shell uses the operator initials fallback without client branding',
    (tester) async {
      final fixture = await _ProfileFixture.create();
      addTearDown(fixture.dispose);
      await _pumpDashboard(tester, fixture, const Size(760, 680));

      expect(find.text('JT'), findsNothing);
      expect(find.text('DO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Profile edits validated fields while login username remains read-only',
    (tester) async {
      final fixture = await _ProfileFixture.create(withImages: true);
      addTearDown(fixture.dispose);
      await _pumpProfile(tester, fixture, const Size(1100, 820));

      final username = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('readonly-login-username')),
          matching: find.byType(EditableText),
        ),
      );
      expect(username.readOnly, isTrue);
      expect(find.text('Change Password'), findsOneWidget);

      await tester.tap(find.byKey(const Key('edit-user-profile')));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Dreamt Operator'),
        'Updated Operator',
      );
      await tester.enterText(
        find.widgetWithText(TextField, '9876543210'),
        '123',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'operator@example.com'),
        'invalid-email',
      );
      final save = find.widgetWithText(FilledButton, 'Save Changes');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      expect(
        find.text('Enter a valid 10-digit Indian mobile number.'),
        findsOneWidget,
      );
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, '123'),
        '9988776655',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'invalid-email'),
        'updated@example.com',
      );
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final current = await fixture.userProfiles.getCurrent(fixture.userId);
      expect(current!.data.displayName, 'Updated Operator');
      expect(current.data.phoneNumber, '9988776655');
      expect(current.data.email, 'updated@example.com');
      expect(
        await fixture.userProfiles.getHistory(fixture.userId),
        hasLength(3),
      );
    },
  );

  testWidgets('Profile unsaved changes require an explicit decision', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create();
    addTearDown(fixture.dispose);
    await _pumpProfile(tester, fixture, const Size(1000, 760));
    await tester.tap(find.byKey(const Key('edit-user-profile')));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Dreamt Operator'),
      'Unsaved Operator',
    );
    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-settings')));
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsWidgets);
    expect(find.text('Discard Changes'), findsOneWidget);
    expect(find.text('Stay Here'), findsOneWidget);
    await tester.tap(find.text('Stay Here'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved Operator'), findsWidgets);
  });

  testWidgets('Business Profile exposes the complete managed-logo workflow', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create(withImages: true);
    addTearDown(fixture.dispose);
    await _pumpBusinessProfile(tester, fixture, const Size(1200, 860));

    expect(find.text('Change Logo'), findsOneWidget);
    expect(find.text('Preview Logo'), findsOneWidget);
    expect(find.text('Remove Logo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-business-profile')));
    await tester.pump();
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Business Profile version history'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('company-logo-preview')),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Business Profile unsaved edits are never discarded silently', (
    tester,
  ) async {
    final fixture = await _ProfileFixture.create();
    addTearDown(fixture.dispose);
    await _pumpBusinessProfile(tester, fixture, const Size(1100, 800));
    await tester.tap(find.byKey(const Key('edit-business-profile')));
    await tester.pump();
    final legalName = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == 'Legal business name',
    );
    await tester.enterText(legalName, 'JAY TEX UPDATED');
    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Save Changes'), findsWidgets);
    expect(find.text('Discard Changes'), findsOneWidget);
    expect(find.text('Stay Here'), findsOneWidget);
  });
}

Future<void> _pumpDashboard(
  WidgetTester tester,
  _ProfileFixture fixture,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: fixture.overrides,
      child: const MaterialApp(home: YearlyTransactionsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpProfile(
  WidgetTester tester,
  _ProfileFixture fixture,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: fixture.overrides,
      child: const MaterialApp(home: UserProfileScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpBusinessProfile(
  WidgetTester tester,
  _ProfileFixture fixture,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: fixture.overrides,
      child: const MaterialApp(home: BusinessProfileSettingsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

class _ProfileFixture {
  _ProfileFixture({
    required this.database,
    required this.assets,
    required this.userProfiles,
    required this.authentication,
    required this.coordinator,
    required this.userId,
  });

  final AppDatabase database;
  final DriftManagedAssetRepository assets;
  final DriftUserProfileRepository userProfiles;
  final DriftAuthenticationRepository authentication;
  final AppCoordinator coordinator;
  final int userId;

  List<Override> get overrides => [
    databaseProvider.overrideWithValue(database),
    managedAssetRepositoryProvider.overrideWithValue(assets),
    userProfileRepositoryProvider.overrideWithValue(userProfiles),
    authenticationRepositoryProvider.overrideWithValue(authentication),
    appCoordinatorProvider.overrideWith((ref) => coordinator),
    challanRepositoryProvider.overrideWithValue(_EmptyChallans()),
  ];

  static Future<_ProfileFixture> create({bool withImages = false}) async {
    final database = AppDatabase(NativeDatabase.memory());
    final authentication = DriftAuthenticationRepository(
      database,
      const _TestHasher(),
    );
    final user = await authentication.provisionInitialUser(
      username: 'owner',
      password: 'current-password',
    );
    final assets = DriftManagedAssetRepository(database);
    final userProfiles = DriftUserProfileRepository(database);
    String? photoId;
    String? logoId;
    if (withImages) {
      photoId = (await assets.importImageBytes(
        bytes: jpegBytes(width: 10, height: 10),
        originalFilename: 'operator.jpg',
        type: ManagedAssetType.userProfilePhoto,
      )).id;
      logoId = (await assets.importImageBytes(
        bytes: transparentPngBytes(width: 18, height: 8),
        originalFilename: 'jay-tex.png',
        type: ManagedAssetType.clientCompanyLogo,
      )).id;
    }
    await userProfiles.update(
      user.id,
      UserProfileData(
        displayName: 'Dreamt Operator',
        phoneNumber: '9876543210',
        email: 'operator@example.com',
        photoAssetId: photoId,
      ),
    );
    final businesses = DriftBusinessProfileRepository(database);
    final profile = await businesses.completeInitialSetup(
      validBusinessProfile(logoAssetId: logoId),
    );
    final coordinator =
        AppCoordinator(
            licenseService: TestLicenseService(),
            licenseRepository: TestLicenseRepository(),
            deviceIdentityService: const FixedDeviceIdentityService(
              'test-device',
            ),
            authenticationRepository: authentication,
            businessProfileRepository: businesses,
            userProfileRepository: userProfiles,
            managedAssetRepository: assets,
          )
          ..initialized = true
          ..licenseStatus = LicenseStatus.active
          ..hasProvisionedUser = true
          ..authenticated = true
          ..currentUser = user
          ..profileComplete = true
          ..activeProfile = profile;
    await coordinator.refreshUserProfile(notify: false);
    return _ProfileFixture(
      database: database,
      assets: assets,
      userProfiles: userProfiles,
      authentication: authentication,
      coordinator: coordinator,
      userId: user.id,
    );
  }

  Future<void> dispose() async {
    await database.close();
  }
}

class _EmptyChallans implements ChallanRepository {
  @override
  Future<List<Challan>> listForFinancialYear(String financialYear) async =>
      const [];

  @override
  Future<List<String>> listFinancialYears() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestHasher implements PasswordHasher {
  const _TestHasher();

  @override
  Future<String> hash(String password) async => 'test:$password';

  @override
  Future<bool> verify(String password, String encodedHash) async =>
      encodedHash == 'test:$password';
}
