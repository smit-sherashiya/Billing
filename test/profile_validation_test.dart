import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/business_profile/domain/profile_validation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_data.dart';

void main() {
  test('valid business profile passes validation', () {
    expect(ProfileValidation.validate(validBusinessProfile()), isEmpty);
  });

  test('GSTIN, PAN, state code, IFSC, and financial year are validated', () {
    final invalid = BusinessProfileData(
      legalBusinessName: 'JAY TEX',
      displayName: 'JAY TEX',
      addressLine1: 'Address',
      city: 'Surat',
      state: 'Gujarat',
      stateCode: '99',
      pinCode: '000000',
      mobileNumber: '123',
      gstin: 'INVALID',
      pan: 'INVALID',
      bankName: 'Bank',
      accountHolderName: 'JAY TEX',
      accountNumber: '1234',
      ifscCode: 'INVALID',
      branch: 'Branch',
      authorisedSignatoryName: 'Signer',
      invoiceTerms: 'Terms',
      defaultFinancialYear: '2026',
    );
    final errors = ProfileValidation.validate(invalid);

    expect(errors, containsPair('stateCode', isNotEmpty));
    expect(errors, containsPair('gstin', isNotEmpty));
    expect(errors, containsPair('pan', isNotEmpty));
    expect(errors, containsPair('ifscCode', isNotEmpty));
    expect(errors, containsPair('defaultFinancialYear', isNotEmpty));
  });
}
