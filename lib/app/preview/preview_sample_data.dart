import '../../features/bills/domain/bill.dart';
import '../../features/bills/domain/bill_calculator.dart';
import '../../features/broker_master/domain/broker.dart';
import '../../features/business_profile/domain/business_profile.dart';
import '../../features/challans/domain/challan.dart';
import '../../features/party_master/domain/party.dart';
import '../../features/quality_master/domain/quality.dart';
import '../../features/transactions/domain/document_transaction.dart';
import '../../features/user_profile/domain/user_profile.dart';

class PreviewSampleData {
  PreviewSampleData._();

  static final DateTime now = DateTime.utc(2026, 8, 8, 10, 30);

  static const businessProfileData = BusinessProfileData(
    legalBusinessName: 'Aarav Fabrics Private Limited',
    displayName: 'Aarav Fabrics',
    addressLine1: '214, New Textile Market',
    addressLine2: 'Ring Road',
    city: 'Surat',
    state: 'Gujarat',
    stateCode: '24',
    pinCode: '395002',
    mobileNumber: '9876543210',
    email: 'accounts@aaravfabrics.example',
    gstin: '24ABCDE1234F1Z5',
    pan: 'ABCDE1234F',
    bankName: 'HDFC Bank',
    accountHolderName: 'Aarav Fabrics Private Limited',
    accountNumber: '50200012345678',
    ifscCode: 'HDFC0001234',
    branch: 'Ring Road, Surat',
    authorisedSignatoryName: 'Nisha Shah',
    invoiceTerms:
        'Goods once sold will not be taken back. Subject to Surat jurisdiction.',
    defaultFinancialYear: '2026-27',
  );

  static BusinessProfileVersion get businessProfile => BusinessProfileVersion(
    id: 1,
    versionNumber: 3,
    effectiveFrom: DateTime.utc(2026, 4, 1),
    createdAt: now.subtract(const Duration(days: 120)),
    updatedAt: now.subtract(const Duration(days: 12)),
    isActive: true,
    isDraft: false,
    data: businessProfileData,
  );

  static UserProfileRevision get userProfile => UserProfileRevision(
    id: 1,
    userId: 1,
    revisionNumber: 2,
    data: const UserProfileData(
      displayName: 'Nisha Shah',
      phoneNumber: '9876501234',
      email: 'nisha@aaravfabrics.example',
    ),
    createdAt: now.subtract(const Duration(days: 20)),
    isCurrent: true,
  );

  static List<Party> get parties => [
    Party(
      id: 1,
      details: const PartyDetails(
        partyName: 'Mehta Textile House',
        contactPersonName: 'Rohan Mehta',
        mobileNumber: '9825012345',
        email: 'rohan@mehtatextile.example',
        billingAddressLine1: '48, Radha Krishna Market',
        billingAddressLine2: 'Ring Road',
        billingCity: 'Surat',
        billingState: 'Gujarat',
        billingStateCode: '24',
        billingPinCode: '395002',
        gstRegistered: true,
        gstin: '24AACCM1234A1Z8',
        pan: 'AACCM1234A',
        notes: 'Prefers delivery before noon.',
      ),
      isActive: true,
      createdAt: now.subtract(const Duration(days: 300)),
      updatedAt: now.subtract(const Duration(days: 8)),
    ),
    Party(
      id: 2,
      details: const PartyDetails(
        partyName: 'Kavya Creations',
        contactPersonName: 'Kavya Patel',
        mobileNumber: '9898011223',
        billingAddressLine1: '12, Avadh Market',
        billingCity: 'Ahmedabad',
        billingState: 'Gujarat',
        billingStateCode: '24',
        billingPinCode: '380002',
        gstRegistered: false,
      ),
      isActive: true,
      createdAt: now.subtract(const Duration(days: 180)),
      updatedAt: now.subtract(const Duration(days: 30)),
    ),
    Party(
      id: 3,
      details: const PartyDetails(
        partyName: 'Legacy Fashion Depot',
        contactPersonName: 'Ajay Jain',
        mobileNumber: '9819010101',
        billingCity: 'Mumbai',
        billingState: 'Maharashtra',
        billingStateCode: '27',
        shippingSameAsBilling: true,
        gstRegistered: true,
        gstin: '27AAACL4321B1Z2',
        pan: 'AAACL4321B',
      ),
      isActive: false,
      createdAt: now.subtract(const Duration(days: 700)),
      updatedAt: now.subtract(const Duration(days: 200)),
    ),
  ];

  static List<Broker> get brokers => [
    Broker(
      id: 1,
      details: const BrokerDetails(
        brokerName: 'Shah Textile Brokerage',
        contactPersonName: 'Ketan Shah',
        mobileNumber: '9825112233',
        email: 'ketan@shahbrokerage.example',
        city: 'Surat',
        state: 'Gujarat',
      ),
      isActive: true,
      createdAt: now.subtract(const Duration(days: 500)),
      updatedAt: now.subtract(const Duration(days: 15)),
    ),
    Broker(
      id: 2,
      details: const BrokerDetails(
        brokerName: 'Direct / No Broker Reference',
        contactPersonName: 'Internal sample',
        mobileNumber: '9000000000',
        city: 'Surat',
        state: 'Gujarat',
      ),
      isActive: false,
      createdAt: now.subtract(const Duration(days: 250)),
      updatedAt: now.subtract(const Duration(days: 90)),
    ),
  ];

