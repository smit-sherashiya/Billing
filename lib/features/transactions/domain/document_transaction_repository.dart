import 'document_transaction.dart';

abstract interface class DocumentTransactionRepository {
  Future<List<DocumentTransaction>> listForFinancialYear(
    String financialYear, {
    DocumentTransactionStatus? status,
  });

  Future<List<DocumentTransaction>> listHistory({
    String query = '',
    String? financialYear,
    DocumentTransactionStatus? status,
  });

  Future<List<String>> listFinancialYears();

  Future<DocumentTransaction?> getByChallanId(int challanId);
}
