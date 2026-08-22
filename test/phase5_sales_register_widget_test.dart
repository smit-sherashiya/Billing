import 'dart:async';
import 'dart:typed_data';

import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_file_service.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';
import 'package:dreamt_billing/features/transactions/presentation/yearly_transactions_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets('current financial year and eligible Bill count are shown', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);
    await fixture.createFinalBill();

    await _pump(tester, fixture);

    expect(find.text('2026-27'), findsWidgets);
    expect(find.text('1 export eligible'), findsOneWidget);
    expect(find.text('Export Sales Register'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Export Sales Register'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'returning to Transactions reloads all rows alongside the export count',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fixture = await _fixture();
      addTearDown(fixture.database.close);
      final first = await fixture.createFinalBill(token: 'transactions-first');
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(fixture.database),
          appCoordinatorProvider.overrideWith(
            (ref) => _coordinatorWithProfile(),
          ),
          salesRegisterFileServiceProvider.overrideWithValue(fixture.files),
        ],
      );
      addTearDown(container.dispose);

      await _pumpWithContainer(tester, container);
      expect(
        find.byKey(ValueKey('transaction-${first.challanId}')),
        findsOneWidget,
      );
      expect(find.text('1 export eligible'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final second = await fixture.createFinalBill(
        token: 'transactions-second',
      );
      final third = await fixture.createFinalBill(token: 'transactions-third');

      await _pumpWithContainer(tester, container);

      expect(find.text('3 export eligible'), findsOneWidget);
      for (final bill in [first, second, third]) {
        expect(
          find.byKey(ValueKey('transaction-${bill.challanId}')),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets('empty financial year disables export and explains why', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);

    await _pump(tester, fixture);

    expect(find.text('0 export eligible'), findsOneWidget);
    expect(find.textContaining('No export-eligible Bills'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Export Sales Register'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('save cancellation is reported without writing a file', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);
    await fixture.createFinalBill();
    fixture.files.path = null;

    await _pump(tester, fixture);
    await tester.tap(find.byKey(const Key('export-sales-register')));
    await tester.pumpAndSettle();

    expect(
      find.text('Export cancelled. No workbook was changed.'),
      findsOneWidget,
    );
    expect(fixture.files.saveCalls, 0);
  });

  testWidgets('incompatible tax dialog identifies Bill before save selection', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);
    final bill = await fixture.createLegacyInterstateBill();

    await _pump(tester, fixture);
    await tester.tap(find.byKey(const Key('export-sales-register')));
    await tester.pumpAndSettle();

    expect(find.text('Sales Register export blocked'), findsNWidgets(2));
    expect(find.textContaining('Bill ${bill.documentNumber}:'), findsOneWidget);
    expect(find.textContaining('contains IGST'), findsOneWidget);
    expect(fixture.files.chooseCalls, 0);
    expect(
      find.byKey(const Key('sales-register-export-blocked')),
      findsOneWidget,
    );
  });

  testWidgets('generating and success states expose Open File and Folder', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);
    await fixture.createFinalBill();
    fixture.files.saveCompleter = Completer<void>();

    await _pump(tester, fixture);
    await tester.tap(find.byKey(const Key('export-sales-register')));
    await tester.pump();

    expect(
      find.byKey(const Key('sales-register-export-generating')),
      findsOneWidget,
    );
    fixture.files.saveCompleter!.complete();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('sales-register-export-success')),
      findsOneWidget,
    );
    expect(find.text('Open File'), findsOneWidget);
    expect(find.text('Open Folder'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sales-register-open-file')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('sales-register-open-folder')));
    await tester.pump();
    expect(fixture.files.openedFilePath, fixture.files.path);
    expect(fixture.files.openedFolderPath, fixture.files.path);
  });

  testWidgets('file failure remains visible as failed export state', (
    tester,
  ) async {
    final fixture = await _fixture();
    addTearDown(fixture.database.close);
    await fixture.createFinalBill();
    fixture.files.saveError = StateError('Workbook is locked');

    await _pump(tester, fixture);
    await tester.tap(find.byKey(const Key('export-sales-register')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('sales-register-export-failed')),
      findsOneWidget,
    );
    expect(find.textContaining('Workbook is locked'), findsWidgets);
  });
}

