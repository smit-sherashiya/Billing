import 'broker.dart';

class BrokerValidationService {
  static final _mobilePattern = RegExp(r'^[6-9][0-9]{9}$');
  static final _emailPattern = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );
  static final _pinPattern = RegExp(r'^[1-9][0-9]{5}$');

  Map<String, String> validate(BrokerDetails raw) {
    final broker = raw.normalized();
    final errors = <String, String>{};
    if (broker.brokerName.isEmpty) {
      errors['brokerName'] = 'Broker name is required.';
    }
    if (broker.mobileNumber == null) {
      errors['mobileNumber'] = 'Mobile number is required.';
    } else if (!_mobilePattern.hasMatch(broker.mobileNumber!)) {
      errors['mobileNumber'] = 'Enter a valid 10-digit Indian mobile number.';
    }
    if (broker.alternateMobileNumber != null &&
        !_mobilePattern.hasMatch(broker.alternateMobileNumber!)) {
      errors['alternateMobileNumber'] =
          'Enter a valid 10-digit Indian mobile number.';
    }
    if (broker.email != null && !_emailPattern.hasMatch(broker.email!)) {
      errors['email'] = 'Enter a valid email address.';
    }
    if (broker.pinCode != null && !_pinPattern.hasMatch(broker.pinCode!)) {
      errors['pinCode'] = 'Enter a valid 6-digit Indian PIN code.';
    }
    return errors;
  }
}
