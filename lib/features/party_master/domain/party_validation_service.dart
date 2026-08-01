import 'party.dart';

class PartyValidationService {
  static final _mobilePattern = RegExp(r'^[6-9][0-9]{9}$');
  static final _emailPattern = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );
  static final _pinPattern = RegExp(r'^[1-9][0-9]{5}$');
  static final _stateCodePattern = RegExp(r'^[0-9]{2}$');
  static final _panPattern = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final _gstinPattern = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );

  Map<String, String> validate(PartyDetails raw) {
    final party = raw.normalized();
    final errors = <String, String>{};
    if (party.partyName.isEmpty) {
      errors['partyName'] = 'Party/legal name is required.';
    }
    _validateMobile('mobileNumber', party.mobileNumber, errors);
    _validateMobile(
      'alternateMobileNumber',
      party.alternateMobileNumber,
      errors,
    );
    if (party.email != null && !_emailPattern.hasMatch(party.email!)) {
      errors['email'] = 'Enter a valid email address.';
    }
    _validatePin('billingPinCode', party.billingPinCode, errors);
    _validateStateCode('billingStateCode', party.billingStateCode, errors);
    if (!party.shippingSameAsBilling) {
      _validatePin('shippingPinCode', party.shippingPinCode, errors);
      _validateStateCode('shippingStateCode', party.shippingStateCode, errors);
    }
    if (party.pan != null && !_panPattern.hasMatch(party.pan!)) {
      errors['pan'] = 'Enter a valid 10-character PAN.';
    }
    if (party.gstRegistered && party.gstin == null) {
      errors['gstin'] = 'GSTIN is required for a GST-registered party.';
    } else if (party.gstin != null && !_gstinPattern.hasMatch(party.gstin!)) {
      errors['gstin'] = 'Enter a valid 15-character GSTIN.';
    } else if (party.gstin != null &&
        party.billingStateCode != null &&
        party.gstin!.substring(0, 2) != party.billingStateCode) {
      errors['gstin'] = 'GSTIN prefix must match the billing state code.';
    }
    return errors;
  }

  void _validateMobile(String key, String? value, Map<String, String> errors) {
    if (value != null && !_mobilePattern.hasMatch(value)) {
      errors[key] = 'Enter a valid 10-digit Indian mobile number.';
    }
  }

  void _validatePin(String key, String? value, Map<String, String> errors) {
    if (value != null && !_pinPattern.hasMatch(value)) {
      errors[key] = 'Enter a valid 6-digit Indian PIN code.';
    }
  }

  void _validateStateCode(
    String key,
    String? value,
    Map<String, String> errors,
  ) {
    final number = value == null ? null : int.tryParse(value);
    if (value != null &&
        (!_stateCodePattern.hasMatch(value) ||
            number == null ||
            number < 1 ||
            number > 38)) {
      errors[key] = 'Enter a two-digit Indian state code (01–38).';
    }
  }
}
