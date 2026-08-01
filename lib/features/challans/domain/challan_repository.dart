import 'challan.dart';

abstract interface class ChallanRepository {
  Future<Challan> create(ChallanDraft draft, {required String saveToken});

  Future<Challan> update(int id, ChallanDraft draft);

  Future<Challan> cancel(int id, {String? reason});

  Future<Challan?> getById(int id);

  Future<List<Challan>> listForFinancialYear(String financialYear);

  Future<List<Challan>> listHistory({
    String query = '',
    String? financialYear,
    ChallanStatus? status,
  });

  Future<List<Challan>> listForParty(int partyId);

  Future<List<String>> listFinancialYears();

  Future<List<ChallanRevision>> listRevisions(int challanId);

  Future<void> recordGeneratedPdf({
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  });

  Future<ChallanPdfRecord?> getCurrentPdf(int challanId);
}
