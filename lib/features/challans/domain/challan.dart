import 'dart:convert';

import '../../broker_master/domain/broker.dart';
import '../../business_profile/domain/business_profile.dart';
import '../../party_master/domain/party.dart';
import '../../quality_master/domain/quality.dart';

const String defaultChallanDeclaration = 'NO DYEING GUARANTEE';

enum ChallanStatus {
  billPending('bill_pending', 'Bill Pending'),
  billed('billed', 'Billed'),
  cancelled('cancelled', 'Cancelled');

  const ChallanStatus(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static ChallanStatus fromStorage(String value) {
    return values.firstWhere(
      (status) => status.storageValue == value,
      orElse: () => throw FormatException('Unknown challan status: $value'),
    );
  }
}

class Metres {
  const Metres._(this.hundredths);

  final int hundredths;

  static Metres parse(String raw) {
    final value = raw.trim();
    if (!RegExp(r'^[0-9]+(?:\.[0-9]{1,2})?$').hasMatch(value)) {
      throw const FormatException(
        'Metres must be a positive number with at most two decimal places.',
      );
    }
    final parts = value.split('.');
    final whole = int.parse(parts.first);
    final fraction = parts.length == 1
        ? 0
        : int.parse(parts.last.padRight(2, '0'));
    final hundredths = whole * 100 + fraction;
    if (hundredths <= 0) {
      throw const FormatException('Metres must be greater than zero.');
    }
    return Metres._(hundredths);
  }

  factory Metres.fromHundredths(int hundredths) {
    if (hundredths <= 0) {
      throw ArgumentError.value(hundredths, 'hundredths');
    }
    return Metres._(hundredths);
  }

  String get formatted {
    final whole = hundredths ~/ 100;
    final fraction = hundredths % 100;
    if (fraction == 0) return '$whole';
    if (fraction % 10 == 0) return '$whole.${fraction ~/ 10}';
    return '$whole.${fraction.toString().padLeft(2, '0')}';
  }
}

class ChallanTakaEntry {
  const ChallanTakaEntry({
    required this.serialNumber,
    required this.takaNumber,
    required this.metres,
  });

  final int serialNumber;
  final String takaNumber;
  final Metres metres;

  String get normalizedTakaNumber => takaNumber.trim().toUpperCase();

  Map<String, Object> toJson() => {
    'serialNumber': serialNumber,
    'takaNumber': takaNumber,
    'metresHundredths': metres.hundredths,
  };

  factory ChallanTakaEntry.fromJson(Map<String, Object?> json) {
    return ChallanTakaEntry(
      serialNumber: json['serialNumber']! as int,
      takaNumber: json['takaNumber']! as String,
      metres: Metres.fromHundredths(json['metresHundredths']! as int),
    );
  }
}

class CompanySnapshot {
  const CompanySnapshot({
    required this.profileVersionId,
    required this.profileVersionNumber,
    required this.legalBusinessName,
    required this.displayName,
    required this.addressLine1,
    required this.city,
    required this.state,
    required this.stateCode,
    required this.pinCode,
    required this.mobileNumber,
    required this.gstin,
    required this.pan,
    required this.authorisedSignatoryName,
    this.logoPath,
    this.logoAssetId,
    this.addressLine2,
    this.email,
    this.signatureImagePath,
    this.bankName,
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.branch,
    this.invoiceTerms,
  });

  final int profileVersionId;
  final int profileVersionNumber;
  final String legalBusinessName;
  final String displayName;
  final String? logoPath;
  final String? logoAssetId;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String stateCode;
  final String pinCode;
  final String mobileNumber;
  final String? email;
  final String gstin;
  final String pan;
  final String authorisedSignatoryName;
  final String? signatureImagePath;
  final String? bankName;
  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final String? branch;
  final String? invoiceTerms;

