import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/dates/indian_financial_year.dart';
import '../../../core/validation/text_normalization.dart';
import '../../bills/domain/bill.dart';
import '../../managed_assets/data/drift_managed_asset_repository.dart';
import '../domain/challan.dart';
import '../domain/challan_repository.dart';
import '../domain/challan_validation_service.dart';

class DriftChallanRepository implements ChallanRepository {
  DriftChallanRepository(
    this._database, {
    DateTime Function()? clock,
    ChallanValidationService? validationService,
  }) : _clock = clock ?? DateTime.now,
       _validationService = validationService ?? ChallanValidationService();

  final AppDatabase _database;
  final DateTime Function() _clock;
  final ChallanValidationService _validationService;

  @override
  Future<Challan> create(ChallanDraft raw, {required String saveToken}) async {
    final draft = _validated(raw, deriveFinancialYearFromDate: true);
    final existing = await _getBySaveToken(saveToken);
    if (existing != null) {
      return existing;
    }
    final now = _clock().toUtc();
    late int challanId;
    await _database.transaction(() async {
      final duplicate =
          await (_database.select(_database.challans)
                ..where((row) => row.clientSaveToken.equals(saveToken)))
              .getSingleOrNull();
      if (duplicate != null) {
        challanId = duplicate.id;
        return;
      }

      final documentNumber = await _allocateNextNumber(
        draft.financialYear,
        now,
      );
      final logoSnapshot = await DriftManagedAssetRepository(
        _database,
        clock: () => now,
      ).createDocumentCompanyLogoSnapshot(draft.company.logoAssetId);
      final documentCompany = draft.company.withLogoAssetId(logoSnapshot?.id);
      challanId = await _database
          .into(_database.challans)
          .insert(
            ChallansCompanion.insert(
              clientSaveToken: saveToken,
              financialYear: draft.financialYear,
              documentNumber: documentNumber,
              challanDate: draft.challanDate.toUtc(),
              status: ChallanStatus.billPending.storageValue,
              companyProfileVersionId: documentCompany.profileVersionId,
              companySnapshotJson: jsonEncode(documentCompany.toJson()),
              partyId: Value(draft.partyId),
              normalizedPartyName: TextNormalization.normalizedName(
                draft.party.partyName,
              ),
              partySnapshotJson: jsonEncode(draft.party.toJson()),
              brokerId: Value(draft.broker.brokerId),
              brokerNameSnapshot: Value(draft.broker.brokerName),
              qualityId: Value(draft.quality.qualityId),
              qualitySnapshotJson: jsonEncode(draft.quality.toJson()),
              declaration: Value(draft.declaration!),
              remarks: Value(_cleanRemarks(draft.remarks)),
              totalTaka: draft.takaEntries.length,
              totalMetresHundredths: draft.totalMetresHundredths,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _insertTakaLines(challanId, 1, draft.takaEntries);
      final created = _fromDraft(
        id: challanId,
        documentNumber: documentNumber,
        revision: 1,
        draft: ChallanDraft(
          financialYear: draft.financialYear,
          challanDate: draft.challanDate,
          company: documentCompany,
          partyId: draft.partyId,
          party: draft.party,
          broker: draft.broker,
          quality: draft.quality,
          takaEntries: draft.takaEntries,
          declaration: draft.declaration,
          remarks: draft.remarks,
        ),
        createdAt: now,
        updatedAt: now,
      );
      await _insertRevision(created, 'created', now);
      await _audit(
        'challan_created',
        challanId,
        now,
        financialYear: draft.financialYear,
        documentNumber: documentNumber,
      );
    });
    return (await getById(challanId))!;
  }

  @override
  Future<Challan> update(
    int id,
    ChallanDraft raw, {
    LinkedChallanUpdate? updateLinkedDocuments,
  }) async {
    final existing = await getById(id);
    if (existing == null) {
      throw StateError('Challan $id was not found.');
    }
    if (!existing.canEdit) {
      throw StateError('A cancelled Challan cannot be edited.');
    }
    final draft = _validated(
      ChallanDraft(
        financialYear: existing.financialYear,
        challanDate: raw.challanDate,
        company: existing.company,
        partyId: raw.partyId,
        party: raw.party,
        broker: raw.broker,
        quality: raw.quality,
        takaEntries: raw.takaEntries,
        declaration: raw.declaration,
        remarks: raw.remarks,
      ),
      fallbackDeclaration: existing.declaration,
    );
    final revision = existing.currentRevision + 1;
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final changed =
          await (_database.update(
            _database.challans,
          )..where((row) => row.id.equals(id))).write(
            ChallansCompanion(
              challanDate: Value(draft.challanDate.toUtc()),
              currentRevision: Value(revision),
              partyId: Value(draft.partyId),
              normalizedPartyName: Value(
                TextNormalization.normalizedName(draft.party.partyName),
              ),
              partySnapshotJson: Value(jsonEncode(draft.party.toJson())),
              brokerId: Value(draft.broker.brokerId),
              brokerNameSnapshot: Value(draft.broker.brokerName),
              qualityId: Value(draft.quality.qualityId),
              qualitySnapshotJson: Value(jsonEncode(draft.quality.toJson())),
              declaration: Value(draft.declaration!),
              remarks: Value(_cleanRemarks(draft.remarks)),
              totalTaka: Value(draft.takaEntries.length),
              totalMetresHundredths: Value(draft.totalMetresHundredths),
              updatedAt: Value(now),
            ),
          );
      if (changed != 1) {
        throw StateError('Challan $id was not found.');
      }
      await _insertTakaLines(id, revision, draft.takaEntries);
      final updated = _fromDraft(
        id: id,
        documentNumber: existing.documentNumber,
        revision: revision,
        draft: draft,
        status: existing.status,
        createdAt: existing.createdAt,
        updatedAt: now,
      );
      await _insertRevision(updated, 'edited', now);
      await _audit(
        'challan_edited',
        id,
        now,
        financialYear: existing.financialYear,
        documentNumber: existing.documentNumber,
      );
      await updateLinkedDocuments?.call(updated);
    });
    return (await getById(id))!;
  }

