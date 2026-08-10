import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = BillCalculator();

  test('reference same-state calculation is exact and reconciled', () {
    final result = calculator.calculate(
      totalMetresHundredths: 297050,
      ratePaisePerMetre: 2650,
      gstRateBasisPoints: 500,
      sellerStateCode: '24',
      placeOfSupplyStateCode: '24',
    );

    expect(result.taxableAmountPaise, 7871825);
    expect(result.cgstPaise, 196796);
    expect(result.sgstPaise, 196796);
    expect(result.igstPaise, 0);
    expect(result.totalTaxPaise, 393592);
    expect(result.preRoundTotalPaise, 8265417);
    expect(result.roundOffPaise, -17);
    expect(result.finalAmountPaise, 8265400);
    expect(
      result.amountInWords,
      'Eighty Two Thousand Six Hundred Fifty Four Only',
    );
  });

  test(
    'monetary display uses Indian digit grouping without precision loss',
    () {
      expect(formatIndianPaise(2970000), '29,700.00');
      expect(formatIndianPaise(12545000), '1,25,450.00');
      expect(formatIndianPaise(-12545000), '-1,25,450.00');
    },
  );

  test('interstate calculation uses only configurable IGST', () {
    final result = calculator.calculate(
      totalMetresHundredths: 297050,
      ratePaisePerMetre: 2650,
      gstRateBasisPoints: 1200,
      sellerStateCode: '24',
      placeOfSupplyStateCode: '27',
    );
    expect(result.cgstPaise, 0);
    expect(result.sgstPaise, 0);
    expect(result.igstPaise, 944619);
    expect(result.totalTaxPaise, result.igstPaise);
  });

  test('taxable multiplication has no binary floating-point drift', () {
    final result = calculator.calculate(
      totalMetresHundredths: 101,
      ratePaisePerMetre: 101,
      gstRateBasisPoints: 0,
      sellerStateCode: '24',
      placeOfSupplyStateCode: '24',
    );
    expect(result.taxableAmountPaise, 102);
  });

  test('whole-rupee half-up handles positive, negative and exact half', () {
    BillCalculation calculate(int hundredths) => calculator.calculate(
      totalMetresHundredths: hundredths,
      ratePaisePerMetre: 100,
      gstRateBasisPoints: 0,
      sellerStateCode: '24',
      placeOfSupplyStateCode: '24',
    );

    expect(calculate(149).roundOffPaise, -49);
    expect(calculate(151).roundOffPaise, 49);
    expect(calculate(150).roundOffPaise, 50);
  });

  test('amount in words uses Indian numbering through crores', () {
    expect(IndianAmountInWords.convert(0), 'Zero Only');
    expect(IndianAmountInWords.convert(100), 'One Hundred Only');
    expect(IndianAmountInWords.convert(1000), 'One Thousand Only');
    expect(
      IndianAmountInWords.convert(125000),
      'One Lakh Twenty Five Thousand Only',
    );
    expect(
      IndianAmountInWords.convert(12345678),
      'One Crore Twenty Three Lakh Forty Five Thousand Six Hundred '
      'Seventy Eight Only',
    );
  });

  test('due date handles zero, month end, year end and leap year', () {
    BillDraft draft(DateTime date, int days) => BillDraft(
      billDate: date,
      supplyDate: date,
      dueDays: days,
      placeOfSupplyState: 'Gujarat',
      placeOfSupplyStateCode: '24',
    );

    expect(
      draft(DateTime.utc(2026, 1, 31), 0).dueDate,
      DateTime.utc(2026, 1, 31),
    );
    expect(
      draft(DateTime.utc(2026, 1, 31), 30).dueDate,
      DateTime.utc(2026, 3, 2),
    );
    expect(
      draft(DateTime.utc(2026, 12, 31), 1).dueDate,
      DateTime.utc(2027, 1, 1),
    );
    expect(
      draft(DateTime.utc(2028, 2, 28), 1).dueDate,
      DateTime.utc(2028, 2, 29),
    );
  });

  test('rate parsing requires positive values with at most two decimals', () {
    expect(ExactRate.parse('26.50').paisePerMetre, 2650);
    expect(() => ExactRate.parse('0'), throwsFormatException);
    expect(() => ExactRate.parse('1.001'), throwsFormatException);
  });
}