  factory CompanySnapshot.fromProfile(BusinessProfileVersion profile) {
    final data = profile.data.normalized();
    return CompanySnapshot(
      profileVersionId: profile.id,
      profileVersionNumber: profile.versionNumber,
      legalBusinessName: data.legalBusinessName,
      displayName: data.displayName,
      logoPath: data.logoPath,
      logoAssetId: data.logoAssetId,
      addressLine1: data.addressLine1,
      addressLine2: data.addressLine2,
      city: data.city,
      state: data.state,
      stateCode: data.stateCode,
      pinCode: data.pinCode,
      mobileNumber: data.mobileNumber,
      email: data.email,
      gstin: data.gstin,
      pan: data.pan,
      authorisedSignatoryName: data.authorisedSignatoryName,
      signatureImagePath: data.signatureImagePath,
      bankName: data.bankName,
      accountHolderName: data.accountHolderName,
      accountNumber: data.accountNumber,
      ifscCode: data.ifscCode,
      branch: data.branch,
      invoiceTerms: data.invoiceTerms,
    );
  }

  Map<String, Object?> toJson() => {
    'profileVersionId': profileVersionId,
    'profileVersionNumber': profileVersionNumber,
    'legalBusinessName': legalBusinessName,
    'displayName': displayName,
    'logoPath': logoPath,
    'logoAssetId': logoAssetId,
    'addressLine1': addressLine1,
    'addressLine2': addressLine2,
    'city': city,
    'state': state,
    'stateCode': stateCode,
    'pinCode': pinCode,
    'mobileNumber': mobileNumber,
    'email': email,
    'gstin': gstin,
    'pan': pan,
    'authorisedSignatoryName': authorisedSignatoryName,
    'signatureImagePath': signatureImagePath,
    'bankName': bankName,
    'accountHolderName': accountHolderName,
    'accountNumber': accountNumber,
    'ifscCode': ifscCode,
    'branch': branch,
    'invoiceTerms': invoiceTerms,
  };

