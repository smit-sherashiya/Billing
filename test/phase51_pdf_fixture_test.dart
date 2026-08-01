import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/core/services/document_pdf_storage_service.dart';
import 'package:dreamt_billing/features/bills/data/local_bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/challans/data/local_challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers/bill_test_data.dart';
import 'helpers/challan_test_data.dart';

void main() {
  test('generate Phase 5.1 new, edited, and retry PDF fixtures', () async {
    final outputDirectory = await Directory.systemTemp.createTemp(
      'dreamt_billing_phase51_pdf_',
    );
    addTearDown(() async {
      if (await outputDirectory.exists()) {
        await outputDirectory.delete(recursive: true);
      }
    });
    final output = outputDirectory.path;
    final newChallan = testChallan();
    final editedChallan = _editedChallan(newChallan);
    final newBill = testBill(revision: 2);
    final editedBill = _editedBill(newBill);

    final newChallanPdf = await _challanService(
      p.join(output, 'new_challan'),
    ).generateAndSave(newChallan);
    final editedChallanPdf = await _challanService(
      p.join(output, 'edited_challan'),
    ).generateAndSave(editedChallan);
    final newBillPdf = await _billService(
      p.join(output, 'new_bill'),
    ).generateAndSave(newBill);
    final editedBillPdf = await _billService(
      p.join(output, 'edited_bill'),
    ).generateAndSave(editedBill);

    final retryDelegate = _challanService(p.join(output, 'failure_retry'));
    final retryService = _FailOnceChallanPdfService(retryDelegate);
    await expectLater(
      retryService.generateAndSave(editedChallan),
      throwsA(isA<FileSystemException>()),
    );
    final retryPdf = await retryService.generateAndSave(editedChallan);

    for (final path in [
      newChallanPdf.userFacingFilePath,
      editedChallanPdf.userFacingFilePath,
      newBillPdf.userFacingFilePath,
      editedBillPdf.userFacingFilePath,
      retryPdf.userFacingFilePath,
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(File(path).lengthSync(), greaterThan(1000), reason: path);
    }
    expect(retryService.calls, 2);
  });
}

LocalChallanPdfService _challanService(String root) => LocalChallanPdfService(
  storageService: DocumentPdfStorageService(FixedPdfFolderRepository(root)),
);

LocalBillPdfService _billService(String root) => LocalBillPdfService(
  storageService: DocumentPdfStorageService(FixedPdfFolderRepository(root)),
);

Challan _editedChallan(Challan source) => Challan(
  id: source.id,
  financialYear: source.financialYear,
  documentNumber: source.documentNumber,
  challanDate: source.challanDate,
  status: source.status,
  currentRevision: source.currentRevision + 1,
  company: source.company,
  partyId: source.partyId,
  party: source.party,
  broker: source.broker,
  quality: source.quality,
  takaEntries: source.takaEntries,
  remarks: 'Edited Challan remark for Phase 5.1 PDF verification.',
  cancellationReason: source.cancellationReason,
  createdAt: source.createdAt,
  updatedAt: source.updatedAt.add(const Duration(hours: 1)),
);

Bill _editedBill(Bill source) => Bill(
  id: source.id,
  challanId: source.challanId,
  financialYear: source.financialYear,
  documentNumber: source.documentNumber,
  status: source.status,
  currentRevision: source.currentRevision + 1,
  company: source.company,
  partyId: source.partyId,
  party: source.party,
  broker: source.broker,
  quality: source.quality,
  challanDate: source.challanDate,
  totalTaka: source.totalTaka,
  totalMetresHundredths: source.totalMetresHundredths,
  billDate: source.billDate,
  supplyDate: source.supplyDate,
  dueDays: source.dueDays,
  dueDate: source.dueDate,
  rate: source.rate,
  placeOfSupplyState: source.placeOfSupplyState,
  placeOfSupplyStateCode: source.placeOfSupplyStateCode,
  remark: 'Edited Bill remark for Phase 5.1 PDF verification.',
  calculation: source.calculation,
  cancellationReason: source.cancellationReason,
  createdAt: source.createdAt,
  updatedAt: source.updatedAt.add(const Duration(hours: 1)),
  finalisedAt: source.finalisedAt,
);

class _FailOnceChallanPdfService implements ChallanPdfService {
  _FailOnceChallanPdfService(this._delegate);

  final ChallanPdfService _delegate;
  int calls = 0;

  @override
  Future<Uint8List> buildPdf(Challan challan) => _delegate.buildPdf(challan);

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async {
    calls++;
    if (calls == 1) {
      throw const FileSystemException('Simulated PDF write failure.');
    }
    return _delegate.generateAndSave(challan);
  }
}
