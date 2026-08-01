import 'package:dreamt_billing/features/broker_master/domain/broker.dart';
import 'package:dreamt_billing/features/party_master/domain/party.dart';

PartyDetails validParty({
  String partyName = 'Aarav Textiles',
  String? mobileNumber = '9876543210',
  bool gstRegistered = true,
  String? gstin = '24ABCDE1234F1Z5',
  String? pan = 'ABCDE1234F',
  bool shippingSameAsBilling = true,
}) {
  return PartyDetails(
    partyName: partyName,
    contactPersonName: 'Aarav Shah',
    mobileNumber: mobileNumber,
    alternateMobileNumber: '9123456789',
    email: 'accounts@example.com',
    billingAddressLine1: '10 Textile Market',
    billingCity: 'Surat',
    billingState: 'Gujarat',
    billingStateCode: '24',
    billingPinCode: '395002',
    shippingSameAsBilling: shippingSameAsBilling,
    shippingAddressLine1: shippingSameAsBilling ? null : '20 Warehouse Road',
    shippingCity: shippingSameAsBilling ? null : 'Surat',
    shippingState: shippingSameAsBilling ? null : 'Gujarat',
    shippingStateCode: shippingSameAsBilling ? null : '24',
    shippingPinCode: shippingSameAsBilling ? null : '395003',
    gstRegistered: gstRegistered,
    gstin: gstin,
    pan: pan,
    notes: 'Local test record',
  );
}

BrokerDetails validBroker({
  String brokerName = 'Mehta Brokerage',
  String? mobileNumber = '9876543210',
}) {
  return BrokerDetails(
    brokerName: brokerName,
    contactPersonName: 'Ravi Mehta',
    mobileNumber: mobileNumber,
    alternateMobileNumber: '9123456789',
    email: 'ravi@example.com',
    addressLine1: 'Broker Street',
    city: 'Surat',
    state: 'Gujarat',
    pinCode: '395002',
    notes: 'Local test broker',
  );
}
