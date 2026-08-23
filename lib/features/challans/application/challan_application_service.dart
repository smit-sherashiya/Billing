import '../domain/challan.dart';
import '../domain/challan_pdf_service.dart';
import '../domain/challan_repository.dart';
import '../domain/linked_bill_update_hook.dart';

class ChallanSaveOutcome {
  const ChallanSaveOutcome({
    required this.challan,
    this.pdfError,
    this.linkedBillPdfError,
    this.latestPdfPath,
  });

  final Challan challan;
  final Object? pdfError;
  final Object? linkedBillPdfError;
  final String? latestPdfPath;

  bool get pdfGenerated => pdfError == null;
}

class ChallanApplicationService {
  ChallanApplicationService({
    required ChallanRepository repository,
    required ChallanPdfService pdfService,
    LinkedBillUpdateHook linkedBillUpdateHook =
        const NoOpLinkedBillUpdateHook(),
  }) : _repository = repository,
       _pdfService = pdfService,
       _linkedBillUpdateHook = linkedBillUpdateHook;

  final ChallanRepository _repository;
  final ChallanPdfService _pdfService;
  final LinkedBillUpdateHook _linkedBillUpdateHook;

  Future<ChallanSaveOutcome> saveNew(
    ChallanDraft draft, {
    required String saveToken,
  }) async {
    final challan = await _repository.create(draft, saveToken: saveToken);
    return _generateWithoutLosing(challan);
  }

  Future<ChallanSaveOutcome> saveEdit(int id, ChallanDraft draft) async {
    final challan = await _repository.update(
      id,
      draft,
      updateLinkedDocuments: (updated) async {
        await _linkedBillUpdateHook.synchronizeForChallanEdit(updated);
      },
    );
    final linkedOutcome = await _linkedBillUpdateHook
        .regenerateAfterChallanEdit(challan);
    final outcome = await _generateWithoutLosing(challan);
    return ChallanSaveOutcome(
      challan: outcome.challan,
      pdfError: outcome.pdfError,
      linkedBillPdfError: linkedOutcome.pdfError,
      latestPdfPath: outcome.latestPdfPath,
    );
  }

  Future<ChallanSaveOutcome> regeneratePdf(int id) async {
    final challan = await _repository.getById(id);
    if (challan == null) {
      throw StateError('Challan $id was not found.');
    }
    final linkedOutcome = challan.status == ChallanStatus.cancelled
        ? await _linkedBillUpdateHook.regenerateAfterCancellation(challan)
        : null;
    final outcome = await _generateWithoutLosing(challan);
    return ChallanSaveOutcome(
      challan: outcome.challan,
      pdfError: outcome.pdfError,
      linkedBillPdfError: linkedOutcome?.pdfError,
      latestPdfPath: outcome.latestPdfPath,
    );
  }

  Future<ChallanSaveOutcome> cancel(int id, {String? reason}) async {
    final challan = await _repository.cancel(id, reason: reason);
    Object? linkedPdfError;
    try {
      final linkedOutcome = await _linkedBillUpdateHook
          .regenerateAfterCancellation(challan);
      linkedPdfError = linkedOutcome.pdfError;
    } on Object catch (error) {
      // Cancellation is already committed. Treat any subsequent linked-PDF
      // work as retryable output failure rather than a failed cancellation.
      linkedPdfError = error;
    }
    final outcome = await _generateWithoutLosing(challan);
    return ChallanSaveOutcome(
      challan: outcome.challan,
      pdfError: outcome.pdfError,
      linkedBillPdfError: linkedPdfError,
      latestPdfPath: outcome.latestPdfPath,
    );
  }

  Future<ChallanSaveOutcome> _generateWithoutLosing(Challan challan) async {
    try {
      final generated = await _pdfService.generateAndSave(challan);
      await _repository.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: generated.filePath,
        contentSha256: generated.contentSha256,
      );
      return ChallanSaveOutcome(
        challan: (await _repository.getById(challan.id)) ?? challan,
        latestPdfPath: generated.userFacingFilePath,
      );
    } on Object catch (error) {
      return ChallanSaveOutcome(challan: challan, pdfError: error);
    }
  }
}
