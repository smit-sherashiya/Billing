import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';

SalesRegisterRow salesRegisterRow({
  int billId = 1,
  String financialYear = '2026-27',
  int billNumber = 1,
  DateTime? billDate,
  String partyName = 'Aarav Textiles',
  String? partyGstin = '24ABCDE1234F1Z5',
  int totalTaka = 48,
  int totalMetresHundredths = 297050,
  String unit = 'MTR',
  int ratePaisePerUnit = 2650,
  int gstRateBasisPoints = 500,
  String sellerStateCode = '24',
  String placeOfSupplyStateCode = '24',
  SalesRegisterBillStatus status = SalesRegisterBillStatus.finalised,
  String? remark = 'Handle with care',
}) {
  final calculation = const BillCalculator().calculate(
    totalMetresHundredths: totalMetresHundredths,
    ratePaisePerMetre: ratePaisePerUnit,
    gstRateBasisPoints: gstRateBasisPoints,
    sellerStateCode: sellerStateCode,
    placeOfSupplyStateCode: placeOfSupplyStateCode,
  );
  return SalesRegisterRow(
    billId: billId,
    financialYear: financialYear,
    billNumber: billNumber,
    billDate: billDate ?? DateTime.utc(2026, 8, 1),
    partyName: partyName,
    partyGstin: partyGstin,
    totalTaka: totalTaka,
    totalMetresHundredths: totalMetresHundredths,
    unit: unit,
    ratePaisePerUnit: ratePaisePerUnit,
    taxableAmountPaise: calculation.taxableAmountPaise,
    cgstPaise: calculation.cgstPaise,
    sgstPaise: calculation.sgstPaise,
    igstPaise: calculation.igstPaise,
    finalAmountPaise: calculation.finalAmountPaise,
    status: status,
    remark: remark,
    gstRateBasisPoints: gstRateBasisPoints,
    sellerStateCode: sellerStateCode,
    placeOfSupplyStateCode: placeOfSupplyStateCode,
  );
}
