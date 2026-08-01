import '../../../core/validation/text_normalization.dart';

class BrokerDetails {
  const BrokerDetails({
    required this.brokerName,
    this.contactPersonName,
    this.mobileNumber,
    this.alternateMobileNumber,
    this.email,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pinCode,
    this.notes,
  });

  final String brokerName;
  final String? contactPersonName;
  final String? mobileNumber;
  final String? alternateMobileNumber;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pinCode;
  final String? notes;

  BrokerDetails normalized() {
    return BrokerDetails(
      brokerName: TextNormalization.requiredText(brokerName),
      contactPersonName: TextNormalization.optionalText(contactPersonName),
      mobileNumber: TextNormalization.digitsOnly(mobileNumber),
      alternateMobileNumber: TextNormalization.digitsOnly(
        alternateMobileNumber,
      ),
      email: TextNormalization.optionalText(email)?.toLowerCase(),
      addressLine1: TextNormalization.optionalText(addressLine1),
      addressLine2: TextNormalization.optionalText(addressLine2),
      city: TextNormalization.optionalText(city),
      state: TextNormalization.optionalText(state),
      pinCode: TextNormalization.digitsOnly(pinCode),
      notes: TextNormalization.optionalText(notes),
    );
  }
}

class Broker {
  const Broker({
    required this.id,
    required this.details,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final BrokerDetails details;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
