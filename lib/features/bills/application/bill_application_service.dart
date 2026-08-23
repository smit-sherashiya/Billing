import '../../challans/domain/challan.dart';
import '../domain/bill.dart';
import '../domain/bill_pdf_service.dart';
import '../domain/bill_repository.dart';

typedef LinkedTransactionCanceller =
    Future<LinkedCancellationOutcome> Function(int challanId, {String? reason});

class LinkedCancellationOutcome {
  const LinkedCancellationOutcome({this.pdfError, this.linkedBillPdfError});

  final Object? pdfError;
  final Object? linkedBillPdfError;
}

class BillCancellationOutcome {
  const BillCancellationOutcome({
    required this.bill,
    this.challanPdfError,
    this.billPdfError,
  });

  final Bill bill;
  final Object? challanPdfError;
  final Object? billPdfError;

  bool get pdfGenerated => challanPdfError == null && billPdfError == null;
}

class BillSaveOutcome {
  const BillSaveOutcome({
    required this.bill,
    this.pdfError,
    this.latestPdfPath,
  });

  final Bill bill;
  final Object? pdfError;
  final String? latestPdfPath;

  bool get pdfGenerated => pdfError == null;
}

class BillApplicationService {
  BillApplicationService({
    required BillRepository repository,
    required BillPdfService pdfService,
    LinkedTransactionCanceller? cancelLinkedTransaction,
  }) : _repository = repository,
       _pdfService = pdfService,
       _cancelLinkedTransaction = cancelLinkedTransaction;

  final BillRepository _repository;
  final BillPdfService _pdfService;
  final LinkedTransactionCanceller? _cancelLinkedTransaction;

  Future<Bill> openOrCreateDraft(Challan challan) =>
      _repository.getOrCreateDraft(challan);

  Future<Bill> saveDraft(int id, BillDraft draft) =>
      _repository.saveDraft(id, draft);

  Future<BillSaveOutcome> finalise(int id, BillDraft draft) async {
    final bill = await _repository.finalise(id, draft);
    return _generateWithoutLosing(bill);
  }

  Future<BillSaveOutcome> saveEdit(int id, BillDraft draft) async {
    final bill = await _repository.update(id, draft);
    if (bill.status != BillStatus.finalised) {
      return BillSaveOutcome(bill: bill);
    }
    return _generateWithoutLosing(bill);
  }

  Future<BillSaveOutcome> regeneratePdf(int id) async {
    final bill = await _repository.getById(id);
    if (bill == null) throw StateError('Bill $id was not found.');
    if (bill.status == BillStatus.draft) {
      throw StateError('A Draft Bill has no final PDF.');
    }
    return _generateWithoutLosing(bill);
  }

  Future<BillCancellationOutcome> cancel(int id, {String? reason}) async {
    final existing = await _repository.getById(id);
    if (existing == null) throw StateError('Bill $id was not found.');
    final cancelLinkedTransaction = _cancelLinkedTransaction;
    if (cancelLinkedTransaction == null) {
      return BillCancellationOutcome(
        bill: await _repository.cancel(id, reason: reason),
      );
    }
    final linkedOutcome = await cancelLinkedTransaction(
      existing.challanId,
      reason: reason,
    );
    return BillCancellationOutcome(
      bill: (await _repository.getById(id))!,
      challanPdfError: linkedOutcome.pdfError,
      billPdfError: linkedOutcome.linkedBillPdfError,
    );
  }

  Future<BillSaveOutcome> _generateWithoutLosing(Bill bill) async {
    try {
      final generated = await _pdfService.generateAndSave(bill);
      await _repository.recordGeneratedPdf(
        billId: bill.id,
        challanId: bill.challanId,
        revisionNumber: bill.currentRevision,
        filePath: generated.filePath,
        contentSha256: generated.contentSha256,
      );
      return BillSaveOutcome(
        bill: (await _repository.getById(bill.id)) ?? bill,
        latestPdfPath: generated.userFacingFilePath,
      );
    } on Object catch (error) {
      return BillSaveOutcome(bill: bill, pdfError: error);
    }
  }
}
