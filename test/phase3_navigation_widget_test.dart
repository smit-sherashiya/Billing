import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/quality_master/presentation/quality_master_screen.dart';
import 'package:dreamt_billing/features/settings/presentation/settings_screen.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets('Settings exposes Quality Master without a selling-rate field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final coordinator = _coordinatorWithProfile();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final overrides = [
      databaseProvider.overrideWithValue(database),
      appCoordinatorProvider.overrideWith((ref) => coordinator),
      qualityRepositoryProvider.overrideWithValue(
        DriftQualityRepository(database),
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    expect(find.text('Quality Master'), findsOneWidget);
    expect(find.text('PDF Folder'), findsOneWidget);
    expect(find.text('Change Folder'), findsOneWidget);
    expect(find.text('Restore Data'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: const MaterialApp(home: QualityMasterScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('MOSS MELO JEQARD BORDAR'), findsOneWidget);
    expect(find.textContaining('Selling rate'), findsNothing);
  });

  testWidgets(
    'Create Challan route starts only from Party Details with Party ID',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final partyRepository = DriftPartyRepository(database);
      final brokerRepository = DriftBrokerRepository(database);
      final qualityRepository = DriftQualityRepository(database);
      final challanRepository = DriftChallanRepository(database);
      final party = await partyRepository.add(validParty());
      final coordinator = _coordinatorWithProfile();

      final container = ProviderContainer(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          partyRepositoryProvider.overrideWithValue(partyRepository),
          brokerRepositoryProvider.overrideWithValue(brokerRepository),
          qualityRepositoryProvider.overrideWithValue(qualityRepository),
          challanRepositoryProvider.overrideWithValue(challanRepository),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider)..go('/parties/${party.id}');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create-challan-action')));
      await tester.pumpAndSettle();

      expect(router.canPop(), isTrue);
      expect(find.textContaining('Number assigned on Save'), findsOneWidget);
      expect(find.textContaining('New Challan'), findsWidgets);
      expect(find.text(party.details.partyName), findsOneWidget);
      expect(find.text('Direct / No Broker'), findsOneWidget);
      expect(find.text('MOSS MELO JEQARD BORDAR'), findsOneWidget);
      expect(find.text('Add new Quality'), findsOneWidget);

      await tester.tap(find.byKey(const Key('workflow-back-action')));
      await tester.pumpAndSettle();
      expect(find.text('Discard Changes'), findsOneWidget);
      await tester.tap(find.text('Discard Changes'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('create-challan-action')), findsOneWidget);
    },
  );

  testWidgets('protected Challan route still redirects to Login', (
    tester,
  ) async {
    final coordinator = testCoordinator(authenticated: false);
    final container = ProviderContainer(
      overrides: [appCoordinatorProvider.overrideWith((ref) => coordinator)],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)..go('/challans/1');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });
}

AppCoordinator _coordinatorWithProfile() {
  final coordinator = testCoordinator();
  final now = DateTime.utc(2026, 8, 1);
  coordinator.activeProfile = BusinessProfileVersion(
    id: 1,
    versionNumber: 1,
    effectiveFrom: now,
    createdAt: now,
    updatedAt: now,
    isActive: true,
    isDraft: false,
    data: validBusinessProfile(),
  );
  return coordinator;
}
