import 'bill.dart';

class BillValidationService {
  const BillValidationService();

  static const int maximumDueDays = 3650;
  static const int maximumRemarkLength = 500;
  static const int approvedTotalGstBasisPoints = 500;
  static const int approvedComponentGstBasisPoints = 250;

  Map<String, String> validateDraft(BillDraft draft) {
    final errors = <String, String>{};
    if (draft.dueDays < 0 || draft.dueDays > maximumDueDays) {
      errors['dueDays'] = 'Due Days must be between 0 and $maximumDueDays.';
    }
    final state = draft.placeOfSupplyState.trim();
    final stateCode = draft.placeOfSupplyStateCode.trim();
    if (state.isEmpty) {
      errors['placeOfSupplyState'] = 'Place of Supply state is required.';
    }
    if (!RegExp(r'^[0-9]{2}$').hasMatch(stateCode)) {
      errors['placeOfSupplyStateCode'] =
          'Place of Supply state code must contain two digits.';
    }
    if ((draft.remark?.trim().length ?? 0) > maximumRemarkLength) {
      errors['remark'] =
          'Bill Remark must not exceed $maximumRemarkLength characters.';
    }
    return errors;
  }

  Map<String, String> validateForSave(
    BillDraft draft, {
    required int gstRateBasisPoints,
    required String sellerStateCode,
  }) {
    return validateDraft(draft)..addAll(
      validateV1TaxPolicy(
        gstRateBasisPoints: gstRateBasisPoints,
        sellerStateCode: sellerStateCode,
        placeOfSupplyStateCode: draft.placeOfSupplyStateCode,
      ),
    );
  }

  Map<String, String> validateForFinalisation(
    BillDraft draft, {
    required int gstRateBasisPoints,
    required String sellerStateCode,
  }) {
    final errors = validateForSave(
      draft,
      gstRateBasisPoints: gstRateBasisPoints,
      sellerStateCode: sellerStateCode,
    );
    if (draft.rate == null) {
      errors['rate'] = 'Rate is required before finalising the Bill.';
    }
    return errors;
  }

  Map<String, String> validateV1TaxPolicy({
    required int gstRateBasisPoints,
    required String sellerStateCode,
    required String placeOfSupplyStateCode,
  }) {
    final errors = <String, String>{};
    if (gstRateBasisPoints != approvedTotalGstBasisPoints) {
      errors['gstRate'] =
          'SpeedyBill v1.0 supports only 5% GST '
          '(CGST 2.5% + SGST 2.5%).';
    }
    final sellerCode = sellerStateCode.trim();
    final supplyCode = placeOfSupplyStateCode.trim();
    if (RegExp(r'^[0-9]{2}$').hasMatch(sellerCode) &&
        RegExp(r'^[0-9]{2}$').hasMatch(supplyCode) &&
        sellerCode != supplyCode) {
      errors['placeOfSupplyStateCode'] =
          'Interstate/IGST Bills are not supported in SpeedyBill v1.0.';
    }
    return errors;
  }

  Map<String, String> validatePersistedTaxPolicy(Bill bill) {
    final errors = validateV1TaxPolicy(
      gstRateBasisPoints: bill.quality.gstRateBasisPoints,
      sellerStateCode: bill.company.stateCode,
      placeOfSupplyStateCode: bill.placeOfSupplyStateCode,
    );
    final calculation = bill.calculation;
    if (calculation == null) return errors;
    if (calculation.igstPaise != 0) {
      errors['taxCalculation'] =
          'This Bill contains unsupported legacy IGST data. '
          'Its historical values were not changed.';
      return errors;
    }
    final expectedComponent = _roundHalfUp(
      calculation.taxableAmountPaise * approvedComponentGstBasisPoints,
      10000,
    );
    if (calculation.cgstPaise != expectedComponent ||
        calculation.sgstPaise != expectedComponent) {
      errors['taxCalculation'] =
          'This Bill does not contain the required 2.5% CGST and 2.5% SGST.';
    }
    return errors;
  }

  int _roundHalfUp(int numerator, int denominator) =>
      (numerator + denominator ~/ 2) ~/ denominator;
}

class BillValidationException implements Exception {
  const BillValidationException(this.errors);

  final Map<String, String> errors;

  @override
  String toString() => 'Bill validation failed: ${errors.values.join(' ')}';
}
