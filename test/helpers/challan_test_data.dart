import 'package:dreamt_billing/features/challans/domain/challan.dart';

CompanySnapshot testCompanySnapshot({
  String legalBusinessName = 'JAY TEX',
  String displayName = 'JAY TEX',
  String? logoPath,
  String? logoAssetId,
}) {
  return CompanySnapshot(
    profileVersionId: 1,
    profileVersionNumber: 1,
    legalBusinessName: legalBusinessName,
    displayName: displayName,
    logoPath: logoPath,
    logoAssetId: logoAssetId,
    addressLine1: '10 Textile Market',
    addressLine2: 'Ring Road',
    city: 'Surat',
    state: 'Gujarat',
    stateCode: '24',
    pinCode: '395002',
    mobileNumber: '9876543210',
    email: 'accounts@jaytex.example',
    gstin: '24ABCDE1234F1Z5',
    pan: 'ABCDE1234F',
    authorisedSignatoryName: 'Authorised Person',
    bankName: 'Example Bank',
    accountHolderName: 'JAY TEX',
    accountNumber: '123456789012',
    ifscCode: 'HDFC0001234',
    branch: 'Surat',
    invoiceTerms:
        'Goods once sold will not be taken back. Subject to Surat jurisdiction.',
  );
}

PartySnapshot testPartySnapshot({
  String partyName = 'Aarav Textiles',
  String billingState = 'Gujarat',
  String billingStateCode = '24',
}) {
  return PartySnapshot(
    partyName: partyName,
    contactPersonName: 'Aarav Shah',
    mobileNumber: '9876543210',
    email: 'aarav@example.com',
    billingAddressLine1: '20 Fabric House',
    billingCity: 'Surat',
    billingState: billingState,
    billingStateCode: billingStateCode,
    billingPinCode: '395003',
    shippingSameAsBilling: true,
    gstRegistered: true,
    gstin: '24ABCDE1234F1Z5',
    pan: 'ABCDE1234F',
  );
}

QualitySnapshot testQualitySnapshot({
  int qualityId = 1,
  String qualityName = 'MOSS MELO JEQARD BORDAR',
  int gstRateBasisPoints = 500,
}) {
  return QualitySnapshot(
    qualityId: qualityId,
    qualityName: qualityName,
    hsnSac: '5407',
    unit: 'MTR',
    gstRateBasisPoints: gstRateBasisPoints,
  );
}

List<ChallanTakaEntry> testTakaEntries(
  int count, {
  bool leadingZeros = false,
  String? metresOverride,
}) {
  return List.generate(
    count,
    (index) => ChallanTakaEntry(
      serialNumber: index + 1,
      takaNumber: leadingZeros
          ? (index + 1).toString().padLeft(4, '0')
          : 'T-${index + 1}',
      metres: Metres.parse(
        metresOverride ?? '${index + 1}.${(index * 7) % 100}'.padRight(4, '0'),
      ),
    ),
  );
}

ChallanDraft testChallanDraft({
  int partyId = 1,
  int qualityId = 1,
  String financialYear = '2026-27',
  int takaCount = 2,
  String? declaration,
  String? remarks = 'Handle with care',
  BrokerSnapshot? broker,
  String partyName = 'Aarav Textiles',
  String partyState = 'Gujarat',
  String partyStateCode = '24',
  String qualityName = 'MOSS MELO JEQARD BORDAR',
  int gstRateBasisPoints = 500,
  CompanySnapshot? company,
  DateTime? challanDate,
}) {
  return ChallanDraft(
    financialYear: financialYear,
    challanDate:
        challanDate ??
        DateTime.utc(int.parse(financialYear.substring(0, 4)), 8, 1),
    company: company ?? testCompanySnapshot(),
    partyId: partyId,
    party: testPartySnapshot(
      partyName: partyName,
      billingState: partyState,
      billingStateCode: partyStateCode,
    ),
    broker: broker ?? BrokerSnapshot.direct(),
    quality: testQualitySnapshot(
      qualityId: qualityId,
      qualityName: qualityName,
      gstRateBasisPoints: gstRateBasisPoints,
    ),
    takaEntries: testTakaEntries(takaCount),
    declaration: declaration,
    remarks: remarks,
  );
}

Challan testChallan({
  int takaCount = 48,
  String partyName = 'Aarav Textiles',
  String brokerName = 'Mehta Brokerage',
  String qualityName = 'MOSS MELO JEQARD BORDAR',
  String declaration = defaultChallanDeclaration,
  String? remarks = 'Handle with care',
  String? logoPath,
  String? logoAssetId,
  String? metresOverride,
  int revision = 1,
  ChallanStatus status = ChallanStatus.billPending,
  String? cancellationReason,
  DateTime? updatedAt,
  CompanySnapshot? company,
}) {
  final entries = testTakaEntries(
    takaCount,
    leadingZeros: true,
    metresOverride: metresOverride,
  );
  return Challan(
    id: 1,
    financialYear: '2026-27',
    documentNumber: 42,
    challanDate: DateTime.utc(2026, 8, 1),
    status: status,
    currentRevision: revision,
    company:
        company ??
        testCompanySnapshot(logoPath: logoPath, logoAssetId: logoAssetId),
    partyId: 1,
    party: testPartySnapshot(partyName: partyName),
    broker: BrokerSnapshot(brokerId: 1, brokerName: brokerName),
    quality: testQualitySnapshot(qualityName: qualityName),
    takaEntries: entries,
    declaration: declaration,
    remarks: remarks,
    cancellationReason: cancellationReason,
    createdAt: DateTime.utc(2026, 8, 1),
    updatedAt: updatedAt ?? DateTime.utc(2026, 8, 1),
  );
}
