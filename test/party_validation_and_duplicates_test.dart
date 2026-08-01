import 'package:dreamt_billing/features/party_master/domain/party.dart';
import 'package:dreamt_billing/features/party_master/domain/party_duplicate_detector.dart';
import 'package:dreamt_billing/features/party_master/domain/party_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';

void main() {
  final validator = PartyValidationService();

  test('GSTIN is optional for an unregistered party', () {
    final errors = validator.validate(
      validParty(gstRegistered: false, gstin: null, pan: null),
    );
    expect(errors, isEmpty);
  });

  test('GSTIN is required for a registered party', () {
    final errors = validator.validate(
      validParty(gstRegistered: true, gstin: null),
    );
    expect(errors, contains('gstin'));
  });

  test('invalid PAN, GSTIN, state code, and PIN are rejected', () {
    final value = PartyDetails(
      partyName: 'Invalid Party',
      billingStateCode: '99',
      billingPinCode: '123',
      gstRegistered: true,
      gstin: 'INVALID',
      pan: 'INVALID',
    );
    final errors = validator.validate(value);
    expect(errors, contains('pan'));
    expect(errors, contains('gstin'));
    expect(errors, contains('billingStateCode'));
    expect(errors, contains('billingPinCode'));
  });

  test('shipping fields are ignored and cleared when same as billing', () {
    final value = PartyDetails(
      partyName: 'Same Address Party',
      shippingSameAsBilling: true,
      shippingStateCode: 'bad',
      shippingPinCode: 'bad',
    );
    expect(validator.validate(value), isEmpty);
    expect(value.normalized().shippingStateCode, isNull);
    expect(value.normalized().shippingPinCode, isNull);
  });

  test('shipping validation applies only when shipping differs', () {
    final errors = validator.validate(
      const PartyDetails(
        partyName: 'Different Address Party',
        shippingSameAsBilling: false,
        shippingStateCode: '99',
        shippingPinCode: '123',
      ),
    );
    expect(errors, contains('shippingStateCode'));
    expect(errors, contains('shippingPinCode'));
  });

  test('duplicate detector flags exact GSTIN and requires confirmation', () {
    final existing = Party(
      id: 1,
      details: validParty(),
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final matches = const PartyDuplicateDetector().findMatches(
      validParty(partyName: 'Different Name', mobileNumber: '9000000000'),
      [existing],
    );
    expect(matches, hasLength(1));
    expect(matches.single.reasons, contains(PartyDuplicateReason.exactGstin));
    expect(matches.single.requiresExplicitConfirmation, isTrue);
  });

  test('duplicate detector flags strongly similar names', () {
    final existing = Party(
      id: 1,
      details: validParty(partyName: 'Aarav Textiles'),
      isActive: true,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    final matches = const PartyDuplicateDetector().findMatches(
      validParty(
        partyName: 'Aarav Textile',
        mobileNumber: '9000000000',
        gstin: '24FGHIJ5678K1Z5',
        pan: 'FGHIJ5678K',
      ),
      [existing],
    );
    expect(matches.single.reasons, contains(PartyDuplicateReason.similarName));
  });
}
