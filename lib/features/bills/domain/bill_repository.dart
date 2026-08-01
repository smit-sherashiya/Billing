import '../../challans/domain/challan.dart';
import 'bill.dart';

abstract interface class BillRepository {
  Future<Bill> getOrCreateDraft(Challan challan);

  Future<Bill?> getById(int id);

  Future<Bill?> getByChallanId(int challanId);

  Future<Bill> saveDraft(int id, BillDraft draft);

  Future<Bill> finalise(int id, BillDraft draft);

  Future<Bill> update(int id, BillDraft draft);

  Future<Bill> cancel(int id, {String? reason});

  Future<Bill?> syncFromChallan(Challan challan);

  Future<List<BillRevision>> listRevisions(int billId);

  Future<void> recordGeneratedPdf({
    required int billId,
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  });

  Future<BillPdfRecord?> getCurrentPdf(int billId);
}
