import 'sales_register_row.dart';

class SalesRegisterValidationIssue {
  const SalesRegisterValidationIssue({
    required this.billNumber,
    required this.reasons,
  });

  final int billNumber;
  final List<String> reasons;
}

class SalesRegisterValidationResult {
  const SalesRegisterValidationResult(this.issues);

  final List<SalesRegisterValidationIssue> issues;

  bool get isValid => issues.isEmpty;
  List<int> get affectedBillNumbers =>
      issues.map((issue) => issue.billNumber).toList(growable: false);
}

class SalesRegisterValidator {
  const SalesRegisterValidator();

  static const approvedTotalGstBasisPoints = 500;
  static const approvedComponentBasisPoints = 250;

  SalesRegisterValidationResult validate(List<SalesRegisterRow> rows) {
    final issues = <SalesRegisterValidationIssue>[];
    for (final row in rows) {
      final reasons = <String>[];
      final taxable = row.taxableAmountPaise;
      final cgst = row.cgstPaise;
      final sgst = row.sgstPaise;
      final igst = row.igstPaise;
      if (row.ratePaisePerUnit == null ||
          taxable == null ||
          cgst == null ||
          sgst == null ||
          igst == null ||
          row.finalAmountPaise == null) {
        reasons.add('authoritative final calculation is incomplete');
      }
      if (row.gstRateBasisPoints != approvedTotalGstBasisPoints) {
        reasons.add('total GST is not 5%');
      }
      if (igst != null && igst != 0) {
        reasons.add('contains IGST');
      }
      if (row.sellerStateCode != row.placeOfSupplyStateCode) {
        reasons.add('is an interstate supply');
      }
      if (taxable != null && cgst != null && sgst != null) {
        final expectedComponent = _roundHalfUp(
          taxable * approvedComponentBasisPoints,
          10000,
        );
        if (cgst != expectedComponent || sgst != expectedComponent) {
          reasons.add('CGST/SGST values are not 2.5% each');
        }
      }
      if (reasons.isNotEmpty) {
        issues.add(
          SalesRegisterValidationIssue(
            billNumber: row.billNumber,
            reasons: List.unmodifiable(reasons),
          ),
        );
      }
    }
    return SalesRegisterValidationResult(List.unmodifiable(issues));
  }

  int _roundHalfUp(int numerator, int denominator) =>
      (numerator + denominator ~/ 2) ~/ denominator;
}
