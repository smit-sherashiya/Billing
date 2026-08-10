import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/services/document_pdf_storage_service.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/transactions/domain/document_transaction.dart';
import 'package:dreamt_billing/features/transactions/presentation/transaction_row.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('protected Bill route redirects to Login', (tester) async {
    final container = ProviderContainer(
      overrides: [
        appCoordinatorProvider.overrideWith(
          (ref) => testCoordinator(authenticated: false),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)..go('/bills/1');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('saved Challan opens resumable Bill Draft with locked numbers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final party = await DriftPartyRepository(database).add(validParty());
    final quality = (await DriftQualityRepository(database).list()).single;
    final challan = await DriftChallanRepository(database).create(
      testChallanDraft(partyId: party.id, qualityId: quality.id),
      saveToken: 'widget-bill',
    );
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appCoordinatorProvider.overrideWith((ref) => testCoordinator()),
        pdfFolderRepositoryProvider.overrideWithValue(
          FixedPdfFolderRepository(r'C:\SpeedyBillTestPdfs'),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)
      ..go('/challans/${challan.id}/bill');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bill inputs'), findsOneWidget);
    expect(find.text('Bill No.'), findsOneWidget);
    expect(find.text('Challan No.'), findsOneWidget);
    expect(find.text('Rate per metre'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Finalise Bill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('finalised Bill Details exposes Challan and Bill actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final party = await DriftPartyRepository(database).add(validParty());
    final quality = (await DriftQualityRepository(database).list()).single;
    final challan = await DriftChallanRepository(database).create(
      testChallanDraft(partyId: party.id, qualityId: quality.id),
      saveToken: 'widget-final-bill',
    );
    final repository = DriftBillRepository(database);
    final draft = await repository.getOrCreateDraft(challan);
    final bill = await repository.finalise(
      draft.id,
      BillDraft(
        billDate: challan.challanDate,
        supplyDate: challan.challanDate,
        dueDays: 30,
        rate: ExactRate.parse('26.50'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
      ),
    );
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appCoordinatorProvider.overrideWith((ref) => testCoordinator()),
        pdfFolderRepositoryProvider.overrideWithValue(
          FixedPdfFolderRepository(r'C:\SpeedyBillTestPdfs'),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)..go('/bills/${bill.id}');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    for (var attempt = 0; attempt < 30; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('View Challan').evaluate().isNotEmpty) break;
    }

    expect(find.text('View Challan'), findsOneWidget);
    expect(find.text('Edit Bill'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
    expect(find.byKey(const Key('bill-pdf-unavailable')), findsOneWidget);
    expect(find.text('Bill revision timeline'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Billed transaction row shows linked numbers and exact values', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionRow(
            data: TransactionRowData(
              partyName: 'Aarav Textiles',
              challanNumber: '42',
              billNumber: '42',
              billDate: DateTime(2026, 8, 1),
              status: DocumentTransactionStatus.billed,
              totalTaka: 48,
              totalMetres: '2970.50',
              rate: '26.50',
              finalAmount: '82654.00',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Billed'), findsOneWidget);
    expect(find.text('CH 42'), findsOneWidget);
    expect(find.text('BILL 42'), findsOneWidget);
    expect(find.text('Rate ₹26.50'), findsOneWidget);
    expect(find.text('₹82,654.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
