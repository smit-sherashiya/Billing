import 'package:dreamt_billing/core/dates/indian_financial_year.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';

void main() {
  final validation = ChallanValidationService();

  test('Indian FY changes exactly between 31 March and 1 April', () {
    expect(IndianFinancialYear.fromDate(DateTime.utc(2027, 3, 31)), '2026-27');
    expect(IndianFinancialYear.fromDate(DateTime.utc(2027, 4, 1)), '2027-28');
  });

  test('Challan Date must belong to the draft financial year', () {
    final mismatch = testChallanDraft(
      financialYear: '2026-27',
      challanDate: DateTime.utc(2027, 4, 1),
    );

    expect(
      validation.validate(mismatch)['challanDate'],
      'Challan Date must remain within FY 2026-27.',
    );
  });

  test('Metres uses exact integer hundredths and preserves decimal totals', () {
    expect(Metres.parse('12.34').hundredths, 1234);
    expect(Metres.parse('0.01').hundredths, 1);
    expect(Metres.fromHundredths(1230).formatted, '12.3');
    expect(() => Metres.parse('1.234'), throwsA(isA<FormatException>()));
    expect(() => Metres.parse('0'), throwsA(isA<FormatException>()));
  });

  test('accepts 1 through 48 Taka entries', () {
    expect(validation.validate(testChallanDraft(takaCount: 1)), isEmpty);
    expect(validation.validate(testChallanDraft(takaCount: 48)), isEmpty);
  });

  test('rejects 49th Taka entry', () {
    expect(
      validation.validate(testChallanDraft(takaCount: 49))['takaEntries'],
      contains('at most 48'),
    );
  });

  test('preserves leading zeros and rejects duplicate normalized Taka', () {
    final leadingZero = ChallanTakaEntry(
      serialNumber: 1,
      takaNumber: '0007',
      metres: Metres.parse('1.25'),
    );
    expect(leadingZero.takaNumber, '0007');

    final base = testChallanDraft();
    final duplicate = ChallanDraft(
      financialYear: base.financialYear,
      challanDate: base.challanDate,
      company: base.company,
      partyId: base.partyId,
      party: base.party,
      broker: base.broker,
      quality: base.quality,
      takaEntries: [
        ChallanTakaEntry(
          serialNumber: 1,
          takaNumber: ' ab-01 ',
          metres: Metres.parse('1'),
        ),
        ChallanTakaEntry(
          serialNumber: 2,
          takaNumber: 'AB-01',
          metres: Metres.parse('2'),
        ),
      ],
    );
    expect(validation.validate(duplicate)['taka.1'], 'Duplicate Taka number.');
  });

  test('remarks are trimmed by persistence and limited for compact PDF', () {
    final tooLong = testChallanDraft(
      remarks: List.filled(
        ChallanValidationService.maximumRemarksLength + 1,
        'x',
      ).join(),
    );
    expect(validation.validate(tooLong)['remarks'], isNotNull);
  });
}
