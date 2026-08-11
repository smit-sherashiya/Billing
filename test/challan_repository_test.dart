import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/application/challan_application_service.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan_validation_service.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/quality_master/domain/quality.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_data.dart';

void main() {
  late AppDatabase database;
  late DriftChallanRepository repository;
  late int partyId;
  late int qualityId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftChallanRepository(
      database,
      clock: () => DateTime.utc(2026, 8, 1, 10),
    );
    partyId = (await DriftPartyRepository(database).add(validParty())).id;
    qualityId = (await DriftQualityRepository(database).list()).single.id;
  });

  tearDown(() => database.close());

  ChallanDraft draft({
    String financialYear = '2026-27',
    int takaCount = 2,
    String partyName = 'Aarav Textiles',
    String qualityName = 'MOSS MELO JEQARD BORDAR',
    String? declaration,
    String? remarks = 'Handle with care',
    CompanySnapshot? company,
    DateTime? challanDate,
  }) {
    return testChallanDraft(
      partyId: partyId,
      qualityId: qualityId,
      financialYear: financialYear,
      takaCount: takaCount,
      partyName: partyName,
      qualityName: qualityName,
      declaration: declaration,
      remarks: remarks,
      company: company,
      challanDate: challanDate,
    );
  }

  test('first number is 1, allocation is sequential, and FY resets', () async {
    final first = await repository.create(draft(), saveToken: 'first');
    final second = await repository.create(draft(), saveToken: 'second');
    final nextYear = await repository.create(
      draft(financialYear: '2027-28'),
      saveToken: 'next-year',
    );

    expect(first.documentNumber, 1);
    expect(second.documentNumber, 2);
    expect(nextYear.documentNumber, 1);
  });

  test('backdated creation derives FY before allocating its number', () async {
    final backdated = await repository.create(
      draft(financialYear: '2027-28', challanDate: DateTime.utc(2027, 3, 31)),
      saveToken: 'backdated-march',
    );
    final april = await repository.create(
      draft(financialYear: '2026-27', challanDate: DateTime.utc(2027, 4, 1)),
      saveToken: 'april-boundary',
    );

    expect(backdated.financialYear, '2026-27');
    expect(backdated.documentNumber, 1);
    expect(april.financialYear, '2027-28');
    expect(april.documentNumber, 1);
  });

  test(
    'repeated Save token is idempotent and unique constraint is enforced',
    () async {
      final first = await repository.create(draft(), saveToken: 'same-click');
      final repeated = await repository.create(
        draft(),
        saveToken: 'same-click',
      );
      expect(repeated.id, first.id);
      expect(await repository.listHistory(), hasLength(1));

      expect(
        () => database
            .into(database.challans)
            .insert(
              ChallansCompanion.insert(
                clientSaveToken: 'different-token',
                financialYear: first.financialYear,
                documentNumber: first.documentNumber,
                challanDate: first.challanDate,
                status: ChallanStatus.billPending.storageValue,
                companyProfileVersionId: 1,
                companySnapshotJson: '{}',
                normalizedPartyName: 'duplicate',
                partySnapshotJson: '{}',
                qualitySnapshotJson: '{}',
                totalTaka: 1,
                totalMetresHundredths: 100,
                createdAt: DateTime.utc(2026),
                updatedAt: DateTime.utc(2026),
              ),
            ),
        throwsA(anything),
      );
    },
  );

  test('competing saves receive different sequential numbers', () async {
    final results = await Future.wait([
      repository.create(draft(), saveToken: 'concurrent-a'),
      repository.create(draft(), saveToken: 'concurrent-b'),
    ]);
    expect(results.map((item) => item.documentNumber).toSet(), {1, 2});
  });

  test(
    'editing retains number, creates revision, and does not advance sequence',
    () async {
      final original = await repository.create(draft(), saveToken: 'original');
      final edited = await repository.update(
        original.id,
        draft(takaCount: 3, partyName: 'Snapshot Party Changed'),
      );
      final next = await repository.create(draft(), saveToken: 'after-edit');

      expect(edited.documentNumber, original.documentNumber);
      expect(edited.currentRevision, 2);
      expect(edited.totalTaka, 3);
      expect(next.documentNumber, 2);
      expect(await repository.listRevisions(original.id), hasLength(2));
    },
  );

  test('editing the date within the stored FY is allowed', () async {
    final original = await repository.create(
      draft(challanDate: DateTime.utc(2026, 8, 1)),
      saveToken: 'same-fy-date',
    );

    final edited = await repository.update(
      original.id,
      draft(challanDate: DateTime.utc(2027, 3, 31)),
    );

    expect(edited.challanDate.toUtc(), DateTime.utc(2027, 3, 31));
    expect(edited.financialYear, original.financialYear);
    expect(edited.documentNumber, original.documentNumber);
  });

  test(
    'editing the date across an FY boundary is rejected without mutation',
    () async {
      final original = await repository.create(
        draft(challanDate: DateTime.utc(2027, 3, 31)),
        saveToken: 'cross-fy-date',
      );

      await expectLater(
        repository.update(
          original.id,
          draft(challanDate: DateTime.utc(2027, 4, 1)),
        ),
        throwsA(
          isA<ChallanValidationException>().having(
            (error) => error.errors['challanDate'],
            'Challan Date error',
            contains('FY 2026-27'),
          ),
        ),
      );

      final unchanged = (await repository.getById(original.id))!;
      expect(unchanged.challanDate, original.challanDate);
      expect(unchanged.financialYear, original.financialYear);
      expect(unchanged.documentNumber, original.documentNumber);
      expect(unchanged.currentRevision, original.currentRevision);
    },
  );

  test(
    'declaration defaults, persists independently, and remains historical',
    () async {
      final original = await repository.create(
        draft(remarks: null),
        saveToken: 'declaration-original',
      );
      expect(original.declaration, defaultChallanDeclaration);
      expect(original.remarks, isNull);

      final edited = await repository.update(
        original.id,
        draft(
          declaration: 'CUSTOM CHALLAN DECLARATION',
          remarks: 'Independent remark',
        ),
      );
      expect(edited.declaration, 'CUSTOM CHALLAN DECLARATION');
      expect(edited.remarks, 'Independent remark');

      final revisions = await repository.listRevisions(original.id);
      final current = jsonDecode(revisions.first.snapshotJson);
      final old = jsonDecode(revisions.last.snapshotJson);
      expect(current['declaration'], 'CUSTOM CHALLAN DECLARATION');
      expect(current['remarks'], 'Independent remark');
      expect(old['declaration'], defaultChallanDeclaration);
      expect(old['remarks'], isNull);

      await repository.create(
        draft(declaration: 'A DIFFERENT NEW-DOCUMENT DEFAULT'),
        saveToken: 'declaration-new-default',
      );
      expect(
        (await repository.getById(original.id))!.declaration,
        'CUSTOM CHALLAN DECLARATION',
      );
    },
  );

  test('cancellation preserves data and number and never reuses it', () async {
    final original = await repository.create(
      draft(takaCount: 3),
      saveToken: 'cancelled',
    );
    final cancelled = await repository.cancel(
      original.id,
      reason: 'Client request',
    );
    final next = await repository.create(draft(), saveToken: 'after-cancel');

    expect(cancelled.status, ChallanStatus.cancelled);
    expect(cancelled.documentNumber, 1);
    expect(cancelled.takaEntries, hasLength(3));
    expect(cancelled.cancellationReason, 'Client request');
    expect(next.documentNumber, 2);
    expect(await database.select(database.challans).get(), hasLength(2));
    expect(
      await (database.select(
        database.challanTakaLines,
      )..where((line) => line.challanId.equals(original.id))).get(),
      hasLength(6),
    );
    final revisions = await repository.listRevisions(original.id);
    expect(revisions.map((revision) => revision.eventType), [
      'cancelled',
      'created',
    ]);
    expect(revisions.first.snapshotJson, contains('Client request'));
    expect(revisions.last.snapshotJson, contains('Aarav Textiles'));
    expect(
      (await database.select(database.auditEvents).get()).map(
        (event) => event.eventType,
      ),
      contains('challan_cancelled'),
    );
  });

  test(
    'master edits do not change saved Party and Quality snapshots',
    () async {
      final saved = await repository.create(draft(), saveToken: 'snapshots');
      await DriftPartyRepository(
        database,
      ).update(partyId, validParty(partyName: 'New Master Party Name'));
      await DriftQualityRepository(database).update(
        qualityId,
        const QualityDetails(
          qualityName: 'New Master Quality Name',
          hsnSac: '5407',
          unit: 'MTR',
          gstRateBasisPoints: 500,
        ),
      );

      final reloaded = await repository.getById(saved.id);
      expect(reloaded!.party.partyName, 'Aarav Textiles');
      expect(reloaded.quality.qualityName, 'MOSS MELO JEQARD BORDAR');
    },
  );

  test(
    'Transactions, History and Party projection reference same source ID',
    () async {
      final saved = await repository.create(draft(), saveToken: 'projection');
      final transactions = await repository.listForFinancialYear('2026-27');
      final history = await repository.listHistory(query: '1');
      final partyRecords = await repository.listForParty(partyId);

      expect(transactions.single.id, saved.id);
      expect(history.single.id, saved.id);
      expect(partyRecords.single.id, saved.id);
    },
  );

  test('PDF failure does not discard successfully saved Challan', () async {
    final service = ChallanApplicationService(
      repository: repository,
      pdfService: _FailingPdfService(),
    );
    final outcome = await service.saveNew(draft(), saveToken: 'pdf-failure');

    expect(outcome.pdfGenerated, isFalse);
    expect(await repository.getById(outcome.challan.id), isNotNull);
  });

  test('editing regenerates PDF metadata for the new revision', () async {
    final pdf = _RecordingPdfService();
    final service = ChallanApplicationService(
      repository: repository,
      pdfService: pdf,
    );
    final created = await service.saveNew(draft(), saveToken: 'pdf-revisions');
    final edited = await service.saveEdit(
      created.challan.id,
      draft(takaCount: 3),
    );

    expect(pdf.generatedRevisions, [1, 2]);
    expect(edited.challan.currentRevision, 2);
    final rows = await database.select(database.generatedDocuments).get();
    expect(rows, hasLength(2));
    expect(rows.where((row) => row.isCurrent).single.revisionNumber, 2);
    expect(rows.where((row) => !row.isCurrent), hasLength(1));
  });

  test(
    'PDF regeneration retains Challan number and does not modify linked Bill',
    () async {
      final saved = await repository.create(
        draft(takaCount: 18),
        saveToken: 'adaptive-regeneration',
      );
      final bills = DriftBillRepository(database);
      final billBefore = await bills.getOrCreateDraft(saved);
      final billRevisionsBefore = await database
          .select(database.billRevisions)
          .get();
      final service = ChallanApplicationService(
        repository: repository,
        pdfService: _RecordingPdfService(),
      );

      final outcome = await service.regeneratePdf(saved.id);
      final reloaded = await repository.getById(saved.id);
      final billAfter = await bills.getByChallanId(saved.id);

      expect(outcome.pdfGenerated, isTrue);
      expect(reloaded!.documentNumber, saved.documentNumber);
      expect(reloaded.currentRevision, saved.currentRevision);
      expect(billAfter!.toSnapshotJson(), billBefore.toSnapshotJson());
      expect(
        await database.select(database.billRevisions).get(),
        billRevisionsBefore,
      );
    },
  );

  test(
    'current Challan regeneration reloads revision 2 and preserves its original company snapshot',
    () async {
      final profiles = DriftBusinessProfileRepository(database);
      final originalProfile = await profiles.completeInitialSetup(
        validBusinessProfile(
          legalBusinessName: 'Demo Textile Traders',
          displayName: 'Demo Textile Traders',
        ),
      );
      final originalCompany = CompanySnapshot.fromProfile(originalProfile);
      final pdf = _RecordingPdfService();
      final service = ChallanApplicationService(
        repository: repository,
        pdfService: pdf,
      );
      final created = await service.saveNew(
        draft(takaCount: 1, company: originalCompany),
        saveToken: 'current-challan-regeneration',
      );
      final edited = await service.saveEdit(
        created.challan.id,
        draft(
          takaCount: 3,
          remarks: 'Current revision',
          company: originalCompany,
        ),
      );
      await profiles.createNewVersion(
        validBusinessProfile(
          legalBusinessName: 'Demo Tex',
          displayName: 'Demo Tex',
        ),
      );
      final revisionSnapshotsBefore = (await repository.listRevisions(
        created.challan.id,
      )).map((revision) => revision.snapshotJson).toList();
      pdf.generatedRevisions.clear();
      pdf.generatedChallans.clear();

      final regenerated = await service.regeneratePdf(created.challan.id);

      expect(regenerated.pdfGenerated, isTrue);
      expect(pdf.generatedRevisions, [edited.challan.currentRevision]);
      expect(pdf.generatedChallans.single.totalTaka, 3);
      expect(pdf.generatedChallans.single.remarks, 'Current revision');
      expect(
        pdf.generatedChallans.single.company.legalBusinessName,
        'Demo Textile Traders',
      );
      expect((await profiles.getActive())!.data.displayName, 'Demo Tex');
      expect(
        (await repository.listRevisions(
          created.challan.id,
        )).map((revision) => revision.snapshotJson),
        revisionSnapshotsBefore,
      );
    },
  );

  test('records survive database restart', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'dreamt_billing_challan_restart_',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final file = File('${temporary.path}${Platform.pathSeparator}restart.db');
    final firstDatabase = AppDatabase(NativeDatabase(file));
    final firstParty = await DriftPartyRepository(
      firstDatabase,
    ).add(validParty());
    final firstQuality = (await DriftQualityRepository(
      firstDatabase,
    ).list()).single;
    final firstRepository = DriftChallanRepository(firstDatabase);
    final saved = await firstRepository.create(
      testChallanDraft(partyId: firstParty.id, qualityId: firstQuality.id),
      saveToken: 'restart',
    );
    await firstDatabase.close();

    final reopened = AppDatabase(NativeDatabase(file));
    final reloaded = await DriftChallanRepository(reopened).getById(saved.id);
    await reopened.close();
    expect(reloaded!.documentNumber, saved.documentNumber);
    expect(reloaded.takaEntries, hasLength(2));
  });
}

class _FailingPdfService implements ChallanPdfService {
  @override
  Future<Uint8List> buildPdf(Challan challan) {
    throw const FileSystemException('Synthetic PDF failure');
  }

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) {
    throw const FileSystemException('Synthetic PDF failure');
  }
}

class _RecordingPdfService implements ChallanPdfService {
  final generatedRevisions = <int>[];
  final generatedChallans = <Challan>[];

  @override
  Future<Uint8List> buildPdf(Challan challan) async =>
      Uint8List.fromList([challan.currentRevision]);

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async {
    generatedRevisions.add(challan.currentRevision);
    generatedChallans.add(challan);
    return GeneratedChallanPdf(
      filePath: 'test-r${challan.currentRevision}.pdf',
      contentSha256: challan.currentRevision.toString().padLeft(64, '0'),
      bytes: await buildPdf(challan),
    );
  }
}
