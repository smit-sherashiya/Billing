class BusinessProfileData {
  const BusinessProfileData({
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
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    required this.branch,
    required this.authorisedSignatoryName,
    required this.invoiceTerms,
    required this.defaultFinancialYear,
    this.logoPath,
    this.logoAssetId,
    this.addressLine2,
    this.email,
    this.signatureImagePath,
  });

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
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String branch;
  final String authorisedSignatoryName;
  final String? signatureImagePath;
  final String invoiceTerms;
  final String defaultFinancialYear;

  BusinessProfileData normalized() {
    String clean(String value) => value.trim();
    String? cleanOptional(String? value) {
      final cleaned = value?.trim();
      return cleaned == null || cleaned.isEmpty ? null : cleaned;
    }

    return BusinessProfileData(
      legalBusinessName: clean(legalBusinessName),
      displayName: clean(displayName),
      logoPath: cleanOptional(logoPath),
      logoAssetId: cleanOptional(logoAssetId),
      addressLine1: clean(addressLine1),
      addressLine2: cleanOptional(addressLine2),
      city: clean(city),
      state: clean(state),
      stateCode: clean(stateCode),
      pinCode: clean(pinCode),
      mobileNumber: clean(mobileNumber),
      email: cleanOptional(email)?.toLowerCase(),
      gstin: clean(gstin).toUpperCase(),
      pan: clean(pan).toUpperCase(),
      bankName: clean(bankName),
      accountHolderName: clean(accountHolderName),
      accountNumber: clean(accountNumber),
      ifscCode: clean(ifscCode).toUpperCase(),
      branch: clean(branch),
      authorisedSignatoryName: clean(authorisedSignatoryName),
      signatureImagePath: cleanOptional(signatureImagePath),
      invoiceTerms: clean(invoiceTerms),
      defaultFinancialYear: clean(defaultFinancialYear),
    );
  }

  Map<String, Object?> toSnapshot() {
    final data = normalized();
    return {
      'legalBusinessName': data.legalBusinessName,
      'displayName': data.displayName,
      'logoPath': data.logoPath,
      'logoAssetId': data.logoAssetId,
      'addressLine1': data.addressLine1,
      'addressLine2': data.addressLine2,
      'city': data.city,
      'state': data.state,
      'stateCode': data.stateCode,
      'pinCode': data.pinCode,
      'mobileNumber': data.mobileNumber,
      'email': data.email,
      'gstin': data.gstin,
      'pan': data.pan,
      'bankName': data.bankName,
      'accountHolderName': data.accountHolderName,
      'accountNumber': data.accountNumber,
      'ifscCode': data.ifscCode,
      'branch': data.branch,
      'authorisedSignatoryName': data.authorisedSignatoryName,
      'signatureImagePath': data.signatureImagePath,
      'invoiceTerms': data.invoiceTerms,
      'defaultFinancialYear': data.defaultFinancialYear,
    };
  }

  bool sameAs(BusinessProfileData other) {
    final left = toSnapshot();
    final right = other.toSnapshot();
    if (left['logoAssetId'] != null &&
        left['logoAssetId'] == right['logoAssetId']) {
      left.remove('logoPath');
      right.remove('logoPath');
    }
    return left.length == right.length &&
        left.entries.every((entry) => right[entry.key] == entry.value);
  }
}

class BusinessProfileVersion {
  const BusinessProfileVersion({
    required this.id,
    required this.versionNumber,
    required this.effectiveFrom,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.isDraft,
    required this.data,
  });

  final int id;
  final int versionNumber;
  final DateTime effectiveFrom;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final bool isDraft;
  final BusinessProfileData data;

  Map<String, Object?> createDocumentSnapshot() {
    return {
      'profileVersion': versionNumber,
      'effectiveFrom': effectiveFrom.toIso8601String(),
      ...data.toSnapshot(),
    };
  }
}