  @override
  Future<Challan> cancel(int id, {String? reason}) async {
    return _database.transaction(() async {
      final existing = await getById(id);
      if (existing == null) {
        throw StateError('Challan $id was not found.');
      }
      final linkedBill = await (_database.select(
        _database.bills,
      )..where((bill) => bill.challanId.equals(id))).getSingleOrNull();
      final challanIsCancelled = existing.status == ChallanStatus.cancelled;
      final billIsCancelled =
          linkedBill == null ||
          linkedBill.status == BillStatus.cancelled.storageValue;
      if (challanIsCancelled && billIsCancelled) return existing;

      final now = _clock().toUtc();
      final cleanReason = _cleanRemarks(reason);
      if (cleanReason == null) {
        throw ArgumentError('A cancellation reason is required.');
      }
      if (!billIsCancelled) {
        await _cancelLinkedBill(linkedBill, cleanReason, now);
      }
      if (!challanIsCancelled) {
        final revision = existing.currentRevision + 1;
        await (_database.update(
          _database.challans,
        )..where((row) => row.id.equals(id))).write(
          ChallansCompanion(
            status: Value(ChallanStatus.cancelled.storageValue),
            currentRevision: Value(revision),
            cancellationReason: Value(cleanReason),
            updatedAt: Value(now),
          ),
        );
        await _insertTakaLines(id, revision, existing.takaEntries);
        final cancelled = Challan(
          id: existing.id,
          financialYear: existing.financialYear,
          documentNumber: existing.documentNumber,
          challanDate: existing.challanDate,
          status: ChallanStatus.cancelled,
          currentRevision: revision,
          company: existing.company,
          partyId: existing.partyId,
          party: existing.party,
          broker: existing.broker,
          quality: existing.quality,
          takaEntries: existing.takaEntries,
          declaration: existing.declaration,
          remarks: existing.remarks,
          cancellationReason: cleanReason,
          createdAt: existing.createdAt,
          updatedAt: now,
          currentPdfPath: existing.currentPdfPath,
        );
        await _insertRevision(cancelled, 'cancelled', now);
        await _audit(
          'challan_cancelled',
          id,
          now,
          financialYear: existing.financialYear,
          documentNumber: existing.documentNumber,
        );
      }
      await (_database.update(_database.generatedDocuments)..where(
            (row) => row.challanId.equals(id) & row.isCurrent.equals(true),
          ))
          .write(const GeneratedDocumentsCompanion(isCurrent: Value(false)));
      return (await getById(id))!;
    });
  }

