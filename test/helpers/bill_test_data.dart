import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';

import 'challan_test_data.dart';

Bill testBill({
  bool interstate = false,
  bool longContent = false,
  bool missingOptionalFields = false,
  int revision = 2,
  int totalMetresHundredths = 297050,
  String rate = '26.50',
  DateTime? billDate,
  int dueDays = 30,
  String? logoPath,
  String? logoAssetId,
  String? signaturePath,
  String? remark = 'Handle with care',
  CompanySnapshot? companySnapshot,
  BillStatus status = BillStatus.finalised,
  String? cancellationReason,
  DateTime? updatedAt,
}) {
  const calculator = BillCalculator();
  final company =
      companySnapshot ??
      testCompanySnapshot(logoPath: logoPath, logoAssetId: logoAssetId);
  final enrichedCompany = CompanySnapshot(
    profileVersionId: company.profileVersionId,
    profileVersionNumber: company.profileVersionNumber,
    legalBusinessName: company.legalBusinessName,
    displayName: company.displayName,
    logoPath: company.logoPath,
    logoAssetId: company.logoAssetId,
    addressLine1: company.addressLine1,
    addressLine2: company.addressLine2,
    city: company.city,
    state: company.state,
    stateCode: company.stateCode,
    pinCode: company.pinCode,
    mobileNumber: company.mobileNumber,
    email: missingOptionalFields ? null : company.email,
    gstin: company.gstin,
    pan: company.pan,
    authorisedSignatoryName: company.authorisedSignatoryName,
    signatureImagePath: signaturePath,
    bankName: company.bankName,
    accountHolderName: company.accountHolderName,
    accountNumber: company.accountNumber,
    ifscCode: company.ifscCode,
    branch: company.branch,
    invoiceTerms: longContent
        ? 'Goods once sold will not be taken back. Subject to Surat '
              'jurisdiction. Claims must be notified promptly with complete '
              'document references and supporting details.'
        : company.invoiceTerms,
  );
  final baseParty = testPartySnapshot(
    partyName: longContent
        ? 'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT'
        : 'Aarav Textiles',
  );
  final party = missingOptionalFields
      ? PartySnapshot(
          partyName: baseParty.partyName,
          contactPersonName: baseParty.contactPersonName,
          mobileNumber: baseParty.mobileNumber,
          billingAddressLine1: baseParty.billingAddressLine1,
          billingCity: baseParty.billingCity,
          billingState: baseParty.billingState,
          billingStateCode: baseParty.billingStateCode,
          billingPinCode: baseParty.billingPinCode,
          shippingSameAsBilling: baseParty.shippingSameAsBilling,
          gstRegistered: baseParty.gstRegistered,
          gstin: baseParty.gstin,
        )
      : baseParty;
  final quality = testQualitySnapshot(
    qualityName: longContent
        ? 'MOSS MELO JEQARD BORDAR PREMIUM LONG QUALITY DESCRIPTION'
        : 'MOSS MELO JEQARD BORDAR',
  );
  final calculation = calculator.calculate(
    totalMetresHundredths: totalMetresHundredths,
    ratePaisePerMetre: ExactRate.parse(rate).paisePerMetre,
    gstRateBasisPoints: quality.gstRateBasisPoints,
    sellerStateCode: company.stateCode,
    placeOfSupplyStateCode: interstate ? '27' : '24',
  );
  final effectiveBillDate = billDate ?? DateTime.utc(2026, 8, 1);
  return Bill(
    id: 1,
    challanId: 1,
    financialYear: '2026-27',
    documentNumber: 42,
    status: status,
    currentRevision: revision,
    company: enrichedCompany,
    partyId: 1,
    party: party,
    broker: BrokerSnapshot(
      brokerId: 1,
      brokerName: longContent
          ? 'MEHTA NATIONAL TEXTILE BROKERAGE SERVICES'
          : 'Mehta Brokerage',
    ),
    quality: quality,
    challanDate: DateTime.utc(2026, 8, 1),
    totalTaka: 48,
    totalMetresHundredths: totalMetresHundredths,
    billDate: effectiveBillDate,
    supplyDate: DateTime.utc(2026, 8, 2),
    dueDays: dueDays,
    dueDate: DateTime.utc(
      effectiveBillDate.year,
      effectiveBillDate.month,
      effectiveBillDate.day,
    ).add(Duration(days: dueDays)),
    rate: ExactRate.parse(rate),
    placeOfSupplyState: interstate ? 'Maharashtra' : 'Gujarat',
    placeOfSupplyStateCode: interstate ? '27' : '24',
    remark: longContent
        ? 'This is the maximum practical Bill Remark used to verify that '
              'long content remains legible and contained within the single '
              'A4 invoice without clipping or overlap.'
        : remark,
    calculation: calculation,
    cancellationReason: cancellationReason,
    createdAt: DateTime.utc(2026, 8, 1),
    updatedAt: updatedAt ?? DateTime.utc(2026, 8, 1),
    finalisedAt: DateTime.utc(2026, 8, 1),
  );
}
