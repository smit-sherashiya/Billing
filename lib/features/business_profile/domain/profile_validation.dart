import 'business_profile.dart';

class ProfileValidation {
  static final _gstinPattern = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );
  static final _panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final _ifscPattern = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
  static final _pinPattern = RegExp(r'^[1-9][0-9]{5}$');
  static final _mobilePattern = RegExp(r'^[6-9][0-9]{9}$');
  static final _emailPattern = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );
  static final _financialYearPattern = RegExp(r'^([0-9]{4})-([0-9]{2})$');

  static Map<String, String> validate(BusinessProfileData raw) {
    final data = raw.normalized();
    final errors = <String, String>{};

    void required(String key, String value, String label) {
      if (value.isEmpty) {
        errors[key] = '$label is required.';
      }
    }

    required(
      'legalBusinessName',
      data.legalBusinessName,
      'Legal business name',
    );
    required('displayName', data.displayName, 'Display name');
    required('addressLine1', data.addressLine1, 'Address');
    required('city', data.city, 'City');
    required('state', data.state, 'State');
    required('bankName', data.bankName, 'Bank name');
    required(
      'accountHolderName',
      data.accountHolderName,
      'Account holder name',
    );
    required('accountNumber', data.accountNumber, 'Account number');
    required('branch', data.branch, 'Branch');
    required(
      'authorisedSignatoryName',
      data.authorisedSignatoryName,
      'Authorised signatory',
    );
    required('invoiceTerms', data.invoiceTerms, 'Invoice terms');

    final stateCode = int.tryParse(data.stateCode);
    if (stateCode == null || stateCode < 1 || stateCode > 38) {
      errors['stateCode'] = 'Enter a two-digit Indian state code (01–38).';
    }
    if (!_pinPattern.hasMatch(data.pinCode)) {
      errors['pinCode'] = 'Enter a valid 6-digit PIN code.';
    }
    if (!_mobilePattern.hasMatch(data.mobileNumber)) {
      errors['mobileNumber'] = 'Enter a valid 10-digit Indian mobile number.';
    }
    if (data.email != null && !_emailPattern.hasMatch(data.email!)) {
      errors['email'] = 'Enter a valid email address.';
    }
    if (!_gstinPattern.hasMatch(data.gstin)) {
      errors['gstin'] = 'Enter a valid 15-character GSTIN.';
    } else if (data.gstin.substring(0, 2) != data.stateCode.padLeft(2, '0')) {
      errors['gstin'] = 'GSTIN state code must match the business state code.';
    }
    if (!_panPattern.hasMatch(data.pan)) {
      errors['pan'] = 'Enter a valid 10-character PAN.';
    } else if (_gstinPattern.hasMatch(data.gstin) &&
        data.gstin.substring(2, 12) != data.pan) {
      errors['pan'] = 'PAN must match the PAN embedded in the GSTIN.';
    }
    if (!_ifscPattern.hasMatch(data.ifscCode)) {
      errors['ifscCode'] = 'Enter a valid 11-character IFSC code.';
    }

    final financialYearMatch = _financialYearPattern.firstMatch(
      data.defaultFinancialYear,
    );
    final startYear = financialYearMatch == null
        ? null
        : int.tryParse(financialYearMatch.group(1)!);
    final endYear = financialYearMatch == null
        ? null
        : int.tryParse(financialYearMatch.group(2)!);
    if (startYear == null || endYear != ((startYear + 1) % 100)) {
      errors['defaultFinancialYear'] =
          'Use financial-year format YYYY-YY, for example 2026-27.';
    }

    return errors;
  }
}