  static List<Quality> get qualities => [
    Quality(
      id: 1,
      details: const QualityDetails(
        qualityName: 'Moss Melo Jacquard Border',
        hsnSac: '5407',
        unit: 'MTR',
        gstRateBasisPoints: 500,
      ),
      isActive: true,
      createdAt: now.subtract(const Duration(days: 420)),
      updatedAt: now.subtract(const Duration(days: 5)),
    ),
    Quality(
      id: 2,
      details: const QualityDetails(
        qualityName: 'Premium Satin Plain',
        hsnSac: '5407',
        unit: 'MTR',
        gstRateBasisPoints: 500,
      ),
      isActive: false,
      createdAt: now.subtract(const Duration(days: 90)),
      updatedAt: now.subtract(const Duration(days: 10)),
    ),
  ];

  static CompanySnapshot get companySnapshot =>
      CompanySnapshot.fromProfile(businessProfile);

  static PartySnapshot partySnapshot(Party party) =>
      PartySnapshot.fromParty(party);

  static QualitySnapshot qualitySnapshot(Quality quality) =>
      QualitySnapshot.fromQuality(quality);

  static List<ChallanTakaEntry> takaEntries(int count) => List.generate(
    count,
    (index) => ChallanTakaEntry(
      serialNumber: index + 1,
      takaNumber: (index + 41).toString().padLeft(4, '0'),
      metres: Metres.parse('${24 + index}.${(index * 7) % 10}'),
    ),
  );

  static List<Challan> get challans {
    final partyList = parties;
    final qualityList = qualities;
    return [
      _challan(
        id: 1,
        number: 42,
        party: partyList[0],
        quality: qualityList[0],
        status: ChallanStatus.billed,
        revision: 2,
        date: DateTime.utc(2026, 8, 1),
        takaCount: 8,
        remarks: 'Fold and pack in waterproof wrapping.',
        currentPdfPath: 'preview://challans/42.pdf',
      ),
      _challan(
        id: 2,
        number: 43,
        party: partyList[1],
        quality: qualityList[1],
        status: ChallanStatus.billPending,
        revision: 1,
        date: DateTime.utc(2026, 8, 4),
        takaCount: 5,
        remarks: null,
      ),
      _challan(
        id: 3,
        number: 44,
        party: partyList[0],
        quality: qualityList[0],
        status: ChallanStatus.cancelled,
        revision: 2,
        date: DateTime.utc(2026, 8, 6),
        takaCount: 3,
        remarks: 'Cancelled preview sample.',
        cancellationReason: 'Duplicate order entered for preview.',
      ),
      _challan(
        id: 4,
        number: 45,
        party: partyList[1],
        quality: qualityList[0],
        status: ChallanStatus.billPending,
        revision: 1,
        date: DateTime.utc(2026, 8, 7),
        takaCount: 1,
        remarks: null,
      ),
      _challan(
        id: 5,
        number: 46,
        party: partyList[0],
        quality: qualityList[1],
        status: ChallanStatus.billPending,
        revision: 1,
        date: DateTime.utc(2026, 8, 8),
        takaCount: 48,
        remarks: 'Maximum-row keyboard entry preview.',
      ),
    ];
  }

  static Challan _challan({
    required int id,
    required int number,
    required Party party,
    required Quality quality,
    required ChallanStatus status,
    required int revision,
    required DateTime date,
    required int takaCount,
    required String? remarks,
    String? cancellationReason,
    String? currentPdfPath,
  }) => Challan(
    id: id,
    financialYear: '2026-27',
    documentNumber: number,
    challanDate: date,
    status: status,
    currentRevision: revision,
    company: companySnapshot,
    partyId: party.id,
    party: partySnapshot(party),
    broker: const BrokerSnapshot(
      brokerId: 1,
      brokerName: 'Shah Textile Brokerage',
    ),
    quality: qualitySnapshot(quality),
    takaEntries: takaEntries(takaCount),
    remarks: remarks,
    cancellationReason: cancellationReason,
    currentPdfPath: currentPdfPath,
    createdAt: date,
    updatedAt: date.add(Duration(hours: revision)),
  );

  static List<Bill> get bills {
    final challan = challans.first;
    const calculator = BillCalculator();
    final calculation = calculator.calculate(
      totalMetresHundredths: challan.totalMetresHundredths,
      ratePaisePerMetre: ExactRate.parse('126.50').paisePerMetre,
      gstRateBasisPoints: challan.quality.gstRateBasisPoints,
      sellerStateCode: challan.company.stateCode,
      placeOfSupplyStateCode: challan.party.billingStateCode ?? '24',
    );
    return [
      Bill(
        id: 1,
        challanId: challan.id,
        financialYear: challan.financialYear,
        documentNumber: challan.documentNumber,
        status: BillStatus.finalised,
        currentRevision: 2,
        company: challan.company,
        partyId: challan.partyId,
        party: challan.party,
        broker: challan.broker,
        quality: challan.quality,
        challanDate: challan.challanDate,
        totalTaka: challan.totalTaka,
        totalMetresHundredths: challan.totalMetresHundredths,
        billDate: DateTime.utc(2026, 8, 2),
        supplyDate: DateTime.utc(2026, 8, 2),
        dueDays: 30,
        dueDate: DateTime.utc(2026, 9, 1),
        rate: ExactRate.parse('126.50'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: 'Payment due within 30 days.',
        calculation: calculation,
        createdAt: DateTime.utc(2026, 8, 2),
        updatedAt: DateTime.utc(2026, 8, 2, 11),
        finalisedAt: DateTime.utc(2026, 8, 2, 11),
      ),
    ];
  }

  static List<DocumentTransaction> get transactions {
    final challanList = challans;
    return [
      DocumentTransaction(challan: challanList[0], bill: bills.first),
      DocumentTransaction(challan: challanList[1]),
      DocumentTransaction(challan: challanList[2]),
    ];
  }
}
