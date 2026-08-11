import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../challans/data/drift_challan_repository.dart';
import '../../challans/domain/challan.dart';
import '../domain/bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/bill_repository.dart';
import '../domain/bill_validation_service.dart';

class DriftBillRepository implements BillRepository {
  DriftBillRepository(
    this._database, {
    BillCalculator calculator = const BillCalculator(),
    BillValidationService validationService = const BillValidationService(),
    DateTime Function()? clock,
  }) : _calculator = calculator,
       _validationService = validationService,
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final BillCalculator _calculator;
  final BillValidationService _validationService;
  final DateTime Function() _clock;

  @override
  Future<Bill> getOrCreateDraft(Challan challan) async {
    if (challan.status == ChallanStatus.cancelled) {
      throw StateError('A cancelled Challan cannot create a Bill.');
    }
    final existing = await getByChallanId(challan.id);
    if (existing != null) return existing;

    final placeOfSupply = _placeOfSupply(challan, challan.company);
    final taxErrors = _validationService.validateV1TaxPolicy(
      gstRateBasisPoints: challan.quality.gstRateBasisPoints,
      sellerStateCode: challan.company.stateCode,
      placeOfSupplyStateCode: placeOfSupply.stateCode,
    );
    if (taxErrors.isNotEmpty) throw BillValidationException(taxErrors);

    try {
      return await _database.transaction(() async {
        final raced = await getByChallanId(challan.id);
        if (raced != null) return raced;
        final localNow = _clock();
        final now = localNow.toUtc();
        final billDate = _date(localNow);
        final company = await _enrichLegacyCompany(challan.company);
        final id = await _database
            .into(_database.bills)
            .insert(
              BillsCompanion.insert(
                challanId: challan.id,
                financialYear: challan.financialYear,
                documentNumber: challan.documentNumber,
                status: BillStatus.draft.storageValue,
                companyProfileVersionId: company.profileVersionId,
                companySnapshotJson: jsonEncode(company.toJson()),
                partyId: Value(challan.partyId),
                normalizedPartyName: _normalize(challan.party.partyName),
                partySnapshotJson: jsonEncode(challan.party.toJson()),
                brokerId: Value(challan.broker.brokerId),
                brokerNameSnapshot: Value(challan.broker.brokerName),
                qualityId: Value(challan.quality.qualityId),
                qualitySnapshotJson: jsonEncode(challan.quality.toJson()),
                challanDate: _date(challan.challanDate),
                totalTaka: challan.totalTaka,
                totalMetresHundredths: challan.totalMetresHundredths,
                billDate: billDate,
                supplyDate: _date(challan.challanDate),
                dueDays: 0,
                dueDate: billDate,
                placeOfSupplyState: placeOfSupply.state,
                placeOfSupplyStateCode: placeOfSupply.stateCode,
                createdAt: now,
                updatedAt: now,
              ),
            );
        final bill = (await getById(id))!;
        await _insertRevision(bill, 'draft_created', now);
        await _audit('bill_draft_created', bill, now);
        return bill;
      });
    } on Object {
      final raced = await getByChallanId(challan.id);
      if (raced != null) return raced;
      rethrow;
    }
  }

