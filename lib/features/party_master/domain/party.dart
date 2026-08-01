import '../../../core/validation/text_normalization.dart';

class PartyDetails {
  const PartyDetails({
    required this.partyName,
    this.contactPersonName,
    this.mobileNumber,
    this.alternateMobileNumber,
    this.email,
    this.billingAddressLine1,
    this.billingAddressLine2,
    this.billingCity,
    this.billingState,
    this.billingStateCode,
    this.billingPinCode,
    this.shippingSameAsBilling = true,
    this.shippingAddressLine1,
    this.shippingAddressLine2,
    this.shippingCity,
    this.shippingState,
    this.shippingStateCode,
    this.shippingPinCode,
    this.gstRegistered = false,
    this.gstin,
    this.pan,
    this.notes,
  });

  final String partyName;
  final String? contactPersonName;
  final String? mobileNumber;
  final String? alternateMobileNumber;
  final String? email;
  final String? billingAddressLine1;
  final String? billingAddressLine2;
  final String? billingCity;
  final String? billingState;
  final String? billingStateCode;
  final String? billingPinCode;
  final bool shippingSameAsBilling;
  final String? shippingAddressLine1;
  final String? shippingAddressLine2;
  final String? shippingCity;
  final String? shippingState;
  final String? shippingStateCode;
  final String? shippingPinCode;
  final bool gstRegistered;
  final String? gstin;
  final String? pan;
  final String? notes;

  PartyDetails normalized() {
    return PartyDetails(
      partyName: TextNormalization.requiredText(partyName),
      contactPersonName: TextNormalization.optionalText(contactPersonName),
      mobileNumber: TextNormalization.digitsOnly(mobileNumber),
      alternateMobileNumber: TextNormalization.digitsOnly(
        alternateMobileNumber,
      ),
      email: TextNormalization.optionalText(email)?.toLowerCase(),
      billingAddressLine1: TextNormalization.optionalText(billingAddressLine1),
      billingAddressLine2: TextNormalization.optionalText(billingAddressLine2),
      billingCity: TextNormalization.optionalText(billingCity),
      billingState: TextNormalization.optionalText(billingState),
      billingStateCode: TextNormalization.digitsOnly(billingStateCode),
      billingPinCode: TextNormalization.digitsOnly(billingPinCode),
      shippingSameAsBilling: shippingSameAsBilling,
      shippingAddressLine1: shippingSameAsBilling
          ? null
          : TextNormalization.optionalText(shippingAddressLine1),
      shippingAddressLine2: shippingSameAsBilling
          ? null
          : TextNormalization.optionalText(shippingAddressLine2),
      shippingCity: shippingSameAsBilling
          ? null
          : TextNormalization.optionalText(shippingCity),
      shippingState: shippingSameAsBilling
          ? null
          : TextNormalization.optionalText(shippingState),
      shippingStateCode: shippingSameAsBilling
          ? null
          : TextNormalization.digitsOnly(shippingStateCode),
      shippingPinCode: shippingSameAsBilling
          ? null
          : TextNormalization.digitsOnly(shippingPinCode),
      gstRegistered: gstRegistered,
      gstin: TextNormalization.optionalUppercase(gstin),
      pan: TextNormalization.optionalUppercase(pan),
      notes: TextNormalization.optionalText(notes),
    );
  }
}

class Party {
  const Party({
    required this.id,
    required this.details,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final PartyDetails details;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
