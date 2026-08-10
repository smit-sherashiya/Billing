import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/sales_register/data/drift_sales_register_repository.dart';
import 'package:dreamt_billing/features/sales_register/data/xlsx_sales_register_workbook_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:drift/native.dart';
import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';

void main() {
  late AppDatabase database;
  late DriftChallanRepository challans;
  late DriftBillRepository bills;
  late DriftSalesRegisterRepository register;
  late int partyId;
  late int qualityId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    challans = DriftChallanRepository(database);
    bills = DriftBillRepository(database);
    register = DriftSalesRegisterRepository(database);
    partyId = (await DriftPartyRepository(database).add(validParty())).id;
    qualityId = (await DriftQualityRepository(database).list()).single.id;
  });

  tearDown(() => database.close());

  Future<Bill> createBill({
    required String token,
    String financialYear = '2026-27',
    bool finalise = true,
    bool cancel = false,
    String rate = '26.50',
    String remark = 'Current Bill Remark',
  }) async {
    final challan = await challans.create(
      testChallanDraft(
        partyId: partyId,
        qualityId: qualityId,
        financialYear: financialYear,
        remarks: 'Initial Challan Remark',
      ),
      saveToken: token,
    );
    final draft = await bills.getOrCreateDraft(challan);
    if (!finalise) return draft;
    final saved = await bills.finalise(
      draft.id,
      BillDraft(
        billDate: DateTime.utc(2026, 8, 2),
        supplyDate: DateTime.utc(2026, 8, 2),
        dueDays: 30,
        rate: ExactRate.parse(rate),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: remark,
      ),
    );
    return cancel
        ? bills.cancel(saved.id, reason: 'Cancelled for test')
        : saved;
  }

  test(
    'finalised and cancelled Bills are included and Drafts excluded',
    () async {
      final finalised = await createBill(token: 'finalised');
      await createBill(token: 'draft', finalise: false);
      final cancelled = await createBill(token: 'cancelled', cancel: true);

      final rows = await register.listEligibleBills('2026-27');

      expect(rows.map((row) => row.billNumber), [
        finalised.documentNumber,
        cancelled.documentNumber,
      ]);
      expect(rows.first.status, SalesRegisterBillStatus.finalised);
      expect(rows.last.status, SalesRegisterBillStatus.cancelled);
      expect(await register.countEligibleBills('2026-27'), 2);
    },
  );

  test('cancelled Bills retain original persisted financial values', () async {
    final cancelled = await createBill(
      token: 'cancelled-values',
      cancel: true,
      rate: '31.25',
    );

    final row = (await register.listEligibleBills('2026-27')).single;

    expect(row.ratePaisePerUnit, 3125);
    expect(row.taxableAmountPaise, cancelled.calculation!.taxableAmountPaise);
    expect(row.cgstPaise, cancelled.calculation!.cgstPaise);
    expect(row.sgstPaise, cancelled.calculation!.sgstPaise);
    expect(row.finalAmountPaise, cancelled.calculation!.finalAmountPaise);
  });

  test('latest Bill edit appears once after re-query', () async {
    final original = await createBill(token: 'latest-edit');
    await bills.update(
      original.id,
      BillDraft(
        billDate: DateTime.utc(2026, 9, 3),
        supplyDate: DateTime.utc(2026, 9, 4),
        dueDays: 45,
        rate: ExactRate.parse('27.75'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: 'Latest saved remark',
      ),
    );

    final rows = await register.listEligibleBills('2026-27');

    expect(rows, hasLength(1));
    expect(rows.single.ratePaisePerUnit, 2775);
    expect(rows.single.remark, isNull);
    expect((await bills.getById(original.id))!.remark, 'Latest saved remark');
    expect(
      (
        rows.single.billDate.year,
        rows.single.billDate.month,
        rows.single.billDate.day,
      ),
      (2026, 9, 3),
    );
    expect(await bills.listRevisions(original.id), hasLength(3));
  });

  test('Bills are sorted by immutable Bill number ascending', () async {
    final first = await createBill(token: 'sort-1');
    final second = await createBill(token: 'sort-2');
    final third = await createBill(token: 'sort-3');

    final rows = await register.listEligibleBills('2026-27');

    expect(rows.map((row) => row.billNumber), [
      first.documentNumber,
      second.documentNumber,
      third.documentNumber,
    ]);
  });

  test('available financial years contain only eligible Bill years', () async {
    await createBill(token: 'year-current');
    await createBill(token: 'year-old', financialYear: '2025-26');
    await createBill(
      token: 'year-draft',
      financialYear: '2024-25',
      finalise: false,
    );

    expect(await register.listAvailableFinancialYears(), [
      '2026-27',
      '2025-26',
    ]);
    expect(await register.countEligibleBills('2024-25'), 0);
  });

  test(
    'real Finalised Bill generates a parseable workbook without data mutation',
    () async {
      final bill = await createBill(token: 'read-only-export');
      final billCountBefore = await database.select(database.bills).get();
      final revisionsBefore = await database
          .select(database.billRevisions)
          .get();
      final auditBefore = await database.select(database.auditEvents).get();

      final rows = await register.listEligibleBills('2026-27');
      final bytes = const XlsxSalesRegisterWorkbookService().generate(rows);
      final archive = ZipDecoder().decodeBytes(bytes);
      final worksheet = archive.findFile('xl/worksheets/sheet1.xml');
      expect(worksheet, isNotNull);
      expect(
        () => XmlDocument.parse(utf8.decode(worksheet!.content)),
        returnsNormally,
      );
      final sheet = Excel.decodeBytes(bytes)['Sales Register'];
      expect(sheet.maxColumns, 14);
      expect(
        sheet.cell(CellIndex.indexByString('B3')).value,
        IntCellValue(bill.documentNumber),
      );
      expect(
        sheet.cell(CellIndex.indexByString('F3')).value,
        IntCellValue(rows.single.totalTaka),
      );
      final amount = sheet.cell(CellIndex.indexByString('M3')).value!;
      final amountValue = switch (amount) {
        IntCellValue(:final value) => value,
        DoubleCellValue(:final value) => value,
        _ => throw StateError('Expected numeric Bill Amount, got $amount.'),
      };
      expect(amountValue, bill.calculation!.finalAmountPaise / 100);

      expect(
        await database.select(database.bills).get(),
        hasLength(billCountBefore.length),
      );
      expect(
        await database.select(database.billRevisions).get(),
        hasLength(revisionsBefore.length),
      );
      expect(
        await database.select(database.auditEvents).get(),
        hasLength(auditBefore.length),
      );
    },
  );
}
