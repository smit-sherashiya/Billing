import '../../bills/domain/bill_repository.dart';
import '../../challans/domain/challan.dart';
import '../../challans/domain/challan_repository.dart';
import '../domain/document_transaction.dart';
import '../domain/document_transaction_repository.dart';

class DriftDocumentTransactionRepository
    implements DocumentTransactionRepository {
  DriftDocumentTransactionRepository(this._challans, this._bills);

  final ChallanRepository _challans;
  final BillRepository _bills;

  @override
  Future<List<DocumentTransaction>> listForFinancialYear(
    String financialYear, {
    DocumentTransactionStatus? status,
  }) async {
    final rows = await _challans.listForFinancialYear(financialYear);
    final projected = await Future.wait(rows.map(_project));
    return [
      for (final item in projected)
        if (status == null || item.status == status) item,
    ];
  }

  @override
  Future<List<DocumentTransaction>> listHistory({
    String query = '',
    String? financialYear,
    DocumentTransactionStatus? status,
  }) async {
    final rows = await _challans.listHistory(financialYear: financialYear);
    final projected = await Future.wait(rows.map(_project));
    final clean = query.trim().toLowerCase();
    final number = int.tryParse(clean);
    return [
      for (final item in projected)
        if ((status == null || item.status == status) &&
            (clean.isEmpty ||
                item.partyName.toLowerCase().contains(clean) ||
                item.documentNumber == number))
          item,
    ];
  }

  @override
  Future<List<String>> listFinancialYears() => _challans.listFinancialYears();

  @override
  Future<DocumentTransaction?> getByChallanId(int challanId) async {
    final challan = await _challans.getById(challanId);
    return challan == null ? null : _project(challan);
  }

  Future<DocumentTransaction> _project(Challan challan) async {
    final bill = await _bills.getByChallanId(challan.id);
    return DocumentTransaction(challan: challan, bill: bill);
  }
}
