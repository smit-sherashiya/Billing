import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';

BusinessProfileData validBusinessProfile({
  String legalBusinessName = 'JAY TEX',
  String displayName = 'JAY TEX',
  String addressLine1 = '10 Textile Market',
  String? logoPath,
  String? logoAssetId,
}) {
  return BusinessProfileData(
    legalBusinessName: legalBusinessName,
    displayName: displayName,
    logoPath: logoPath,
    logoAssetId: logoAssetId,
    addressLine1: addressLine1,
    addressLine2: 'Ring Road',
    city: 'Surat',
    state: 'Gujarat',
    stateCode: '24',
    pinCode: '395002',
    mobileNumber: '9876543210',
    email: 'accounts@jaytex.example',
    gstin: '24ABCDE1234F1Z5',
    pan: 'ABCDE1234F',
    bankName: 'Example Bank',
    accountHolderName: 'JAY TEX',
    accountNumber: '123456789012',
    ifscCode: 'HDFC0001234',
    branch: 'Surat',
    authorisedSignatoryName: 'Authorised Signatory',
    invoiceTerms: 'Payment is due as agreed in the final document.',
    defaultFinancialYear: '2026-27',
  );
}