  factory CompanySnapshot.fromJson(Map<String, Object?> json) {
    return CompanySnapshot(
      profileVersionId: json['profileVersionId']! as int,
      profileVersionNumber: json['profileVersionNumber']! as int,
      legalBusinessName: json['legalBusinessName']! as String,
      displayName: json['displayName']! as String,
      logoPath: json['logoPath'] as String?,
      logoAssetId: json['logoAssetId'] as String?,
      addressLine1: json['addressLine1']! as String,
      addressLine2: json['addressLine2'] as String?,
      city: json['city']! as String,
      state: json['state']! as String,
      stateCode: json['stateCode']! as String,
      pinCode: json['pinCode']! as String,
      mobileNumber: json['mobileNumber']! as String,
      email: json['email'] as String?,
      gstin: json['gstin']! as String,
      pan: json['pan']! as String,
      authorisedSignatoryName: json['authorisedSignatoryName']! as String,
      signatureImagePath: json['signatureImagePath'] as String?,
      bankName: json['bankName'] as String?,
      accountHolderName: json['accountHolderName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      ifscCode: json['ifscCode'] as String?,
      branch: json['branch'] as String?,
      invoiceTerms: json['invoiceTerms'] as String?,
    );
  }

  CompanySnapshot withLogoAssetId(String? value) => CompanySnapshot(
    profileVersionId: profileVersionId,
    profileVersionNumber: profileVersionNumber,
    legalBusinessName: legalBusinessName,
    displayName: displayName,
    logoPath: logoPath,
    logoAssetId: value,
    addressLine1: addressLine1,
    addressLine2: addressLine2,
    city: city,
    state: state,
    stateCode: stateCode,
    pinCode: pinCode,
    mobileNumber: mobileNumber,
    email: email,
    gstin: gstin,
    pan: pan,
    authorisedSignatoryName: authorisedSignatoryName,
    signatureImagePath: signatureImagePath,
    bankName: bankName,
    accountHolderName: accountHolderName,
    accountNumber: accountNumber,
    ifscCode: ifscCode,
    branch: branch,
    invoiceTerms: invoiceTerms,
  );
}

class PartySnapshot {
  const PartySnapshot({
    required this.partyName,
    required this.shippingSameAsBilling,
    required this.gstRegistered,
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
    this.shippingAddressLine1,
    this.shippingAddressLine2,
    this.shippingCity,
    this.shippingState,
    this.shippingStateCode,
    this.shippingPinCode,
    this.gstin,
    this.pan,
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

  factory PartySnapshot.fromParty(Party party) {
    final details = party.details.normalized();
    return PartySnapshot(
      partyName: details.partyName,
      contactPersonName: details.contactPersonName,
      mobileNumber: details.mobileNumber,
      alternateMobileNumber: details.alternateMobileNumber,
      email: details.email,
      billingAddressLine1: details.billingAddressLine1,
      billingAddressLine2: details.billingAddressLine2,
      billingCity: details.billingCity,
      billingState: details.billingState,
      billingStateCode: details.billingStateCode,
      billingPinCode: details.billingPinCode,
      shippingSameAsBilling: details.shippingSameAsBilling,
      shippingAddressLine1: details.shippingAddressLine1,
      shippingAddressLine2: details.shippingAddressLine2,
      shippingCity: details.shippingCity,
      shippingState: details.shippingState,
      shippingStateCode: details.shippingStateCode,
      shippingPinCode: details.shippingPinCode,
      gstRegistered: details.gstRegistered,
      gstin: details.gstin,
      pan: details.pan,
    );
  }

  Map<String, Object?> toJson() => {
    'partyName': partyName,
    'contactPersonName': contactPersonName,
    'mobileNumber': mobileNumber,
    'alternateMobileNumber': alternateMobileNumber,
    'email': email,
    'billingAddressLine1': billingAddressLine1,
    'billingAddressLine2': billingAddressLine2,
    'billingCity': billingCity,
    'billingState': billingState,
    'billingStateCode': billingStateCode,
    'billingPinCode': billingPinCode,
    'shippingSameAsBilling': shippingSameAsBilling,
    'shippingAddressLine1': shippingAddressLine1,
    'shippingAddressLine2': shippingAddressLine2,
    'shippingCity': shippingCity,
    'shippingState': shippingState,
    'shippingStateCode': shippingStateCode,
    'shippingPinCode': shippingPinCode,
    'gstRegistered': gstRegistered,
    'gstin': gstin,
    'pan': pan,
  };

  factory PartySnapshot.fromJson(Map<String, Object?> json) {
    return PartySnapshot(
      partyName: json['partyName']! as String,
      contactPersonName: json['contactPersonName'] as String?,
      mobileNumber: json['mobileNumber'] as String?,
      alternateMobileNumber: json['alternateMobileNumber'] as String?,
      email: json['email'] as String?,
      billingAddressLine1: json['billingAddressLine1'] as String?,
      billingAddressLine2: json['billingAddressLine2'] as String?,
      billingCity: json['billingCity'] as String?,
      billingState: json['billingState'] as String?,
      billingStateCode: json['billingStateCode'] as String?,
      billingPinCode: json['billingPinCode'] as String?,
      shippingSameAsBilling: json['shippingSameAsBilling']! as bool,
      shippingAddressLine1: json['shippingAddressLine1'] as String?,
      shippingAddressLine2: json['shippingAddressLine2'] as String?,
      shippingCity: json['shippingCity'] as String?,
      shippingState: json['shippingState'] as String?,
      shippingStateCode: json['shippingStateCode'] as String?,
      shippingPinCode: json['shippingPinCode'] as String?,
      gstRegistered: json['gstRegistered']! as bool,
      gstin: json['gstin'] as String?,
      pan: json['pan'] as String?,
    );
  }
}

class BrokerSnapshot {
  const BrokerSnapshot({required this.brokerId, required this.brokerName});

  final int? brokerId;
  final String? brokerName;

  bool get isDirect => brokerId == null;

  factory BrokerSnapshot.direct() =>
      const BrokerSnapshot(brokerId: null, brokerName: null);

  factory BrokerSnapshot.fromBroker(Broker broker) => BrokerSnapshot(
    brokerId: broker.id,
    brokerName: broker.details.brokerName.trim(),
  );
}

class QualitySnapshot {
  const QualitySnapshot({
    required this.qualityId,
    required this.qualityName,
    required this.hsnSac,
    required this.unit,
    required this.gstRateBasisPoints,
  });

  final int qualityId;
  final String qualityName;
  final String hsnSac;
  final String unit;
  final int gstRateBasisPoints;

  factory QualitySnapshot.fromQuality(Quality quality) {
    final details = quality.details.normalized();
    return QualitySnapshot(
      qualityId: quality.id,
      qualityName: details.qualityName,
      hsnSac: details.hsnSac,
      unit: details.unit,
      gstRateBasisPoints: details.gstRateBasisPoints,
    );
  }

  Map<String, Object> toJson() => {
    'qualityId': qualityId,
    'qualityName': qualityName,
    'hsnSac': hsnSac,
    'unit': unit,
    'gstRateBasisPoints': gstRateBasisPoints,
  };

  factory QualitySnapshot.fromJson(Map<String, Object?> json) {
    return QualitySnapshot(
      qualityId: json['qualityId']! as int,
      qualityName: json['qualityName']! as String,
      hsnSac: json['hsnSac']! as String,
      unit: json['unit']! as String,
      gstRateBasisPoints: json['gstRateBasisPoints']! as int,
    );
  }
}

class ChallanDraft {
  const ChallanDraft({
    required this.financialYear,
    required this.challanDate,
    required this.company,
    required this.partyId,
    required this.party,
    required this.broker,
    required this.quality,
    required this.takaEntries,
    this.declaration,
    this.remarks,
  });

  final String financialYear;
  final DateTime challanDate;
  final CompanySnapshot company;
  final int partyId;
  final PartySnapshot party;
  final BrokerSnapshot broker;
  final QualitySnapshot quality;
  final List<ChallanTakaEntry> takaEntries;
  final String? declaration;
  final String? remarks;

  int get totalMetresHundredths =>
      takaEntries.fold(0, (total, entry) => total + entry.metres.hundredths);
}

class Challan {
  const Challan({
    required this.id,
    required this.financialYear,
    required this.documentNumber,
    required this.challanDate,
    required this.status,
    required this.currentRevision,
    required this.company,
    required this.partyId,
    required this.party,
    required this.broker,
    required this.quality,
    required this.takaEntries,
    required this.createdAt,
    required this.updatedAt,
    this.declaration = defaultChallanDeclaration,
    this.remarks,
    this.cancellationReason,
    this.currentPdfPath,
  });

  final int id;
  final String financialYear;
  final int documentNumber;
  final DateTime challanDate;
  final ChallanStatus status;
  final int currentRevision;
  final CompanySnapshot company;
  final int? partyId;
  final PartySnapshot party;
  final BrokerSnapshot broker;
  final QualitySnapshot quality;
  final List<ChallanTakaEntry> takaEntries;
  final String declaration;
  final String? remarks;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? currentPdfPath;

  int get totalTaka => takaEntries.length;
  int get totalMetresHundredths =>
      takaEntries.fold(0, (total, entry) => total + entry.metres.hundredths);
  String get totalMetresFormatted =>
      Metres.fromHundredths(totalMetresHundredths).formatted;
  bool get canEdit => status != ChallanStatus.cancelled;
  bool get canCreateBill => status == ChallanStatus.billPending;

  Map<String, Object?> toSnapshotJson() => {
    'id': id,
    'financialYear': financialYear,
    'documentNumber': documentNumber,
    'challanDate': challanDate.toUtc().toIso8601String(),
    'status': status.storageValue,
    'currentRevision': currentRevision,
    'company': company.toJson(),
    'partyId': partyId,
    'party': party.toJson(),
    'brokerId': broker.brokerId,
    'brokerName': broker.brokerName,
    'quality': quality.toJson(),
    'takaEntries': takaEntries.map((entry) => entry.toJson()).toList(),
    'declaration': declaration,
    'remarks': remarks,
    'cancellationReason': cancellationReason,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  String encodedSnapshot() => jsonEncode(toSnapshotJson());
}

class ChallanRevision {
  const ChallanRevision({
    required this.revisionNumber,
    required this.eventType,
    required this.snapshotJson,
    required this.createdAt,
  });

  final int revisionNumber;
  final String eventType;
  final String snapshotJson;
  final DateTime createdAt;
}

class ChallanPdfRecord {
  const ChallanPdfRecord({
    required this.id,
    required this.challanId,
    required this.revisionNumber,
    required this.filePath,
    required this.contentSha256,
    required this.createdAt,
  });

  final int id;
  final int challanId;
  final int revisionNumber;
  final String filePath;
  final String contentSha256;
  final DateTime createdAt;
}
