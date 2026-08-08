import 'package:dreamt_billing/features/sales_register/domain/sales_register_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sales_register_test_data.dart';

void main() {
  const validator = SalesRegisterValidator();

  test('approved 2.5% CGST and 2.5% SGST passes validation', () {
    final result = validator.validate([salesRegisterRow()]);

    expect(result.isValid, isTrue);
    expect(result.issues, isEmpty);
  });

  test('IGST Bills block export and report affected Bill numbers', () {
    final result = validator.validate([
      salesRegisterRow(
        billNumber: 7,
        sellerStateCode: '24',
        placeOfSupplyStateCode: '27',
      ),
    ]);

    expect(result.isValid, isFalse);
    expect(result.affectedBillNumbers, [7]);
    expect(result.issues.single.reasons, contains('contains IGST'));
    expect(result.issues.single.reasons, contains('is an interstate supply'));
  });

  test('non-2.5% CGST and SGST Bills block export', () {
    final result = validator.validate([
      salesRegisterRow(billNumber: 12, gstRateBasisPoints: 1200),
    ]);

    expect(result.isValid, isFalse);
    expect(result.affectedBillNumbers, [12]);
    expect(result.issues.single.reasons, contains('total GST is not 5%'));
    expect(
      result.issues.single.reasons,
      contains('CGST/SGST values are not 2.5% each'),
    );
  });

  test('all incompatible Bill numbers are reported without omission', () {
    final result = validator.validate([
      salesRegisterRow(
        billNumber: 8,
        sellerStateCode: '24',
        placeOfSupplyStateCode: '27',
      ),
      salesRegisterRow(billNumber: 3, gstRateBasisPoints: 1200),
    ]);

    expect(result.affectedBillNumbers, [8, 3]);
  });

  test('incomplete authoritative calculations remain blocked', () {
    final result = validator.validate([
      salesRegisterRow(billNumber: 18, incompleteCalculation: true),
    ]);

    expect(result.isValid, isFalse);
    expect(
      result.issues.single.reasons,
      contains('authoritative final calculation is incomplete'),
    );
  });
}
