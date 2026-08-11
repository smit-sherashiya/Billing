import '../../challans/domain/challan.dart';
import '../../challans/domain/linked_bill_update_hook.dart';
import '../domain/bill.dart';
import '../domain/bill_pdf_service.dart';
import '../domain/bill_repository.dart';

class BillLinkedUpdateHook implements LinkedBillUpdateHook {
  BillLinkedUpdateHook({
    required BillRepository repository,
    required BillPdfService pdfService,
  }) : _repository = repository,
       _pdfService = pdfService;

  final BillRepository _repository;
  final BillPdfService _pdfService;

  @override
  Future<LinkedBillUpdateOutcome> synchronizeForChallanEdit(
    Challan challan,
  ) async {
    final bill = await _repository.syncFromChallan(challan);
    return LinkedBillUpdateOutcome(billUpdated: bill != null);
  }

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterChallanEdit(Challan challan) =>
      _regenerateCurrentBill(challan, requireFinalised: true);

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterCancellation(
    Challan challan,
  ) => _regenerateCurrentBill(challan, requireFinalised: false);

  Future<LinkedBillUpdateOutcome> _regenerateCurrentBill(
    Challan challan, {
    required bool requireFinalised,
  }) async {
    final bill = await _repository.getByChallanId(challan.id);
    if (bill == null ||
        (requireFinalised && bill.status != BillStatus.finalised)) {
      return LinkedBillUpdateOutcome(billUpdated: bill != null);
    }
    if (bill.rate == null || bill.calculation == null) {
      // A never-finalised Draft Bill has no canonical PDF to replace.
      return const LinkedBillUpdateOutcome(billUpdated: true);
    }
    try {
      final generated = await _pdfService.generateAndSave(bill);
      await _repository.recordGeneratedPdf(
        billId: bill.id,
        challanId: bill.challanId,
        revisionNumber: bill.currentRevision,
        filePath: generated.filePath,
        contentSha256: generated.contentSha256,
      );
      return const LinkedBillUpdateOutcome(billUpdated: true);
    } on Object catch (error) {
      return LinkedBillUpdateOutcome(billUpdated: true, pdfError: error);
    }
  }
}