  Future<void> _cancelLinkedBill(
    BillRow bill,
    String? reason,
    DateTime now,
  ) async {
    final revision = bill.currentRevision + 1;
    final previousRevision =
        await (_database.select(_database.billRevisions)..where(
              (row) =>
                  row.billId.equals(bill.id) &
                  row.revisionNumber.equals(bill.currentRevision),
            ))
            .getSingleOrNull();
    if (previousRevision == null) {
      throw StateError(
        'Bill ${bill.id} has no snapshot for revision '
        '${bill.currentRevision}.',
      );
    }
    final snapshot = _decodeMap(previousRevision.snapshotJson)
      ..['status'] = BillStatus.cancelled.storageValue
      ..['currentRevision'] = revision
      ..['cancellationReason'] = reason
      ..['updatedAt'] = now.toIso8601String();

    final changed =
        await (_database.update(
          _database.bills,
        )..where((row) => row.id.equals(bill.id))).write(
          BillsCompanion(
            status: Value(BillStatus.cancelled.storageValue),
            currentRevision: Value(revision),
            cancellationReason: Value(reason),
            updatedAt: Value(now),
          ),
        );
    if (changed != 1) throw StateError('Bill ${bill.id} was not found.');
    await _database
        .into(_database.billRevisions)
        .insert(
          BillRevisionsCompanion.insert(
            billId: bill.id,
            revisionNumber: revision,
            eventType: 'cancelled',
            snapshotJson: jsonEncode(snapshot),
            createdAt: now,
          ),
        );
    await _database
        .into(_database.auditEvents)
        .insert(
          AuditEventsCompanion.insert(
            eventType: 'bill_cancelled',
            redactedDetails: Value(
              'bill_id:${bill.id},challan_id:${bill.challanId},'
              'fy:${bill.financialYear},number:${bill.documentNumber}',
            ),
            occurredAt: now,
          ),
        );
  }

