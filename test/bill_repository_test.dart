import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/application/bill_application_service.dart';
import 'package:dreamt_billing/features/bills/application/bill_linked_update_hook.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/bills/domain/bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill_validation_service.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/challans/application/challan_application_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/linked_bill_update_hook.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/sales_register/data/drift_sales_register_repository.dart';
import 'package:dreamt_billing/features/transactions/data/drift_document_transaction_repository.dart';
import 'package:dreamt_billing/features/transactions/domain/document_transaction.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase database;
  late DriftChallanRepository challans;
  late DriftBillRepository bills;
  late DateTime billNow;
  late int partyId;
  late int qualityId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    challans = DriftChallanRepository(
      database,
      clock: () => DateTime.utc(2026, 8, 1, 10),
    );
    billNow = DateTime(2026, 8, 1, 11);
    bills = DriftBillRepository(database, clock: () => billNow);
    partyId = (await DriftPartyRepository(database).add(validParty())).id;
    qualityId = (await DriftQualityRepository(database).list()).single.id;
  });

  tearDown(() => database.close());

  Future<Challan> savedChallan({
    String token = 'challan',
    String? remark = 'Initial Challan Remark',
    int takaCount = 2,
    String partyState = 'Gujarat',
    String partyStateCode = '24',
    int gstRateBasisPoints = 500,
    CompanySnapshot? company,
    DateTime? challanDate,
  }) {
    return challans.create(
      testChallanDraft(
        partyId: partyId,
        qualityId: qualityId,
        remarks: remark,
        takaCount: takaCount,
        partyState: partyState,
        partyStateCode: partyStateCode,
        gstRateBasisPoints: gstRateBasisPoints,
        company: company,
        challanDate: challanDate,
      ),
      saveToken: token,
    );
  }

  BillDraft billDraft({
    String rate = '26.50',
    String remark = 'Independent Bill Remark',
    String stateCode = '24',
    int dueDays = 30,
  }) {
    return BillDraft(
      billDate: DateTime.utc(2026, 8, 2),
      supplyDate: DateTime.utc(2026, 8, 3),
      dueDays: dueDays,
      rate: ExactRate.parse(rate),
      placeOfSupplyState: stateCode == '24' ? 'Gujarat' : 'Maharashtra',
      placeOfSupplyStateCode: stateCode,
      remark: remark,
    );
  }

  test(
    'only a saved non-cancelled Challan creates one idempotent Bill',
    () async {
      final challan = await savedChallan();
      final first = await bills.getOrCreateDraft(challan);
      final repeated = await bills.getOrCreateDraft(challan);

      expect(repeated.id, first.id);
      expect(first.challanId, challan.id);
      expect(first.documentNumber, challan.documentNumber);
      expect(first.financialYear, challan.financialYear);
      expect(await database.select(database.bills).get(), hasLength(1));

      final cancelled = await challans.cancel(
        (await savedChallan(token: 'cancel')).id,
        reason: 'Test cancellation',
      );
      expect(
        () => bills.getOrCreateDraft(cancelled),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'new Bill uses local today, keeps Supply Date, and derives Due Date',
    () async {
      billNow = DateTime(2026, 8, 2, 0, 30);
      final challan = await savedChallan(
        challanDate: DateTime.utc(2026, 7, 15),
      );
      final created = await bills.getOrCreateDraft(challan);

      expect(created.billDate.toUtc(), DateTime.utc(2026, 8, 2));
      expect(created.supplyDate, challan.challanDate);
      expect(created.dueDays, 0);
      expect(created.dueDate.toUtc(), DateTime.utc(2026, 8, 2));
      expect(created.financialYear, challan.financialYear);
      expect(created.documentNumber, challan.documentNumber);
      expect(created.remark, isNull);
      expect(created.party.partyName, challan.party.partyName);
      expect(created.quality.hsnSac, challan.quality.hsnSac);

      final saved = await bills.saveDraft(created.id, billDraft());
      final resumed = await bills.getOrCreateDraft(challan);
      expect(resumed.id, created.id);
      expect(saved.dueDate.toUtc(), DateTime.utc(2026, 9, 1));
      expect(resumed.rate!.paisePerMetre, 2650);
      expect(resumed.remark, 'Independent Bill Remark');
      expect(
        (await challans.getById(challan.id))!.remarks,
        'Initial Challan Remark',
      );
      expect(saved.currentRevision, 2);
    },
  );

  test('reopening an existing Bill preserves its saved Bill Date', () async {
    billNow = DateTime(2026, 8, 2, 9);
    final challan = await savedChallan(token: 'reopen-date');
    final created = await bills.getOrCreateDraft(challan);

    billNow = DateTime(2026, 9, 10, 9);
    final reopened = await bills.getOrCreateDraft(challan);

    expect(reopened.id, created.id);
    expect(reopened.billDate.toUtc(), DateTime.utc(2026, 8, 2));
    expect(reopened.currentRevision, created.currentRevision);
  });

  test('finalisation is atomic, exact and idempotent', () async {
    final challan = await savedChallan();
    final draft = await bills.getOrCreateDraft(challan);
    final finalised = await bills.finalise(draft.id, billDraft());
    final repeated = await bills.finalise(draft.id, billDraft());

    expect(finalised.status, BillStatus.finalised);
    expect(repeated.currentRevision, finalised.currentRevision);
    expect(finalised.calculation, isNotNull);
    expect(finalised.quality.gstRateBasisPoints, 500);
    expect(finalised.calculation!.cgstPaise, 245);
    expect(finalised.calculation!.sgstPaise, 245);
    expect(finalised.calculation!.igstPaise, 0);
    expect((await challans.getById(challan.id))!.status, ChallanStatus.billed);
    expect(await bills.listRevisions(finalised.id), hasLength(2));
  });

  test('interstate Bill cannot be created or finalised', () async {
    final interstateChallan = await savedChallan(
      token: 'interstate-create',
      partyState: 'Maharashtra',
      partyStateCode: '27',
    );

    expect(
      () => bills.getOrCreateDraft(interstateChallan),
      throwsA(
        isA<BillValidationException>().having(
          (error) => error.errors,
          'errors',
          contains('placeOfSupplyStateCode'),
        ),
      ),
    );
    expect(await database.select(database.bills).get(), isEmpty);

    final sameStateChallan = await savedChallan(token: 'interstate-finalise');
    final draft = await bills.getOrCreateDraft(sameStateChallan);
    expect(
      () => bills.finalise(draft.id, billDraft(stateCode: '27')),
      throwsA(
        isA<BillValidationException>().having(
          (error) => error.errors,
          'errors',
          contains('placeOfSupplyStateCode'),
        ),
      ),
    );
    expect((await bills.getById(draft.id))!.status, BillStatus.draft);
    expect(
      (await challans.getById(sameStateChallan.id))!.status,
      ChallanStatus.billPending,
    );
  });

  test('non-5% Quality snapshot cannot create a v1.0 Bill', () async {
    final challan = await savedChallan(
      token: 'unsupported-gst',
      gstRateBasisPoints: 1200,
    );

    expect(
      () => bills.getOrCreateDraft(challan),
      throwsA(
        isA<BillValidationException>().having(
          (error) => error.errors,
          'errors',
          contains('gstRate'),
        ),
      ),
    );
    expect(await database.select(database.bills).get(), isEmpty);
  });

  test('unsupported legacy IGST values are rejected without rewrite', () async {
    final challan = await savedChallan(token: 'legacy-igst');
    final draft = await bills.getOrCreateDraft(challan);
    final finalised = await bills.finalise(draft.id, billDraft());
    final originalTax = finalised.calculation!.totalTaxPaise;

    await database.customStatement(
      '''
      UPDATE bills
      SET cgst_paise = 0, sgst_paise = 0, igst_paise = ?
      WHERE id = ?
      ''',
      [originalTax, finalised.id],
    );

    expect(
      () => bills.update(finalised.id, billDraft(rate: '27.00')),
      throwsA(
        isA<BillValidationException>().having(
          (error) => error.errors,
          'errors',
          contains('taxCalculation'),
        ),
      ),
    );

    final preserved = (await bills.getById(finalised.id))!;
    expect(preserved.rate!.paisePerMetre, 2650);
    expect(preserved.calculation!.cgstPaise, 0);
    expect(preserved.calculation!.sgstPaise, 0);
    expect(preserved.calculation!.igstPaise, originalTax);
    expect(preserved.currentRevision, finalised.currentRevision);
    expect(await bills.listRevisions(finalised.id), hasLength(2));
  });

  test('finalised edit keeps number and saves immutable revision', () async {
    final challan = await savedChallan();
    final created = await bills.getOrCreateDraft(challan);
    final finalised = await bills.finalise(created.id, billDraft());
    final edited = await bills.update(
      finalised.id,
      billDraft(rate: '27.25', dueDays: 45),
    );

    expect(edited.documentNumber, challan.documentNumber);
    expect(edited.rate!.paisePerMetre, 2725);
    expect(edited.dueDays, 45);
    expect(edited.currentRevision, finalised.currentRevision + 1);
    expect(await bills.listRevisions(edited.id), hasLength(3));
  });

  test(
    'linked cancellation preserves values, numbers, revisions and audit',
    () async {
      final challan = await savedChallan();
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());
      final cancelled = await bills.cancel(
        finalised.id,
        reason: 'Client request',
      );

      expect(cancelled.status, BillStatus.cancelled);
      expect(cancelled.documentNumber, challan.documentNumber);
      expect(cancelled.calculation, isNotNull);
      expect(
        cancelled.calculation?.finalAmountPaise,
        finalised.calculation?.finalAmountPaise,
      );
      expect(cancelled.rate?.paisePerMetre, finalised.rate?.paisePerMetre);
      expect(cancelled.remark, finalised.remark);
      expect(cancelled.currentRevision, finalised.currentRevision + 1);
      expect(cancelled.cancellationReason, 'Client request');
      expect(await database.select(database.bills).get(), hasLength(1));
      final cancelledChallan = (await challans.getById(challan.id))!;
      expect(cancelledChallan.status, ChallanStatus.cancelled);
      expect(cancelledChallan.documentNumber, challan.documentNumber);
      expect(cancelledChallan.party.partyName, challan.party.partyName);
      expect(cancelledChallan.takaEntries, hasLength(challan.totalTaka));
      expect(cancelledChallan.remarks, challan.remarks);
      expect(
        cancelledChallan.takaEntries.map((entry) => entry.takaNumber),
        challan.takaEntries.map((entry) => entry.takaNumber),
      );
      expect(cancelledChallan.currentRevision, challan.currentRevision + 1);
      expect(cancelledChallan.cancellationReason, 'Client request');
      expect(await bills.listRevisions(cancelled.id), hasLength(3));
      expect(await challans.listRevisions(challan.id), hasLength(2));
      expect(
        (await bills.listRevisions(
          cancelled.id,
        )).map((revision) => revision.eventType),
        ['cancelled', 'finalised', 'draft_created'],
      );
      expect(
        (await challans.listRevisions(
          challan.id,
        )).map((revision) => revision.eventType),
        ['cancelled', 'created'],
      );
      final auditEvents = (await database.select(database.auditEvents).get())
          .map((event) => event.eventType);
      expect(auditEvents, containsAll(['bill_cancelled', 'challan_cancelled']));
      expect(
        () => bills.getOrCreateDraft(cancelledChallan),
        throwsA(isA<StateError>()),
      );
      expect(await database.select(database.bills).get(), hasLength(1));
      final next = await savedChallan(token: 'after-linked-cancel');
      expect(next.documentNumber, challan.documentNumber + 1);
    },
  );

  test(
    'cancelling a Challan with a linked finalised Bill cancels both',
    () async {
      final challan = await savedChallan();
      final draft = await bills.getOrCreateDraft(challan);
      await bills.finalise(draft.id, billDraft());

      final cancelledChallan = await challans.cancel(
        challan.id,
        reason: 'Transaction cancelled',
      );
      final cancelledBill = (await bills.getById(draft.id))!;

      expect(cancelledChallan.status, ChallanStatus.cancelled);
      expect(cancelledBill.status, BillStatus.cancelled);
      expect(cancelledChallan.documentNumber, challan.documentNumber);
      expect(cancelledBill.documentNumber, draft.documentNumber);
    },
  );

  test('linked cancellation rolls back completely on forced failure', () async {
    final challan = await savedChallan(token: 'cancel-failure');
    final draft = await bills.getOrCreateDraft(challan);
    final finalised = await bills.finalise(draft.id, billDraft());
    final challanRevisionCount = (await challans.listRevisions(
      challan.id,
    )).length;
    final billRevisionCount = (await bills.listRevisions(finalised.id)).length;
    final auditCount =
        (await database.select(database.auditEvents).get()).length;
    await database.customStatement('''
      CREATE TRIGGER fail_challan_cancellation
      BEFORE UPDATE OF status ON challans
      WHEN NEW.status = 'cancelled'
      BEGIN
        SELECT RAISE(ABORT, 'forced cancellation failure');
      END
    ''');

    expect(
      () => bills.cancel(finalised.id, reason: 'Must roll back'),
      throwsA(anything),
    );

    final preservedChallan = (await challans.getById(challan.id))!;
    final preservedBill = (await bills.getById(finalised.id))!;
    expect(preservedChallan.status, ChallanStatus.billed);
    expect(preservedBill.status, BillStatus.finalised);
    expect(preservedChallan.currentRevision, challan.currentRevision);
    expect(preservedBill.currentRevision, finalised.currentRevision);
    expect(
      await challans.listRevisions(challan.id),
      hasLength(challanRevisionCount),
    );
    expect(
      await bills.listRevisions(finalised.id),
      hasLength(billRevisionCount),
    );
    expect(
      await database.select(database.auditEvents).get(),
      hasLength(auditCount),
    );
  });

  test(
    'cancellation rejects an empty reason without changing either record',
    () async {
      final challan = await savedChallan(token: 'missing-cancel-reason');
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());

      expect(
        () => bills.cancel(finalised.id, reason: '   '),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        (await challans.getById(challan.id))!.status,
        ChallanStatus.billed,
      );
      expect((await bills.getById(finalised.id))!.status, BillStatus.finalised);
    },
  );

  test(
    'cancelled PDF metadata replaces active current revisions for both documents',
    () async {
      final challan = await savedChallan(token: 'cancelled-pdf-current');
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());
      await challans.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: 'active-challan.pdf',
        contentSha256: ''.padLeft(64, 'a'),
      );
      await bills.recordGeneratedPdf(
        billId: finalised.id,
        challanId: challan.id,
        revisionNumber: finalised.currentRevision,
        filePath: 'active-bill.pdf',
        contentSha256: ''.padLeft(64, 'b'),
      );
      final billPdf = _RecordingBillPdfService();
      final challanPdf = _RecordingChallanPdfService();
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: challanPdf,
        linkedBillUpdateHook: BillLinkedUpdateHook(
          repository: bills,
          pdfService: billPdf,
        ),
      );

      final outcome = await service.cancel(
        challan.id,
        reason: 'Customer cancelled order',
      );
      final cancelledBill = (await bills.getById(finalised.id))!;
      final challanCurrentPdf = await challans.getCurrentPdf(challan.id);
      final billCurrentPdf = await bills.getCurrentPdf(finalised.id);

      expect(outcome.challan.status, ChallanStatus.cancelled);
      expect(cancelledBill.status, BillStatus.cancelled);
      expect(
        challanPdf.generatedChallans.single.status,
        ChallanStatus.cancelled,
      );
      expect(billPdf.generatedBills.single.status, BillStatus.cancelled);
      expect(
        challanCurrentPdf!.revisionNumber,
        outcome.challan.currentRevision,
      );
      expect(billCurrentPdf!.revisionNumber, cancelledBill.currentRevision);
      expect(challanCurrentPdf.filePath, isNot('active-challan.pdf'));
      expect(billCurrentPdf.filePath, isNot('active-bill.pdf'));
      final activeRows = await (database.select(
        database.generatedDocuments,
      )..where((row) => row.isCurrent.equals(true))).get();
      expect(activeRows, hasLength(2));
    },
  );

  test(
    'failed cancelled PDF regeneration leaves old active PDFs non-current',
    () async {
      final challan = await savedChallan(token: 'cancelled-pdf-failure');
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());
      await challans.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: 'old-active-challan.pdf',
        contentSha256: ''.padLeft(64, 'c'),
      );
      await bills.recordGeneratedPdf(
        billId: finalised.id,
        challanId: challan.id,
        revisionNumber: finalised.currentRevision,
        filePath: 'old-active-bill.pdf',
        contentSha256: ''.padLeft(64, 'd'),
      );
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: _FailingChallanPdfService(),
        linkedBillUpdateHook: BillLinkedUpdateHook(
          repository: bills,
          pdfService: _FailingBillPdfService(),
        ),
      );

      final outcome = await service.cancel(
        challan.id,
        reason: 'Cancellation survives PDF failure',
      );

      expect(outcome.challan.status, ChallanStatus.cancelled);
      expect(outcome.pdfError, isNotNull);
      expect(outcome.linkedBillPdfError, isNotNull);
      expect((await bills.getById(finalised.id))!.status, BillStatus.cancelled);
      expect(await challans.getCurrentPdf(challan.id), isNull);
      expect(await bills.getCurrentPdf(finalised.id), isNull);
      expect(
        await (database.select(
          database.generatedDocuments,
        )..where((row) => row.isCurrent.equals(true))).get(),
        isEmpty,
      );
    },
  );

  test(
    'regression: cancelling a Bill cannot leave its Challan billed',
    () async {
      final challan = await savedChallan();
      final bill = await bills.getOrCreateDraft(challan);
      await bills.finalise(bill.id, billDraft());

      await bills.cancel(bill.id, reason: 'Regression test');

      expect((await bills.getById(bill.id))!.status, BillStatus.cancelled);
      expect(
        (await challans.getById(challan.id))!.status,
        ChallanStatus.cancelled,
      );
    },
  );

  test(
    'linked Challan edit atomically syncs Party and derived Place of Supply',
    () async {
      final challan = await savedChallan(takaCount: 2);
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(
        draft.id,
        billDraft(remark: 'Keep this Bill Remark'),
      );
      final originalAmount = finalised.calculation!.finalAmountPaise;
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: _RecordingChallanPdfService(),
        linkedBillUpdateHook: BillLinkedUpdateHook(
          repository: bills,
          pdfService: _RecordingBillPdfService(),
        ),
      );

      final outcome = await service.saveEdit(
        challan.id,
        testChallanDraft(
          partyId: partyId,
          qualityId: qualityId,
          takaCount: 4,
          partyName: 'Updated Linked Party',
          qualityName: 'Updated Linked Quality',
          remarks: 'Changed Challan Remark',
          broker: const BrokerSnapshot(
            brokerId: null,
            brokerName: 'Updated Broker Snapshot',
          ),
          partyState: 'Gujarat',
          partyStateCode: '24',
        ),
      );
      final synced = (await bills.getByChallanId(challan.id))!;

      expect(outcome.challan.party.partyName, 'Updated Linked Party');
      expect(synced.party.partyName, 'Updated Linked Party');
      expect(synced.broker.brokerName, 'Updated Broker Snapshot');
      expect(synced.quality.qualityName, 'Updated Linked Quality');
      expect(synced.placeOfSupplyState, 'Gujarat');
      expect(synced.placeOfSupplyStateCode, '24');
      expect(synced.totalTaka, 4);
      expect(synced.rate!.paisePerMetre, 2650);
      expect(synced.remark, 'Keep this Bill Remark');
      expect(synced.calculation!.finalAmountPaise, isNot(originalAmount));
      expect(synced.documentNumber, challan.documentNumber);
    },
  );

  test(
    'incompatible Party change rolls back linked Challan and Bill revisions',
    () async {
      final challan = await savedChallan(token: 'invalid-linked-party');
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());
      final challanRevisionCount = (await challans.listRevisions(
        challan.id,
      )).length;
      final billRevisionCount = (await bills.listRevisions(
        finalised.id,
      )).length;
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: _RecordingChallanPdfService(),
        linkedBillUpdateHook: BillLinkedUpdateHook(
          repository: bills,
          pdfService: _RecordingBillPdfService(),
        ),
      );

      expect(
        () => service.saveEdit(
          challan.id,
          testChallanDraft(
            partyId: partyId,
            qualityId: qualityId,
            partyName: 'Interstate Party',
            partyState: 'Maharashtra',
            partyStateCode: '27',
          ),
        ),
        throwsA(isA<BillValidationException>()),
      );

      final preservedChallan = (await challans.getById(challan.id))!;
      final preservedBill = (await bills.getById(finalised.id))!;
      expect(preservedChallan.party.partyName, challan.party.partyName);
      expect(preservedChallan.currentRevision, challan.currentRevision);
      expect(preservedBill.party.partyName, finalised.party.partyName);
      expect(preservedBill.placeOfSupplyState, 'Gujarat');
      expect(preservedBill.placeOfSupplyStateCode, '24');
      expect(preservedBill.currentRevision, finalised.currentRevision);
      expect(
        await challans.listRevisions(challan.id),
        hasLength(challanRevisionCount),
      );
      expect(
        await bills.listRevisions(finalised.id),
        hasLength(billRevisionCount),
      );
    },
  );

  test(
    'forced linked synchronization failure rolls back both documents',
    () async {
      final challan = await savedChallan(token: 'forced-sync-failure');
      final draft = await bills.getOrCreateDraft(challan);
      final finalised = await bills.finalise(draft.id, billDraft());
      final challanRevisionCount = (await challans.listRevisions(
        challan.id,
      )).length;
      final billRevisionCount = (await bills.listRevisions(
        finalised.id,
      )).length;
      final realHook = BillLinkedUpdateHook(
        repository: bills,
        pdfService: _RecordingBillPdfService(),
      );
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: _RecordingChallanPdfService(),
        linkedBillUpdateHook: _FailAfterSynchronizingHook(realHook),
      );

      expect(
        () => service.saveEdit(
          challan.id,
          testChallanDraft(
            partyId: partyId,
            qualityId: qualityId,
            partyName: 'Must Roll Back',
            takaCount: 5,
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final preservedChallan = (await challans.getById(challan.id))!;
      final preservedBill = (await bills.getById(finalised.id))!;
      expect(preservedChallan.party.partyName, challan.party.partyName);
      expect(preservedChallan.totalTaka, challan.totalTaka);
      expect(preservedChallan.currentRevision, challan.currentRevision);
      expect(preservedBill.party.partyName, finalised.party.partyName);
      expect(preservedBill.totalTaka, finalised.totalTaka);
      expect(preservedBill.currentRevision, finalised.currentRevision);
      expect(
        await challans.listRevisions(challan.id),
        hasLength(challanRevisionCount),
      );
      expect(
        await bills.listRevisions(finalised.id),
        hasLength(billRevisionCount),
      );
    },
  );

  test(
    'Transactions and History project one logical row through all states',
    () async {
      final projection = DriftDocumentTransactionRepository(challans, bills);
      final challan = await savedChallan();
      expect(
        (await projection.listForFinancialYear('2026-27')).single.status,
        DocumentTransactionStatus.billPending,
      );

      final bill = await bills.getOrCreateDraft(challan);
      var row = (await projection.listHistory()).single;
      expect(row.status, DocumentTransactionStatus.billDraft);
      expect(row.sourceId, challan.id);

      await bills.finalise(bill.id, billDraft());
      row = (await projection.listHistory(
        query: '${challan.documentNumber}',
      )).single;
      expect(row.status, DocumentTransactionStatus.billed);
      expect(row.bill!.challanId, row.challan.id);
      expect(await projection.listHistory(), hasLength(1));

      await bills.cancel(bill.id, reason: 'History test');
      expect(
        (await projection.listHistory(
          status: DocumentTransactionStatus.cancelled,
        )).single.sourceId,
        challan.id,
      );
    },
  );

  test(
    'Transactions and export keep three distinct current rows after revisions',
    () async {
      final transactions = DriftDocumentTransactionRepository(challans, bills);
      final salesRegister = DriftSalesRegisterRepository(database);
      final finalisedBills = <Bill>[];

      for (var index = 1; index <= 3; index++) {
        final challan = await savedChallan(token: 'three-transactions-$index');
        final draft = await bills.getOrCreateDraft(challan);
        finalisedBills.add(
          await bills.finalise(
            draft.id,
            billDraft(remark: 'Bill $index current revision'),
          ),
        );
      }

      final revised = await bills.update(
        finalisedBills.first.id,
        billDraft(rate: '27.75', remark: 'Latest revised Bill'),
      );
      final cancelled = await bills.cancel(
        finalisedBills.last.id,
        reason: 'Latest cancellation',
      );

      final rows = await transactions.listForFinancialYear('2026-27');

      expect(rows, hasLength(3));
      expect(rows.map((row) => row.sourceId).toSet(), hasLength(3));
      expect(rows.map((row) => row.documentNumber).toSet(), hasLength(3));
      expect(
        rows.singleWhere((row) => row.bill?.id == revised.id).bill?.remark,
        'Latest revised Bill',
      );
      expect(
        rows
            .singleWhere((row) => row.bill?.id == revised.id)
            .bill
            ?.currentRevision,
        revised.currentRevision,
      );
      expect(
        rows.singleWhere((row) => row.bill?.id == cancelled.id).status,
        DocumentTransactionStatus.cancelled,
      );
      expect(
        rows
            .singleWhere((row) => row.bill?.id == cancelled.id)
            .bill
            ?.currentRevision,
        cancelled.currentRevision,
      );
      expect(await bills.listRevisions(revised.id), hasLength(3));
      expect(await bills.listRevisions(cancelled.id), hasLength(3));
      expect(await salesRegister.countEligibleBills('2026-27'), 3);
      expect(await salesRegister.listEligibleBills('2026-27'), hasLength(3));
    },
  );

  test('database constraints reject second Bill for one Challan', () async {
    final challan = await savedChallan();
    final first = await bills.getOrCreateDraft(challan);
    final row = await (database.select(
      database.bills,
    )..where((item) => item.id.equals(first.id))).getSingle();
    expect(
      () => database
          .into(database.bills)
          .insert(
            BillsCompanion.insert(
              challanId: challan.id,
              financialYear: challan.financialYear,
              documentNumber: challan.documentNumber,
              status: BillStatus.draft.storageValue,
              companyProfileVersionId: 1,
              companySnapshotJson: row.companySnapshotJson,
              normalizedPartyName: 'duplicate',
              partySnapshotJson: row.partySnapshotJson,
              qualitySnapshotJson: row.qualitySnapshotJson,
              challanDate: challan.challanDate,
              totalTaka: challan.totalTaka,
              totalMetresHundredths: challan.totalMetresHundredths,
              billDate: challan.challanDate,
              supplyDate: challan.challanDate,
              dueDays: 0,
              dueDate: challan.challanDate,
              placeOfSupplyState: 'Gujarat',
              placeOfSupplyStateCode: '24',
              createdAt: DateTime.utc(2026),
              updatedAt: DateTime.utc(2026),
            ),
          ),
      throwsA(anything),
    );
  });

  test('PDF failure never discards a finalised Bill', () async {
    final challan = await savedChallan();
    final draft = await bills.getOrCreateDraft(challan);
    final service = BillApplicationService(
      repository: bills,
      pdfService: _FailingBillPdfService(),
    );
    final outcome = await service.finalise(draft.id, billDraft());

    expect(outcome.pdfGenerated, isFalse);
    expect(outcome.bill.status, BillStatus.finalised);
    expect((await bills.getById(draft.id))!.status, BillStatus.finalised);
  });

  test('finalisation and finalised edit regenerate traceable PDFs', () async {
    final challan = await savedChallan();
    final draft = await bills.getOrCreateDraft(challan);
    final pdf = _RecordingBillPdfService();
    final service = BillApplicationService(repository: bills, pdfService: pdf);
    final finalised = await service.finalise(draft.id, billDraft());
    final edited = await service.saveEdit(draft.id, billDraft(rate: '27.00'));

    expect(pdf.revisions, [
      finalised.bill.currentRevision,
      edited.bill.currentRevision,
    ]);
    final records = await (database.select(
      database.generatedDocuments,
    )..where((row) => row.documentType.equals('bill_pdf'))).get();
    expect(records, hasLength(2));
    expect(records.where((row) => row.isCurrent), hasLength(1));
  });

  test(
    'current regeneration reloads rate 65 and preserves the original company snapshot',
    () async {
      final profiles = DriftBusinessProfileRepository(database);
      final originalProfile = await profiles.completeInitialSetup(
        validBusinessProfile(
          legalBusinessName: 'Demo Textile Traders',
          displayName: 'Demo Textile Traders',
        ),
      );
      final challan = await savedChallan(
        company: CompanySnapshot.fromProfile(originalProfile),
      );
      final draft = await bills.getOrCreateDraft(challan);
      final pdf = _RecordingBillPdfService();
      final service = BillApplicationService(
        repository: bills,
        pdfService: pdf,
      );
      await service.finalise(draft.id, billDraft(rate: '55.00'));
      final edited = await service.saveEdit(draft.id, billDraft(rate: '65.00'));
      await profiles.createNewVersion(
        validBusinessProfile(
          legalBusinessName: 'Demo Tex',
          displayName: 'Demo Tex',
        ),
      );
      final revisionSnapshotsBefore = (await bills.listRevisions(
        draft.id,
      )).map((revision) => revision.snapshotJson).toList();
      pdf.revisions.clear();
      pdf.generatedBills.clear();

      final regenerated = await service.regeneratePdf(draft.id);

      expect(regenerated.pdfGenerated, isTrue);
      expect(pdf.revisions, [edited.bill.currentRevision]);
      expect(pdf.generatedBills.single.rate!.formatted, '65.00');
      expect(
        pdf.generatedBills.single.calculation!.finalAmountPaise,
        edited.bill.calculation!.finalAmountPaise,
      );
      expect(
        pdf.generatedBills.single.company.legalBusinessName,
        'Demo Textile Traders',
      );
      expect(
        pdf.generatedBills.single.company.displayName,
        'Demo Textile Traders',
      );
      expect((await profiles.getActive())!.data.displayName, 'Demo Tex');
      expect(regenerated.bill.documentNumber, edited.bill.documentNumber);
      expect(
        (await bills.listRevisions(
          draft.id,
        )).map((revision) => revision.snapshotJson),
        revisionSnapshotsBefore,
      );
    },
  );

  test(
    'linked finalised Bill and Challan PDFs both regenerate after edit',
    () async {
      final challan = await savedChallan();
      final draft = await bills.getOrCreateDraft(challan);
      await bills.finalise(draft.id, billDraft());
      final billPdf = _RecordingBillPdfService();
      final challanPdf = _RecordingChallanPdfService();
      final service = ChallanApplicationService(
        repository: challans,
        pdfService: challanPdf,
        linkedBillUpdateHook: BillLinkedUpdateHook(
          repository: bills,
          pdfService: billPdf,
        ),
      );
      final outcome = await service.saveEdit(
        challan.id,
        testChallanDraft(partyId: partyId, qualityId: qualityId, takaCount: 3),
      );

      expect(outcome.linkedBillPdfError, isNull);
      expect(challanPdf.revisions, [2]);
      expect(billPdf.revisions, [3]);
      final types = (await database.select(database.generatedDocuments).get())
          .map((row) => row.documentType);
      expect(types, containsAll({'challan_pdf', 'bill_pdf'}));
    },
  );
}

class _FailingBillPdfService implements BillPdfService {
  @override
  Future<Uint8List> buildPdf(Bill bill) {
    throw const FileSystemException('Synthetic Bill PDF failure');
  }

  @override
  Future<GeneratedBillPdf> generateAndSave(Bill bill) {
    throw const FileSystemException('Synthetic Bill PDF failure');
  }
}

class _RecordingBillPdfService implements BillPdfService {
  final revisions = <int>[];
  final generatedBills = <Bill>[];

  @override
  Future<Uint8List> buildPdf(Bill bill) async =>
      Uint8List.fromList([bill.currentRevision]);

  @override
  Future<GeneratedBillPdf> generateAndSave(Bill bill) async {
    revisions.add(bill.currentRevision);
    generatedBills.add(bill);
    return GeneratedBillPdf(
      filePath: 'bill-r${bill.currentRevision}.pdf',
      contentSha256: '${bill.currentRevision}'.padLeft(64, '0'),
      bytes: await buildPdf(bill),
    );
  }
}

class _RecordingChallanPdfService implements ChallanPdfService {
  final revisions = <int>[];
  final generatedChallans = <Challan>[];

  @override
  Future<Uint8List> buildPdf(Challan challan) async =>
      Uint8List.fromList([challan.currentRevision]);

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async {
    revisions.add(challan.currentRevision);
    generatedChallans.add(challan);
    return GeneratedChallanPdf(
      filePath: 'challan-r${challan.currentRevision}.pdf',
      contentSha256: '${challan.currentRevision}'.padLeft(64, '0'),
      bytes: await buildPdf(challan),
    );
  }
}

class _FailingChallanPdfService implements ChallanPdfService {
  @override
  Future<Uint8List> buildPdf(Challan challan) {
    throw const FileSystemException('Synthetic Challan PDF failure');
  }

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) {
    throw const FileSystemException('Synthetic Challan PDF failure');
  }
}

class _FailAfterSynchronizingHook implements LinkedBillUpdateHook {
  _FailAfterSynchronizingHook(this.delegate);

  final LinkedBillUpdateHook delegate;

  @override
  Future<LinkedBillUpdateOutcome> synchronizeForChallanEdit(
    Challan challan,
  ) async {
    await delegate.synchronizeForChallanEdit(challan);
    throw StateError('Synthetic linked synchronization failure');
  }

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterChallanEdit(Challan challan) =>
      delegate.regenerateAfterChallanEdit(challan);

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterCancellation(
    Challan challan,
  ) => delegate.regenerateAfterCancellation(challan);
}
