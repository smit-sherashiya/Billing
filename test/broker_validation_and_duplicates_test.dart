import 'package:dreamt_billing/features/broker_master/domain/broker.dart';
import 'package:dreamt_billing/features/broker_master/domain/broker_duplicate_detector.dart';
import 'package:dreamt_billing/features/broker_master/domain/broker_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';

void main() {
  final validator = BrokerValidationService();

  test('valid broker passes optional field validation', () {
    expect(validator.validate(validBroker()), isEmpty);
  });

  test('broker name is required and optional fields validate when entered', () {
    const broker = BrokerDetails(
      brokerName: ' ',
      mobileNumber: '123',
      alternateMobileNumber: 'invalid',
      email: 'invalid',
      pinCode: '123',
    );
    final errors = validator.validate(broker);
    expect(errors, contains('brokerName'));
    expect(errors, contains('mobileNumber'));
    expect(errors, contains('alternateMobileNumber'));
    expect(errors, contains('email'));
    expect(errors, contains('pinCode'));
  });

  test('duplicate warning detects exact mobile and similar name', () {
    final existing = Broker(
      id: 1,
      details: validBroker(),
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final matches = const BrokerDuplicateDetector().findMatches(
      validBroker(brokerName: 'Mehta Brokerages'),
      [existing],
    );
    expect(matches, hasLength(1));
    expect(matches.single.reasons, contains(BrokerDuplicateReason.exactMobile));
    expect(matches.single.reasons, contains(BrokerDuplicateReason.similarName));
  });
}
