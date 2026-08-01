enum SalesRegisterBillStatus {
  finalised('Finalised'),
  cancelled('Cancelled');

  const SalesRegisterBillStatus(this.label);

  final String label;
}

const salesRegisterHeadings = <String>[
  'Sr. No.',
  'Bill No.',
  'Bill Date',
  'Party Name',
  'Party GSTIN',
  'Total Taka',
  'Total Metres',
  'Unit',
  'Rate per Unit',
  'Taxable Amount',
  'CGST Amount (2.5%)',
  'SGST Amount (2.5%)',
  'Bill Amount',
  'Status',
  'Remark',
];

class SalesRegisterRow {
  const SalesRegisterRow({
    required this.billId,
    required this.financialYear,
    required this.billNumber,
    required this.billDate,
    required this.partyName,
    required this.totalTaka,
    required this.totalMetresHundredths,
    required this.unit,
    required this.status,
    required this.gstRateBasisPoints,
    required this.sellerStateCode,
    required this.placeOfSupplyStateCode,
    this.partyGstin,
    this.ratePaisePerUnit,
    this.taxableAmountPaise,
    this.cgstPaise,
    this.sgstPaise,
    this.igstPaise,
    this.finalAmountPaise,
    this.remark,
  });

  final int billId;
  final String financialYear;
  final int billNumber;
  final DateTime billDate;
  final String partyName;
  final String? partyGstin;
  final int totalTaka;
  final int totalMetresHundredths;
  final String unit;
  final int? ratePaisePerUnit;
  final int? taxableAmountPaise;
  final int? cgstPaise;
  final int? sgstPaise;
  final int? igstPaise;
  final int? finalAmountPaise;
  final SalesRegisterBillStatus status;
  final String? remark;
  final int gstRateBasisPoints;
  final String sellerStateCode;
  final String placeOfSupplyStateCode;
}
