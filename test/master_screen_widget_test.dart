import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:dreamt_billing/features/broker_master/presentation/broker_details_screen.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/party_master/presentation/party_details_screen.dart';
import 'package:dreamt_billing/shared/presentation/unsaved_changes_guard.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('Create Challan action exists only on Party Details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final partyRepository = DriftPartyRepository(database);
    final brokerRepository = DriftBrokerRepository(database);
    final challanRepository = DriftChallanRepository(database);
    final party = await partyRepository.add(validParty());
    final broker = await brokerRepository.add(validBroker());
    final coordinator = testCoordinator();

    final brokerCoordinator = testCoordinator();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => brokerCoordinator),
          partyRepositoryProvider.overrideWithValue(partyRepository),
          brokerRepositoryProvider.overrideWithValue(brokerRepository),
          challanRepositoryProvider.overrideWithValue(challanRepository),
        ],
        child: MaterialApp(home: PartyDetailsScreen(partyId: party.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('create-challan-action')), findsOneWidget);
    final action = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const Key('create-challan-action')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(action.onPressed, isNotNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          partyRepositoryProvider.overrideWithValue(partyRepository),
          brokerRepositoryProvider.overrideWithValue(brokerRepository),
          challanRepositoryProvider.overrideWithValue(challanRepository),
        ],
        child: MaterialApp(home: BrokerDetailsScreen(brokerId: broker.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Create Challan'), findsNothing);
    expect(find.text(broker.details.brokerName), findsNWidgets(2));
  });

  testWidgets('unsaved-change guard requires confirmation before leaving', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: UnsavedChangesGuard(
          hasUnsavedChanges: true,
          child: Scaffold(body: Text('Editing master record')),
        ),
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard unsaved changes?'), findsOneWidget);
    await tester.tap(find.text('Keep Editing'));
    await tester.pumpAndSettle();
    expect(find.text('Editing master record'), findsOneWidget);
  });

  test(
    'Phase 4 schema contains linked Bills but no transaction or payment tables',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final rows = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final names = rows.map((row) => row.read<String>('name')).toSet();
      expect(names, contains('challans'));
      expect(names, contains('bills'));
      expect(names, contains('bill_revisions'));
      expect(names, isNot(contains('transactions')));
      expect(names, isNot(contains('payments')));
    },
  );
}