Future<void> _pump(WidgetTester tester, _WidgetFixture fixture) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(fixture.database),
      appCoordinatorProvider.overrideWith((ref) => _coordinatorWithProfile()),
      salesRegisterFileServiceProvider.overrideWithValue(fixture.files),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: YearlyTransactionsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpWithContainer(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: YearlyTransactionsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<_WidgetFixture> _fixture() async {
  final database = AppDatabase(NativeDatabase.memory());
  final partyId = (await DriftPartyRepository(database).add(validParty())).id;
  final qualityId = (await DriftQualityRepository(database).list()).single.id;
  return _WidgetFixture(
    database: database,
    partyId: partyId,
    qualityId: qualityId,
  );
}

class _WidgetFixture {
  _WidgetFixture({
    required this.database,
    required this.partyId,
    required this.qualityId,
  });

  final AppDatabase database;
  final int partyId;
  final int qualityId;
  final files = _WidgetFileService();

  Future<Bill> createFinalBill({String token = 'phase5-widget-cgst'}) async {
    final challan = await DriftChallanRepository(database).create(
      testChallanDraft(partyId: partyId, qualityId: qualityId),
      saveToken: token,
    );
    final repository = DriftBillRepository(database);
    final draft = await repository.getOrCreateDraft(challan);
    return repository.finalise(
      draft.id,
      BillDraft(
        billDate: challan.challanDate,
        supplyDate: challan.challanDate,
        dueDays: 30,
        rate: ExactRate.parse('26.50'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: 'Sales Register widget test',
      ),
    );
  }

  Future<Bill> createLegacyInterstateBill() async {
    final bill = await createFinalBill();
    final calculation = const BillCalculator().calculate(
      totalMetresHundredths: bill.totalMetresHundredths,
      ratePaisePerMetre: bill.rate!.paisePerMetre,
      gstRateBasisPoints: bill.quality.gstRateBasisPoints,
      sellerStateCode: bill.company.stateCode,
      placeOfSupplyStateCode: '27',
    );

    // Simulate unsupported historical data without reopening an IGST creation
    // path in the product repository.
    await database.customStatement(
      '''
      UPDATE bills
      SET place_of_supply_state = ?,
          place_of_supply_state_code = ?,
          cgst_paise = ?,
          sgst_paise = ?,
          igst_paise = ?,
          pre_round_total_paise = ?,
          round_off_paise = ?,
          final_amount_paise = ?,
          amount_in_words = ?,
          sale_average_rate_millis = ?
      WHERE id = ?
      ''',
      [
        'Maharashtra',
        '27',
        calculation.cgstPaise,
        calculation.sgstPaise,
        calculation.igstPaise,
        calculation.preRoundTotalPaise,
        calculation.roundOffPaise,
        calculation.finalAmountPaise,
        calculation.amountInWords,
        calculation.saleAverageRateMillis,
        bill.id,
      ],
    );
    return (await DriftBillRepository(database).getById(bill.id))!;
  }
}

class _WidgetFileService implements SalesRegisterFileService {
  String? path = r'C:\Exports\register.xlsx';
  int chooseCalls = 0;
  int saveCalls = 0;
  Object? saveError;
  Completer<void>? saveCompleter;
  String? openedFilePath;
  String? openedFolderPath;

  @override
  Future<String?> chooseSavePath(String suggestedFileName) async {
    chooseCalls++;
    return path;
  }

  @override
  Future<bool> exists(String path) async => false;

  @override
  Future<void> openFile(String savedFilePath) async {
    openedFilePath = savedFilePath;
  }

  @override
  Future<void> openFolder(String savedFilePath) async {
    openedFolderPath = savedFilePath;
  }

  @override
  Future<void> save(
    String path,
    Uint8List bytes, {
    required bool overwrite,
  }) async {
    if (saveError case final error?) throw error;
    if (saveCompleter case final completer?) await completer.future;
    saveCalls++;
  }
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
