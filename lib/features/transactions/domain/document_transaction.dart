import '../../bills/domain/bill.dart';
import '../../challans/domain/challan.dart';

enum DocumentTransactionStatus {
  billPending('Bill Pending'),
  billDraft('Bill Draft'),
  billed('Billed'),
  cancelled('Cancelled'),
  billCancelled('Bill Cancelled');

  const DocumentTransactionStatus(this.label);
  final String label;
}

class DocumentTransaction {
  const DocumentTransaction({required this.challan, this.bill});

  final Challan challan;
  final Bill? bill;

  int get sourceId => challan.id;
  String get financialYear => challan.financialYear;
  int get documentNumber => challan.documentNumber;
  String get partyName => bill?.party.partyName ?? challan.party.partyName;
  int get totalTaka => bill?.totalTaka ?? challan.totalTaka;
  String get totalMetres =>
      bill?.totalMetresFormatted ?? challan.totalMetresFormatted;
  DateTime get displayDate => bill?.billDate ?? challan.challanDate;

  DocumentTransactionStatus get status {
    final linkedBill = bill;
    if (linkedBill?.status == BillStatus.cancelled) {
      return DocumentTransactionStatus.billCancelled;
    }
    if (linkedBill?.status == BillStatus.finalised) {
      return DocumentTransactionStatus.billed;
    }
    if (linkedBill?.status == BillStatus.draft) {
      return DocumentTransactionStatus.billDraft;
    }
    if (challan.status == ChallanStatus.cancelled) {
      return DocumentTransactionStatus.cancelled;
    }
    return DocumentTransactionStatus.billPending;
  }

  bool get hasBill => bill != null;
  bool get isFinalBill => bill?.status == BillStatus.finalised;
  String get badgePrefix =>
      isFinalBill || bill?.status == BillStatus.cancelled ? 'BILL' : 'CH';
}
