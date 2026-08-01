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
  Future<LinkedBillUpdateOutcome> onChallanEdited(Challan challan) async {
    final bill = await _repository.syncFromChallan(challan);
    if (bill == null || bill.status != BillStatus.finalised) {
      return LinkedBillUpdateOutcome(billUpdated: bill != null);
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
