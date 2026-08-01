import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/bills/domain/bill_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validation = BillValidationService();

  BillDraft draft({
    int dueDays = 30,
    ExactRate? rate,
    String state = 'Gujarat',
    String stateCode = '24',
    String? remark,
  }) => BillDraft(
    billDate: DateTime.utc(2026, 8, 1),
    supplyDate: DateTime.utc(2026, 8, 1),
    dueDays: dueDays,
    rate: rate,
    placeOfSupplyState: state,
    placeOfSupplyStateCode: stateCode,
    remark: remark,
  );

  test('Draft allows missing Rate but finalisation requires it', () {
    expect(validation.validateDraft(draft()), isEmpty);
    expect(validation.validateForFinalisation(draft()), contains('rate'));
    expect(
      validation.validateForFinalisation(draft(rate: ExactRate.parse('26.50'))),
      isEmpty,
    );
  });

  test('Due Days boundary is zero through ten years', () {
    expect(validation.validateDraft(draft(dueDays: 0)), isEmpty);
    expect(validation.validateDraft(draft(dueDays: 3650)), isEmpty);
    expect(validation.validateDraft(draft(dueDays: -1)), contains('dueDays'));
    expect(validation.validateDraft(draft(dueDays: 3651)), contains('dueDays'));
  });

  test('state code, state and safe PDF remark are validated', () {
    expect(
      validation
          .validateDraft(
            draft(
              state: '',
              stateCode: '2',
              remark: 'R' * (BillValidationService.maximumRemarkLength + 1),
            ),
          )
          .keys,
      containsAll({'placeOfSupplyState', 'placeOfSupplyStateCode', 'remark'}),
    );
  });
}