  @override
  Future<Challan?> getById(int id) async {
    final row = await (_database.select(
      _database.challans,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<Challan>> listForFinancialYear(String financialYear) async {
    final rows =
        await (_database.select(_database.challans)
              ..where((row) => row.financialYear.equals(financialYear))
              ..orderBy([
                (row) => OrderingTerm.desc(row.challanDate),
                (row) => OrderingTerm.desc(row.documentNumber),
              ]))
            .get();
    return Future.wait(rows.map(_map));
  }

  @override
  Future<List<Challan>> listHistory({
    String query = '',
    String? financialYear,
    ChallanStatus? status,
  }) async {
    final statement = _database.select(_database.challans);
    if (financialYear != null && financialYear.isNotEmpty) {
      statement.where((row) => row.financialYear.equals(financialYear));
    }
    if (status != null) {
      statement.where((row) => row.status.equals(status.storageValue));
    }
    final key = TextNormalization.searchKey(query);
    if (key.isNotEmpty) {
      final number = int.tryParse(key);
      statement.where(
        (row) =>
            row.normalizedPartyName.contains(key) |
            (number == null
                ? const Constant(false)
                : row.documentNumber.equals(number)),
      );
    }
    statement.orderBy([
      (row) => OrderingTerm.desc(row.challanDate),
      (row) => OrderingTerm.desc(row.documentNumber),
    ]);
    return Future.wait((await statement.get()).map(_map));
  }

  @override
  Future<List<Challan>> listForParty(int partyId) async {
    final rows =
        await (_database.select(_database.challans)
              ..where((row) => row.partyId.equals(partyId))
              ..orderBy([
                (row) => OrderingTerm.desc(row.challanDate),
                (row) => OrderingTerm.desc(row.documentNumber),
              ]))
            .get();
    return Future.wait(rows.map(_map));
  }

  @override
  Future<List<String>> listFinancialYears() async {
    final year = _database.challans.financialYear;
    final query = _database.selectOnly(_database.challans, distinct: true)
      ..addColumns([year])
      ..orderBy([OrderingTerm.desc(year)]);
    return (await query.get())
        .map((row) => row.read(year))
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Future<List<ChallanRevision>> listRevisions(int challanId) async {
    final rows =
        await (_database.select(_database.challanRevisions)
              ..where((row) => row.challanId.equals(challanId))
              ..orderBy([(row) => OrderingTerm.desc(row.revisionNumber)]))
            .get();
    return rows
        .map(
          (row) => ChallanRevision(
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
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  }) async {
    final now = _clock().toUtc();
    await _database.transaction(() async {
      await (_database.update(_database.generatedDocuments)..where(
            (row) =>
                row.challanId.equals(challanId) &
                row.documentType.equals('challan_pdf'),
          ))
          .write(const GeneratedDocumentsCompanion(isCurrent: Value(false)));
      await _database
          .into(_database.generatedDocuments)
          .insert(
            GeneratedDocumentsCompanion.insert(
              challanId: challanId,
              revisionNumber: revisionNumber,
              documentType: 'challan_pdf',
              filePath: filePath,
              contentSha256: contentSha256,
              createdAt: now,
            ),
          );
      await _audit('challan_pdf_generated', challanId, now);
    });
  }

  @override
  Future<ChallanPdfRecord?> getCurrentPdf(int challanId) async {
    final challanRow = await (_database.select(
      _database.challans,
    )..where((row) => row.id.equals(challanId))).getSingleOrNull();
    if (challanRow == null) return null;
    final row =
        await (_database.select(_database.generatedDocuments)
              ..where(
                (row) =>
                    row.challanId.equals(challanId) &
                    row.documentType.equals('challan_pdf') &
                    row.isCurrent.equals(true) &
                    row.revisionNumber.equals(challanRow.currentRevision),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null
        ? null
        : ChallanPdfRecord(
            id: row.id,
            challanId: row.challanId,
            revisionNumber: row.revisionNumber,
            filePath: row.filePath,
            contentSha256: row.contentSha256,
            createdAt: row.createdAt,
          );
  }

  Future<int> _allocateNextNumber(String financialYear, DateTime now) async {
    final row =
        await (_database.select(_database.financialYearDocumentSequences)
              ..where((item) => item.financialYear.equals(financialYear)))
            .getSingleOrNull();
    if (row == null) {
      await _database
          .into(_database.financialYearDocumentSequences)
          .insert(
            FinancialYearDocumentSequencesCompanion.insert(
              financialYear: financialYear,
              nextNumber: const Value(2),
              updatedAt: now,
            ),
          );
      return 1;
    }
    final allocated = row.nextNumber;
    final changed =
        await (_database.update(_database.financialYearDocumentSequences)
              ..where(
                (item) =>
                    item.financialYear.equals(financialYear) &
                    item.nextNumber.equals(allocated),
              ))
            .write(
              FinancialYearDocumentSequencesCompanion(
                nextNumber: Value(allocated + 1),
                updatedAt: Value(now),
              ),
            );
    if (changed != 1) {
      throw StateError('The Challan number could not be allocated safely.');
    }
    return allocated;
  }

  Future<void> _insertTakaLines(
    int challanId,
    int revision,
    List<ChallanTakaEntry> entries,
  ) async {
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      await _database
          .into(_database.challanTakaLines)
          .insert(
            ChallanTakaLinesCompanion.insert(
              challanId: challanId,
              revisionNumber: revision,
              serialNumber: index + 1,
              takaNumber: entry.takaNumber.trim(),
              normalizedTakaNumber: entry.normalizedTakaNumber,
              metresHundredths: entry.metres.hundredths,
            ),
          );
    }
  }

  Future<void> _insertRevision(
    Challan challan,
    String eventType,
    DateTime now,
  ) {
    return _database
        .into(_database.challanRevisions)
        .insert(
          ChallanRevisionsCompanion.insert(
            challanId: challan.id,
            revisionNumber: challan.currentRevision,
            eventType: eventType,
            snapshotJson: challan.encodedSnapshot(),
            createdAt: now,
          ),
        );
  }

  Future<Challan?> _getBySaveToken(String token) async {
    final row = await (_database.select(
      _database.challans,
    )..where((item) => item.clientSaveToken.equals(token))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  Future<Challan> _map(ChallanRow row) async {
    final lineRows =
        await (_database.select(_database.challanTakaLines)
              ..where(
                (line) =>
                    line.challanId.equals(row.id) &
                    line.revisionNumber.equals(row.currentRevision),
              )
              ..orderBy([(line) => OrderingTerm.asc(line.serialNumber)]))
            .get();
    final pdf = await getCurrentPdf(row.id);
    return Challan(
      id: row.id,
      financialYear: row.financialYear,
      documentNumber: row.documentNumber,
      challanDate: row.challanDate,
      status: ChallanStatus.fromStorage(row.status),
      currentRevision: row.currentRevision,
      company: CompanySnapshot.fromJson(_decodeMap(row.companySnapshotJson)),
      partyId: row.partyId,
      party: PartySnapshot.fromJson(_decodeMap(row.partySnapshotJson)),
      broker: BrokerSnapshot(
        brokerId: row.brokerId,
        brokerName: row.brokerNameSnapshot,
      ),
      quality: QualitySnapshot.fromJson(_decodeMap(row.qualitySnapshotJson)),
      takaEntries: lineRows
          .map(
            (line) => ChallanTakaEntry(
              serialNumber: line.serialNumber,
              takaNumber: line.takaNumber,
              metres: Metres.fromHundredths(line.metresHundredths),
            ),
          )
          .toList(growable: false),
      declaration: row.declaration,
      remarks: row.remarks,
      cancellationReason: row.cancellationReason,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      currentPdfPath: pdf?.filePath,
    );
  }

  Challan _fromDraft({
    required int id,
    required int documentNumber,
    required int revision,
    required ChallanDraft draft,
    ChallanStatus status = ChallanStatus.billPending,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) {
    return Challan(
      id: id,
      financialYear: draft.financialYear,
      documentNumber: documentNumber,
      challanDate: draft.challanDate.toUtc(),
      status: status,
      currentRevision: revision,
      company: draft.company,
      partyId: draft.partyId,
      party: draft.party,
      broker: draft.broker,
      quality: draft.quality,
      takaEntries: draft.takaEntries,
      declaration: draft.declaration!,
      remarks: _cleanRemarks(draft.remarks),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  ChallanDraft _validated(
    ChallanDraft raw, {
    String fallbackDeclaration = defaultChallanDeclaration,
    bool deriveFinancialYearFromDate = false,
  }) {
    final normalized = ChallanDraft(
      financialYear: deriveFinancialYearFromDate
          ? IndianFinancialYear.fromDate(raw.challanDate)
          : raw.financialYear.trim(),
      challanDate: raw.challanDate,
      company: raw.company,
      partyId: raw.partyId,
      party: raw.party,
      broker: raw.broker,
      quality: raw.quality,
      takaEntries: [
        for (var index = 0; index < raw.takaEntries.length; index++)
          ChallanTakaEntry(
            serialNumber: index + 1,
            takaNumber: raw.takaEntries[index].takaNumber.trim(),
            metres: raw.takaEntries[index].metres,
          ),
      ],
      declaration: _cleanDeclaration(raw.declaration ?? fallbackDeclaration),
      remarks: _cleanRemarks(raw.remarks),
    );
    final errors = _validationService.validate(normalized);
    if (errors.isNotEmpty) {
      throw ChallanValidationException(errors);
    }
    return normalized;
  }

  Map<String, Object?> _decodeMap(String encoded) {
    return (jsonDecode(encoded) as Map).cast<String, Object?>();
  }

  String? _cleanRemarks(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  String _cleanDeclaration(String value) => value.trim();

  Future<void> _audit(
    String event,
    int id,
    DateTime occurredAt, {
    String? financialYear,
    int? documentNumber,
  }) {
    final details = [
      'challan_id:$id',
      if (financialYear != null) 'fy:$financialYear',
      if (documentNumber != null) 'number:$documentNumber',
    ].join(',');
    return _database
        .into(_database.auditEvents)
        .insert(
          AuditEventsCompanion.insert(
            eventType: event,
            redactedDetails: Value(details),
            occurredAt: occurredAt,
          ),
        );
  }
}