  @override
  Future<Bill?> getById(int id) async {
    final row = await (_database.select(
      _database.bills,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<Bill?> getByChallanId(int challanId) async {
    final row = await (_database.select(
      _database.bills,
    )..where((item) => item.challanId.equals(challanId))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<Bill> saveDraft(int id, BillDraft raw) {
    return _save(id, raw, mode: _SaveMode.draft);
  }

  @override
  Future<Bill> finalise(int id, BillDraft raw) {
    return _save(id, raw, mode: _SaveMode.finalise);
  }

  @override
  Future<Bill> update(int id, BillDraft raw) {
    return _save(id, raw, mode: _SaveMode.update);
  }

  Future<Bill> _save(int id, BillDraft raw, {required _SaveMode mode}) async {
    final draft = raw.normalized();
    return _database.transaction(() async {
      final existing = await getById(id);
      if (existing == null) throw StateError('Bill $id was not found.');
      if (existing.status == BillStatus.cancelled) {
        throw StateError('A cancelled Bill cannot be edited or finalised.');
      }
      if (mode == _SaveMode.draft && existing.status != BillStatus.draft) {
        throw StateError('A finalised Bill must use the confirmed edit flow.');
      }
      final errors = _validationService.validatePersistedTaxPolicy(existing);
      errors.addAll(
        mode == _SaveMode.finalise
            ? _validationService.validateForFinalisation(
                draft,
                gstRateBasisPoints: existing.quality.gstRateBasisPoints,
                sellerStateCode: existing.company.stateCode,
              )
            : _validationService.validateForSave(
                draft,
                gstRateBasisPoints: existing.quality.gstRateBasisPoints,
                sellerStateCode: existing.company.stateCode,
              ),
      );
      if (errors.isNotEmpty) throw BillValidationException(errors);
      if (mode == _SaveMode.finalise &&
          existing.status == BillStatus.finalised) {
        return existing;
      }

      final rate = draft.rate;
      final calculation = rate == null
          ? null
          : _calculate(existing, rate, draft.placeOfSupplyStateCode);
      if (mode == _SaveMode.finalise && calculation == null) {
        throw StateError('A Rate is required before finalising the Bill.');
      }
      final now = _clock().toUtc();
      final revision = existing.currentRevision + 1;
      final status = mode == _SaveMode.finalise
          ? BillStatus.finalised
          : existing.status;
      await (_database.update(
        _database.bills,
      )..where((item) => item.id.equals(id))).write(
        BillsCompanion(
          status: Value(status.storageValue),
          currentRevision: Value(revision),
          billDate: Value(draft.billDate),
          supplyDate: Value(draft.supplyDate),
          dueDays: Value(draft.dueDays),
          dueDate: Value(draft.dueDate),
          ratePaisePerMetre: Value(rate?.paisePerMetre),
          placeOfSupplyState: Value(draft.placeOfSupplyState),
          placeOfSupplyStateCode: Value(draft.placeOfSupplyStateCode),
          billRemark: Value(_clean(draft.remark)),
          taxableAmountPaise: Value(calculation?.taxableAmountPaise),
          cgstPaise: Value(calculation?.cgstPaise),
          sgstPaise: Value(calculation?.sgstPaise),
          igstPaise: Value(calculation?.igstPaise),
          preRoundTotalPaise: Value(calculation?.preRoundTotalPaise),
          roundOffPaise: Value(calculation?.roundOffPaise),
          finalAmountPaise: Value(calculation?.finalAmountPaise),
          amountInWords: Value(calculation?.amountInWords),
          saleAverageRateMillis: Value(calculation?.saleAverageRateMillis),
          updatedAt: Value(now),
          finalisedAt: mode == _SaveMode.finalise
              ? Value(now)
              : const Value.absent(),
        ),
      );
      if (mode == _SaveMode.finalise) {
        await (_database.update(
          _database.challans,
        )..where((item) => item.id.equals(existing.challanId))).write(
          ChallansCompanion(
            status: Value(ChallanStatus.billed.storageValue),
            updatedAt: Value(now),
          ),
        );
      }
      final saved = (await getById(id))!;
      final event = switch (mode) {
        _SaveMode.draft => 'draft_saved',
        _SaveMode.finalise => 'finalised',
        _SaveMode.update =>
          saved.status == BillStatus.finalised
              ? 'finalised_bill_edited'
              : 'draft_edited',
      };
      await _insertRevision(saved, event, now);
      await _audit('bill_$event', saved, now);
      return saved;
    });
  }

  @override
  Future<Bill> cancel(int id, {String? reason}) async {
    final existing = await getById(id);
    if (existing == null) throw StateError('Bill $id was not found.');
    await DriftChallanRepository(
      _database,
      clock: _clock,
    ).cancel(existing.challanId, reason: reason);
    return (await getById(id))!;
  }

  @override
  Future<Bill?> syncFromChallan(Challan challan) async {
    return _database.transaction(() async {
      final existing = await getByChallanId(challan.id);
      if (existing == null || existing.status == BillStatus.cancelled) {
        return existing;
      }
      final now = _clock().toUtc();
      final company = await _enrichLegacyCompany(challan.company);
      final placeOfSupply = _placeOfSupply(challan, company);
      final taxErrors = _validationService.validatePersistedTaxPolicy(existing)
        ..addAll(
          _validationService.validateV1TaxPolicy(
            gstRateBasisPoints: challan.quality.gstRateBasisPoints,
            sellerStateCode: company.stateCode,
            placeOfSupplyStateCode: placeOfSupply.stateCode,
          ),
        );
      if (taxErrors.isNotEmpty) throw BillValidationException(taxErrors);
      final calculation = existing.rate == null
          ? null
          : _calculator.calculate(
              totalMetresHundredths: challan.totalMetresHundredths,
              ratePaisePerMetre: existing.rate!.paisePerMetre,
              gstRateBasisPoints: challan.quality.gstRateBasisPoints,
              sellerStateCode: company.stateCode,
              placeOfSupplyStateCode: placeOfSupply.stateCode,
            );
      await (_database.update(
        _database.bills,
      )..where((item) => item.id.equals(existing.id))).write(
        BillsCompanion(
          currentRevision: Value(existing.currentRevision + 1),
          companyProfileVersionId: Value(company.profileVersionId),
          companySnapshotJson: Value(jsonEncode(company.toJson())),
          partyId: Value(challan.partyId),
          normalizedPartyName: Value(_normalize(challan.party.partyName)),
          partySnapshotJson: Value(jsonEncode(challan.party.toJson())),
          brokerId: Value(challan.broker.brokerId),
          brokerNameSnapshot: Value(challan.broker.brokerName),
          qualityId: Value(challan.quality.qualityId),
          qualitySnapshotJson: Value(jsonEncode(challan.quality.toJson())),
          challanDate: Value(_date(challan.challanDate)),
          totalTaka: Value(challan.totalTaka),
          totalMetresHundredths: Value(challan.totalMetresHundredths),
          placeOfSupplyState: Value(placeOfSupply.state),
          placeOfSupplyStateCode: Value(placeOfSupply.stateCode),
          taxableAmountPaise: Value(calculation?.taxableAmountPaise),
          cgstPaise: Value(calculation?.cgstPaise),
          sgstPaise: Value(calculation?.sgstPaise),
          igstPaise: Value(calculation?.igstPaise),
          preRoundTotalPaise: Value(calculation?.preRoundTotalPaise),
          roundOffPaise: Value(calculation?.roundOffPaise),
          finalAmountPaise: Value(calculation?.finalAmountPaise),
          amountInWords: Value(calculation?.amountInWords),
          saleAverageRateMillis: Value(calculation?.saleAverageRateMillis),
          updatedAt: Value(now),
        ),
      );
      final synced = (await getById(existing.id))!;
      await _insertRevision(synced, 'linked_challan_updated', now);
      await _audit('bill_linked_challan_updated', synced, now);
      return synced;
    });
  }

  @override
  Future<List<BillRevision>> listRevisions(int billId) async {
    final rows =
        await (_database.select(_database.billRevisions)
              ..where((item) => item.billId.equals(billId))
              ..orderBy([(item) => OrderingTerm.desc(item.revisionNumber)]))
            .get();
    return rows
        .map(
          (row) => BillRevision(
            revisionNumber: row.revisionNumber,
            eventType: row.eventType,
            snapshotJson: row.snapshotJson,
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> recordGeneratedPdf({
    required int billId,
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  }) async {
    final now = _clock().toUtc();
    await _database.transaction(() async {
      await (_database.update(_database.generatedDocuments)..where(
            (item) =>
                item.challanId.equals(challanId) &
                item.documentType.equals('bill_pdf') &
                item.isCurrent.equals(true),
          ))
          .write(const GeneratedDocumentsCompanion(isCurrent: Value(false)));
      await _database
          .into(_database.generatedDocuments)
          .insert(
            GeneratedDocumentsCompanion.insert(
              challanId: challanId,
              revisionNumber: revisionNumber,
              documentType: 'bill_pdf',
              filePath: filePath,
              contentSha256: contentSha256,
              createdAt: now,
            ),
          );
    });
  }

  @override
  Future<BillPdfRecord?> getCurrentPdf(int billId) async {
    final billRow = await (_database.select(
      _database.bills,
    )..where((item) => item.id.equals(billId))).getSingleOrNull();
    if (billRow == null) return null;
    final row =
        await (_database.select(_database.generatedDocuments)
              ..where(
                (item) =>
                    item.challanId.equals(billRow.challanId) &
                    item.documentType.equals('bill_pdf') &
                    item.isCurrent.equals(true) &
                    item.revisionNumber.equals(billRow.currentRevision),
              )
              ..orderBy([(item) => OrderingTerm.desc(item.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null
        ? null
        : BillPdfRecord(
            filePath: row.filePath,
            contentSha256: row.contentSha256,
            revisionNumber: row.revisionNumber,
            createdAt: row.createdAt,
          );
  }

  BillCalculation _calculate(
    Bill bill,
    ExactRate rate,
    String placeOfSupplyStateCode,
  ) {
    return _calculator.calculate(
      totalMetresHundredths: bill.totalMetresHundredths,
      ratePaisePerMetre: rate.paisePerMetre,
      gstRateBasisPoints: bill.quality.gstRateBasisPoints,
      sellerStateCode: bill.company.stateCode,
      placeOfSupplyStateCode: placeOfSupplyStateCode,
    );
  }

  Future<Bill> _map(BillRow row) async {
    final pdf = await getCurrentPdf(row.id);
    final rate = row.ratePaisePerMetre == null
        ? null
        : ExactRate.fromPaise(row.ratePaisePerMetre!);
    final calculation = row.taxableAmountPaise == null
        ? null
        : BillCalculation(
            taxableAmountPaise: row.taxableAmountPaise!,
            cgstPaise: row.cgstPaise!,
            sgstPaise: row.sgstPaise!,
            igstPaise: row.igstPaise!,
            preRoundTotalPaise: row.preRoundTotalPaise!,
            roundOffPaise: row.roundOffPaise!,
            finalAmountPaise: row.finalAmountPaise!,
            amountInWords: row.amountInWords!,
            saleAverageRateMillis: row.saleAverageRateMillis!,
          );
    return Bill(
      id: row.id,
      challanId: row.challanId,
      financialYear: row.financialYear,
      documentNumber: row.documentNumber,
      status: BillStatus.fromStorage(row.status),
      currentRevision: row.currentRevision,
      company: CompanySnapshot.fromJson(_decode(row.companySnapshotJson)),
      partyId: row.partyId,
      party: PartySnapshot.fromJson(_decode(row.partySnapshotJson)),
      broker: BrokerSnapshot(
        brokerId: row.brokerId,
        brokerName: row.brokerNameSnapshot,
      ),
      quality: QualitySnapshot.fromJson(_decode(row.qualitySnapshotJson)),
      challanDate: row.challanDate,
      totalTaka: row.totalTaka,
      totalMetresHundredths: row.totalMetresHundredths,
      billDate: row.billDate,
      supplyDate: row.supplyDate,
      dueDays: row.dueDays,
      dueDate: row.dueDate,
      rate: rate,
      placeOfSupplyState: row.placeOfSupplyState,
      placeOfSupplyStateCode: row.placeOfSupplyStateCode,
      remark: row.billRemark,
      calculation: calculation,
      cancellationReason: row.cancellationReason,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      finalisedAt: row.finalisedAt,
      currentPdfPath: pdf?.filePath,
    );
  }

  Future<void> _insertRevision(Bill bill, String event, DateTime now) async {
    await _database
        .into(_database.billRevisions)
        .insert(
          BillRevisionsCompanion.insert(
            billId: bill.id,
            revisionNumber: bill.currentRevision,
            eventType: event,
            snapshotJson: bill.encodedSnapshot(),
            createdAt: now,
          ),
        );
  }

  Future<void> _audit(String event, Bill bill, DateTime now) {
    return _database
        .into(_database.auditEvents)
        .insert(
          AuditEventsCompanion.insert(
            eventType: event,
            redactedDetails: Value(
              'bill_id:${bill.id},challan_id:${bill.challanId},'
              'fy:${bill.financialYear},number:${bill.documentNumber}',
            ),
            occurredAt: now,
          ),
        );
  }

  Future<CompanySnapshot> _enrichLegacyCompany(CompanySnapshot company) async {
    if (company.bankName != null && company.invoiceTerms != null) {
      return company;
    }
    final profile =
        await (_database.select(_database.businessProfileVersions)
              ..where((item) => item.id.equals(company.profileVersionId))
              ..limit(1))
            .getSingleOrNull();
    if (profile == null) return company;
    return CompanySnapshot(
      profileVersionId: company.profileVersionId,
      profileVersionNumber: company.profileVersionNumber,
      legalBusinessName: company.legalBusinessName,
      displayName: company.displayName,
      logoPath: company.logoPath,
      logoAssetId: company.logoAssetId,
      addressLine1: company.addressLine1,
      addressLine2: company.addressLine2,
      city: company.city,
      state: company.state,
      stateCode: company.stateCode,
      pinCode: company.pinCode,
      mobileNumber: company.mobileNumber,
      email: company.email,
      gstin: company.gstin,
      pan: company.pan,
      authorisedSignatoryName: company.authorisedSignatoryName,
      signatureImagePath: company.signatureImagePath,
      bankName: profile.bankName,
      accountHolderName: profile.accountHolderName,
      accountNumber: profile.accountNumber,
      ifscCode: profile.ifscCode,
      branch: profile.branch,
      invoiceTerms: profile.invoiceTerms,
    );
  }

  ({String state, String stateCode}) _placeOfSupply(
    Challan challan,
    CompanySnapshot company,
  ) {
    final partyState = challan.party.billingState?.trim();
    final partyStateCode = challan.party.billingStateCode?.trim();
    return (
      state: partyState?.isNotEmpty == true ? partyState! : company.state,
      stateCode: partyStateCode?.isNotEmpty == true
          ? partyStateCode!
          : company.stateCode,
    );
  }

  Map<String, Object?> _decode(String value) =>
      (jsonDecode(value) as Map).cast<String, Object?>();

  DateTime _date(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  String? _clean(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}

enum _SaveMode { draft, finalise, update }
