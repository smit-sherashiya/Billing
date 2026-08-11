import 'dart:convert';
import 'dart:typed_data';

import '../../core/models/active_status_filter.dart';
import '../../core/services/document_pdf_storage_service.dart';
import '../../core/services/managed_file_storage_service.dart';
import '../../features/authentication/domain/authentication_models.dart';
import '../../features/authentication/domain/authentication_repository.dart';
import '../../features/backup/application/backup_operation_gate.dart';
import '../../features/backup/application/backup_service.dart';
import '../../features/backup/data/local_backup_store.dart';
import '../../features/backup/data/sqlite_snapshot_service.dart';
import '../../features/backup/domain/backup_models.dart';
import '../../features/backup/domain/backup_platform_service.dart';
import '../../features/bills/domain/bill.dart';
import '../../features/bills/domain/bill_calculator.dart';
import '../../features/bills/domain/bill_pdf_service.dart';
import '../../features/bills/domain/bill_repository.dart';
import '../../features/broker_master/domain/broker.dart';
import '../../features/broker_master/domain/broker_repository.dart';
import '../../features/business_profile/domain/business_profile.dart';
import '../../features/business_profile/domain/business_profile_repository.dart';
import '../../features/challans/domain/challan.dart';
import '../../features/challans/domain/challan_pdf_service.dart';
import '../../features/challans/domain/challan_repository.dart';
import '../../features/licensing/domain/license_models.dart';
import '../../features/licensing/domain/license_repository.dart';
import '../../features/licensing/domain/license_service.dart';
import '../../features/managed_assets/domain/managed_asset.dart';
import '../../features/managed_assets/domain/managed_asset_repository.dart';
import '../../features/party_master/domain/party.dart';
import '../../features/party_master/domain/party_repository.dart';
import '../../features/quality_master/domain/quality.dart';
import '../../features/quality_master/domain/quality_repository.dart';
import '../../features/sales_register/domain/sales_register_file_service.dart';
import '../../features/sales_register/domain/sales_register_repository.dart';
import '../../features/sales_register/domain/sales_register_row.dart';
import '../../features/sales_register/domain/sales_register_workbook_service.dart';
import '../../features/settings/domain/pdf_folder_repository.dart';
import '../../features/settings/domain/bill_copy_label_settings_repository.dart';
import '../../features/transactions/domain/document_transaction.dart';
import '../../features/transactions/domain/document_transaction_repository.dart';
import '../../features/user_profile/domain/user_profile.dart';
import '../../features/user_profile/domain/user_profile_repository.dart';
import 'preview_sample_data.dart';

class PreviewRuntime {
  PreviewRuntime()
    : parties = PreviewPartyRepository(PreviewSampleData.parties),
      brokers = PreviewBrokerRepository(PreviewSampleData.brokers),
      qualities = PreviewQualityRepository(PreviewSampleData.qualities),
      businessProfiles = PreviewBusinessProfileRepository(
        PreviewSampleData.businessProfile,
      ),
      userProfiles = PreviewUserProfileRepository(
        PreviewSampleData.userProfile,
      ),
      assets = PreviewManagedAssetRepository(),
      authentication = PreviewAuthenticationRepository(),
      licensing = PreviewBlockedLicenseService(),
      licenseRecords = PreviewLicenseRepository(),
      pdfFolders = PreviewPdfFolderRepository(),
      billCopyLabels = PreviewBillCopyLabelSettingsRepository(),
      managedFiles = PreviewManagedFileStorageService(),
      salesRegister = PreviewSalesRegisterRepository(),
      backup = PreviewBlockedBackupService();

  final PreviewPartyRepository parties;
  final PreviewBrokerRepository brokers;
  final PreviewQualityRepository qualities;
  final PreviewBusinessProfileRepository businessProfiles;
  final PreviewUserProfileRepository userProfiles;
  final PreviewManagedAssetRepository assets;
  final PreviewAuthenticationRepository authentication;
  final PreviewBlockedLicenseService licensing;
  final PreviewLicenseRepository licenseRecords;
  final PreviewPdfFolderRepository pdfFolders;
  final PreviewBillCopyLabelSettingsRepository billCopyLabels;
  final PreviewManagedFileStorageService managedFiles;
  final PreviewSalesRegisterRepository salesRegister;
  final PreviewBlockedBackupService backup;

  late final PreviewChallanRepository challans = PreviewChallanRepository(
    PreviewSampleData.challans,
  );
  late final PreviewBillRepository bills = PreviewBillRepository(
    PreviewSampleData.bills,
  );
  late final PreviewDocumentTransactionRepository transactions =
      PreviewDocumentTransactionRepository(challans, bills);
  late final PreviewDocumentPdfStorageService pdfStorage =
      PreviewDocumentPdfStorageService(pdfFolders);
  late final PreviewChallanPdfService challanPdfs = PreviewChallanPdfService();
  late final PreviewBillPdfService billPdfs = PreviewBillPdfService();
}

bool _matchesStatus(bool active, ActiveStatusFilter status) => switch (status) {
  ActiveStatusFilter.active => active,
  ActiveStatusFilter.inactive => !active,
  ActiveStatusFilter.all => true,
};

class PreviewPartyRepository implements PartyRepository {
  PreviewPartyRepository(List<Party> values) : _values = [...values];
  final List<Party> _values;

  @override
  Future<List<Party>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final needle = query.trim().toLowerCase();
    return _values
        .where((party) => _matchesStatus(party.isActive, status))
        .where(
          (party) =>
              needle.isEmpty ||
              party.details.partyName.toLowerCase().contains(needle) ||
              (party.details.mobileNumber?.contains(needle) ?? false),
        )
        .toList(growable: false);
  }

  @override
  Future<List<Party>> listAllForDuplicateCheck() async => [..._values];

  @override
  Future<Party?> getById(int id) async =>
      _values.where((value) => value.id == id).firstOrNull;

  @override
  Future<Party> add(PartyDetails details) async {
    final item = Party(
      id: _values.fold(0, (max, value) => value.id > max ? value.id : max) + 1,
      details: details.normalized(),
      isActive: true,
      createdAt: PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
    );
    _values.add(item);
    return item;
  }

  @override
  Future<Party> update(int id, PartyDetails details) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    final item = Party(
      id: old.id,
      details: details.normalized(),
      isActive: old.isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
    _values[index] = item;
    return item;
  }

  @override
  Future<void> setActive(int id, bool isActive) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    _values[index] = Party(
      id: old.id,
      details: old.details,
      isActive: isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
  }
}

class PreviewBrokerRepository implements BrokerRepository {
  PreviewBrokerRepository(List<Broker> values) : _values = [...values];
  final List<Broker> _values;

  @override
  Future<List<Broker>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final needle = query.trim().toLowerCase();
    return _values
        .where((broker) => _matchesStatus(broker.isActive, status))
        .where(
          (broker) =>
              needle.isEmpty ||
              broker.details.brokerName.toLowerCase().contains(needle) ||
              (broker.details.mobileNumber?.contains(needle) ?? false),
        )
        .toList(growable: false);
  }

  @override
  Future<List<Broker>> listAllForDuplicateCheck() async => [..._values];

  @override
  Future<Broker?> getById(int id) async =>
      _values.where((value) => value.id == id).firstOrNull;

  @override
  Future<Broker> add(BrokerDetails details) async {
    final item = Broker(
      id: _values.fold(0, (max, value) => value.id > max ? value.id : max) + 1,
      details: details.normalized(),
      isActive: true,
      createdAt: PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
    );
    _values.add(item);
    return item;
  }

  @override
  Future<Broker> update(int id, BrokerDetails details) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    final item = Broker(
      id: old.id,
      details: details.normalized(),
      isActive: old.isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
    _values[index] = item;
    return item;
  }

  @override
  Future<void> setActive(int id, bool isActive) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    _values[index] = Broker(
      id: old.id,
      details: old.details,
      isActive: isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
  }
}

class PreviewQualityRepository implements QualityRepository {
  PreviewQualityRepository(List<Quality> values) : _values = [...values];
  final List<Quality> _values;

  @override
  Future<void> ensureDefaultSeeded() async {}

  @override
  Future<List<Quality>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final needle = query.trim().toLowerCase();
    return _values
        .where((quality) => _matchesStatus(quality.isActive, status))
        .where(
          (quality) =>
              needle.isEmpty ||
              quality.details.qualityName.toLowerCase().contains(needle) ||
              quality.details.hsnSac.toLowerCase().contains(needle) ||
              quality.details.unit.toLowerCase().contains(needle),
        )
        .toList(growable: false);
  }

  @override
  Future<Quality?> getById(int id) async =>
      _values.where((value) => value.id == id).firstOrNull;

  @override
  Future<Quality> add(QualityDetails details) async {
    final item = Quality(
      id: _values.fold(0, (max, value) => value.id > max ? value.id : max) + 1,
      details: details.normalized(),
      isActive: true,
      createdAt: PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
    );
    _values.add(item);
    return item;
  }

  @override
  Future<Quality> update(int id, QualityDetails details) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    final item = Quality(
      id: old.id,
      details: details.normalized(),
      isActive: old.isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
    _values[index] = item;
    return item;
  }

  @override
  Future<void> setActive(int id, bool isActive) async {
    final index = _values.indexWhere((value) => value.id == id);
    final old = _values[index];
    _values[index] = Quality(
      id: old.id,
      details: old.details,
      isActive: isActive,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
  }
}

class PreviewBusinessProfileRepository implements BusinessProfileRepository {
  PreviewBusinessProfileRepository(BusinessProfileVersion active)
    : _active = active,
      _history = [active];
  BusinessProfileVersion _active;
  BusinessProfileData? _draft;
  final List<BusinessProfileVersion> _history;

  @override
  Future<bool> hasCompleteProfile() async => true;
  @override
  Future<BusinessProfileVersion?> getActive() async => _active;
  @override
  Future<BusinessProfileVersion?> getDraft() async => _draft == null
      ? null
      : BusinessProfileVersion(
          id: -1,
          versionNumber: _active.versionNumber,
          effectiveFrom: PreviewSampleData.now,
          createdAt: PreviewSampleData.now,
          updatedAt: PreviewSampleData.now,
          isActive: false,
          isDraft: true,
          data: _draft!,
        );
  @override
  Future<void> saveDraft(BusinessProfileData data) async => _draft = data;
  @override
  Future<BusinessProfileVersion> completeInitialSetup(
    BusinessProfileData data,
  ) => createNewVersion(data);
  @override
  Future<BusinessProfileVersion> createNewVersion(
    BusinessProfileData data,
  ) async {
    _active = BusinessProfileVersion(
      id: _history.length + 1,
      versionNumber: _active.versionNumber + 1,
      effectiveFrom: PreviewSampleData.now,
      createdAt: PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
      isActive: true,
      isDraft: false,
      data: data.normalized(),
    );
    _history.insert(0, _active);
    return _active;
  }

  @override
  Future<List<BusinessProfileVersion>> getVersionHistory() async => [
    ..._history,
  ];
  @override
  Future<BusinessProfileVersion> restoreVersion(int versionId) async {
    final selected = _history.firstWhere((value) => value.id == versionId);
    return createNewVersion(selected.data);
  }
}

class PreviewUserProfileRepository implements UserProfileRepository {
  PreviewUserProfileRepository(UserProfileRevision current)
    : _current = current,
      _history = [current];
  UserProfileRevision _current;
  final List<UserProfileRevision> _history;

  @override
  Future<UserProfileRevision?> getCurrent(int userId) async => _current;
  @override
  Future<List<UserProfileRevision>> getHistory(int userId) async => [
    ..._history,
  ];
  @override
  Future<UserProfileRevision> update(int userId, UserProfileData data) async {
    _current = UserProfileRevision(
      id: _history.length + 1,
      userId: userId,
      revisionNumber: _current.revisionNumber + 1,
      data: data.normalized(),
      createdAt: PreviewSampleData.now,
      isCurrent: true,
    );
    _history.insert(0, _current);
    return _current;
  }

  @override
  Future<UserProfileRevision> restore(int userId, int revisionId) async {
    final selected = _history.firstWhere((value) => value.id == revisionId);
    return update(userId, selected.data);
  }
}

class PreviewAuthenticationRepository implements AuthenticationRepository {
  @override
  Future<bool> hasProvisionedUser() async => true;
  @override
  Future<AuthenticatedUser> provisionInitialUser({
    required String username,
    required String password,
  }) async => AuthenticatedUser(id: 1, username: username);
  @override
  Future<AuthenticationResult> authenticate({
    required String username,
    required String password,
  }) async => AuthenticationResult(
    status: AuthenticationStatus.success,
    user: AuthenticatedUser(id: 1, username: username),
  );
  @override
  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) async => true;
  @override
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async => true;
}

class PreviewBlockedLicenseService implements LicenseService {
  int callCount = 0;
  @override
  bool get isConfigured => false;
  Never _blocked() {
    callCount += 1;
    throw UnsupportedError('Licence calls are blocked in SpeedyBill Preview.');
  }

  @override
  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  }) async => _blocked();
  @override
  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  }) async => _blocked();
}

class PreviewLicenseRepository implements LicenseRepository {
  @override
  Future<LicenseRecord?> getCached() async => null;
  @override
  Future<void> save(LicenseRecord record) async {}
  @override
  Future<void> clear() async {}
}

class PreviewBlockedBackupService implements BackupService {
  int operationCount = 0;

  @override
  SqliteSnapshotService get snapshotService => throw UnsupportedError(
    'The production database snapshot service is blocked in Preview.',
  );
  @override
  LocalBackupStore get store => throw UnsupportedError(
    'The production backup store is blocked in Preview.',
  );
  @override
  BackupOperationGate get gate => throw UnsupportedError(
    'The production backup gate is blocked in Preview.',
  );
  @override
  BackupPlatformService get platformService => throw UnsupportedError(
    'The production backup platform service is blocked in Preview.',
  );
  @override
  Future<List<BackupRestorePoint>> listRestorePoints() async => const [];
  @override
  Future<BackupRestorePoint?> latestSuccessfulBackup() async => null;
  @override
  Future<BackupCreationResult?> createAutomaticIfEligible() async {
    operationCount += 1;
    throw UnsupportedError('Automatic backup is disabled in Preview.');
  }

  @override
  Future<BackupCreationResult> create(BackupType type) async {
    operationCount += 1;
    throw UnsupportedError('Backup is disabled in Preview.');
  }

  @override
  Future<BackupCreationResult> createWithinGate(
    BackupType type, {
    Set<String> protectedPackagePaths = const {},
  }) => create(type);
}

class PreviewManagedAssetRepository implements ManagedAssetRepository {
  final Map<String, ManagedAsset> _assets = {};
  int _nextId = 1;
  @override
  Future<ManagedAsset> importImageFile(
    String sourcePath,
    ManagedAssetType type,
  ) => throw UnsupportedError(
    'Preview does not read or import files from the workstation.',
  );
  @override
  Future<ManagedAsset> importImageBytes({
    required Uint8List bytes,
    required String originalFilename,
    required ManagedAssetType type,
  }) async {
    final asset = ManagedAsset(
      id: 'preview-asset-${_nextId++}',
      type: type,
      mimeType: 'image/png',
      originalFilename: originalFilename,
      bytes: Uint8List.fromList(bytes),
      sha256: 'preview-only',
      width: 1,
      height: 1,
      createdAt: PreviewSampleData.now,
      isActive: true,
    );
    _assets[asset.id] = asset;
    return asset;
  }

  @override
  Future<ManagedAsset?> getById(String id) async => _assets[id];
  @override
  Future<Uint8List?> getBytes(String? id) async =>
      id == null ? null : _assets[id]?.bytes;
  @override
  Future<ManagedAsset?> createDocumentCompanyLogoSnapshot(
    String? sourceId,
  ) async => sourceId == null ? null : _assets[sourceId];
  @override
  Future<bool> deleteIfUnreferenced(String id) async =>
      _assets.remove(id) != null;
}

class PreviewManagedFileStorageService implements ManagedFileStorageService {
  @override
  Future<String> importImage(String sourcePath, ManagedImageKind kind) =>
      throw UnsupportedError(
        'Preview does not import images from the workstation.',
      );
}

class PreviewPdfFolderRepository implements PdfFolderRepository {
  String _path = r'X:\SpeedyBillPreview\PDFs (not written)';
  @override
  Future<String> getRootFolder() async => _path;
  @override
  Future<String> getDefaultRootFolder() async => _path;
  @override
  Future<void> setRootFolder(String path) async => _path = path;
}

class PreviewBillCopyLabelSettingsRepository
    implements BillCopyLabelSettingsRepository {
  bool _enabled = true;

  @override
  Future<bool> areCopyLabelsEnabled() async => _enabled;

  @override
  Future<void> setCopyLabelsEnabled(bool enabled) async => _enabled = enabled;
}

class PreviewDocumentPdfStorageService extends DocumentPdfStorageService {
  PreviewDocumentPdfStorageService(super.folderRepository);
  @override
  Future<String> latestFilePath({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async => 'preview://${kind.name}/$financialYear/$documentNumber.pdf';
  @override
  Future<StoredPdfFiles> save({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
    required int revisionNumber,
    required Uint8List bytes,
  }) async => StoredPdfFiles(
    currentFilePath:
        'preview://${kind.name}/$financialYear/$documentNumber.pdf',
  );
  @override
  Future<void> openFolder(String filePath) async {}
  @override
  Future<void> openPdf(String filePath) async {}
  @override
  Future<void> openDocumentFolder({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async {}
  @override
  Future<bool> currentFileExists({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async => true;
}

class PreviewChallanPdfService implements ChallanPdfService {
  @override
  Future<Uint8List> buildPdf(Challan challan) async => Uint8List.fromList([1]);
  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async =>
      GeneratedChallanPdf(
        filePath: 'preview://challans/${challan.documentNumber}.pdf',
        contentSha256: 'preview-challan-${challan.currentRevision}',
        bytes: Uint8List.fromList([1]),
      );
}

class PreviewBillPdfService implements BillPdfService {
  @override
  Future<Uint8List> buildPdf(Bill bill) async => Uint8List.fromList([1]);
  @override
  Future<GeneratedBillPdf> generateAndSave(Bill bill) async => GeneratedBillPdf(
    filePath: 'preview://bills/${bill.documentNumber}.pdf',
    contentSha256: 'preview-bill-${bill.currentRevision}',
    bytes: Uint8List.fromList([1]),
  );
}

class PreviewChallanPrintService implements ChallanPrintService {
  @override
  Future<void> printPdf(Challan challan, String filePath) async {}
}

class PreviewBillPrintService implements BillPrintService {
  @override
  Future<void> printPdf(Bill bill, String filePath) async {}
}

class PreviewChallanRepository implements ChallanRepository {
  PreviewChallanRepository(List<Challan> values) : items = [...values];
  final List<Challan> items;
  final Map<int, ChallanPdfRecord> _pdfs = {};

  @override
  Future<Challan> create(
    ChallanDraft draft, {
    required String saveToken,
  }) async {
    final id =
        items.fold(0, (max, value) => value.id > max ? value.id : max) + 1;
    final number =
        items.fold(
          0,
          (max, value) =>
              value.documentNumber > max ? value.documentNumber : max,
        ) +
        1;
    final item = Challan(
      id: id,
      financialYear: draft.financialYear,
      documentNumber: number,
      challanDate: draft.challanDate,
      status: ChallanStatus.billPending,
      currentRevision: 1,
      company: draft.company,
      partyId: draft.partyId,
      party: draft.party,
      broker: draft.broker,
      quality: draft.quality,
      takaEntries: draft.takaEntries,
      declaration: draft.declaration ?? defaultChallanDeclaration,
      remarks: draft.remarks,
      createdAt: PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
    );
    items.add(item);
    return item;
  }

  @override
  Future<Challan> update(
    int id,
    ChallanDraft draft, {
    LinkedChallanUpdate? updateLinkedDocuments,
  }) async {
    final index = items.indexWhere((value) => value.id == id);
    final old = items[index];
    final item = Challan(
      id: old.id,
      financialYear: old.financialYear,
      documentNumber: old.documentNumber,
      challanDate: draft.challanDate,
      status: old.status,
      currentRevision: old.currentRevision + 1,
      company: draft.company,
      partyId: draft.partyId,
      party: draft.party,
      broker: draft.broker,
      quality: draft.quality,
      takaEntries: draft.takaEntries,
      declaration: draft.declaration ?? old.declaration,
      remarks: draft.remarks,
      cancellationReason: old.cancellationReason,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
    await updateLinkedDocuments?.call(item);
    items[index] = item;
    return item;
  }

  @override
  Future<Challan> cancel(int id, {String? reason}) async {
    final index = items.indexWhere((value) => value.id == id);
    final old = items[index];
    final item = Challan(
      id: old.id,
      financialYear: old.financialYear,
      documentNumber: old.documentNumber,
      challanDate: old.challanDate,
      status: ChallanStatus.cancelled,
      currentRevision: old.currentRevision + 1,
      company: old.company,
      partyId: old.partyId,
      party: old.party,
      broker: old.broker,
      quality: old.quality,
      takaEntries: old.takaEntries,
      declaration: old.declaration,
      remarks: old.remarks,
      cancellationReason: reason,
      createdAt: old.createdAt,
      updatedAt: PreviewSampleData.now,
    );
    items[index] = item;
    return item;
  }

  @override
  Future<Challan?> getById(int id) async =>
      items.where((value) => value.id == id).firstOrNull;
  @override
  Future<List<Challan>> listForFinancialYear(String financialYear) async =>
      items.where((value) => value.financialYear == financialYear).toList();
  @override
  Future<List<Challan>> listHistory({
    String query = '',
    String? financialYear,
    ChallanStatus? status,
  }) async {
    final needle = query.toLowerCase();
    return items
        .where(
          (value) =>
              financialYear == null || value.financialYear == financialYear,
        )
        .where((value) => status == null || value.status == status)
        .where(
          (value) =>
              needle.isEmpty ||
              value.party.partyName.toLowerCase().contains(needle) ||
              value.documentNumber.toString().contains(needle),
        )
        .toList();
  }

  @override
  Future<List<Challan>> listForParty(int partyId) async =>
      items.where((value) => value.partyId == partyId).toList();
  @override
  Future<List<String>> listFinancialYears() async =>
      items.map((value) => value.financialYear).toSet().toList();
  @override
  Future<List<ChallanRevision>> listRevisions(int challanId) async {
    final item = await getById(challanId);
    if (item == null) return [];
    final revisions = <ChallanRevision>[
      ChallanRevision(
        revisionNumber: item.currentRevision,
        eventType: item.status == ChallanStatus.cancelled
            ? 'cancelled'
            : 'updated',
        snapshotJson: item.encodedSnapshot(),
        createdAt: item.updatedAt,
      ),
    ];
    if (item.currentRevision > 1) {
      final historical = Map<String, dynamic>.from(
        jsonDecode(item.encodedSnapshot()) as Map,
      );
      final party = Map<String, dynamic>.from(historical['party'] as Map);
      final quality = Map<String, dynamic>.from(historical['quality'] as Map);
      party['partyName'] = 'Historical Challan Party';
      quality['qualityName'] = 'Historical Cotton Quality';
      historical
        ..['currentRevision'] = item.currentRevision - 1
        ..['status'] = item.status == ChallanStatus.cancelled
            ? ChallanStatus.billed.storageValue
            : item.status.storageValue
        ..['party'] = party
        ..['brokerName'] = 'Historical Broker'
        ..['quality'] = quality
        ..['takaEntries'] = (historical['takaEntries'] as List).take(3).toList()
        ..['remarks'] = 'Historical Challan Remark'
        ..['declaration'] = 'HISTORICAL CHALLAN DECLARATION'
        ..['cancellationReason'] = null;
      revisions.add(
        ChallanRevision(
          revisionNumber: item.currentRevision - 1,
          eventType: 'created',
          snapshotJson: jsonEncode(historical),
          createdAt: item.createdAt,
        ),
      );
    }
    return revisions;
  }

  @override
  Future<void> recordGeneratedPdf({
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  }) async {
    _pdfs[challanId] = ChallanPdfRecord(
      id: challanId,
      challanId: challanId,
      revisionNumber: revisionNumber,
      filePath: filePath,
      contentSha256: contentSha256,
      createdAt: PreviewSampleData.now,
    );
  }

  @override
  Future<ChallanPdfRecord?> getCurrentPdf(int challanId) async =>
      _pdfs[challanId];
}

class PreviewBillRepository implements BillRepository {
  PreviewBillRepository(List<Bill> values) : items = [...values];
  final List<Bill> items;
  final Map<int, BillPdfRecord> _pdfs = {};
  final BillCalculator _calculator = const BillCalculator();

  @override
  Future<Bill> getOrCreateDraft(Challan challan) async {
    final existing = await getByChallanId(challan.id);
    if (existing != null) return existing;
    final item = _fromDraft(
      id: items.fold(0, (max, value) => value.id > max ? value.id : max) + 1,
      challan: challan,
      draft: BillDraft(
        billDate: PreviewSampleData.now,
        supplyDate: PreviewSampleData.now,
        dueDays: 30,
        placeOfSupplyState: challan.party.billingState ?? 'Gujarat',
        placeOfSupplyStateCode: challan.party.billingStateCode ?? '24',
        remark: null,
      ),
      status: BillStatus.draft,
      revision: 1,
    );
    items.add(item);
    return item;
  }

  @override
  Future<Bill?> getById(int id) async =>
      items.where((value) => value.id == id).firstOrNull;
  @override
  Future<Bill?> getByChallanId(int challanId) async =>
      items.where((value) => value.challanId == challanId).firstOrNull;
  @override
  Future<Bill> saveDraft(int id, BillDraft draft) =>
      _replace(id, draft, BillStatus.draft);
  @override
  Future<Bill> finalise(int id, BillDraft draft) =>
      _replace(id, draft, BillStatus.finalised);
  @override
  Future<Bill> update(int id, BillDraft draft) async {
    final old = (await getById(id))!;
    return _replace(id, draft, old.status);
  }

  Future<Bill> _replace(int id, BillDraft draft, BillStatus status) async {
    final index = items.indexWhere((value) => value.id == id);
    final old = items[index];
    final item = _fromDraft(
      id: old.id,
      challan: _asChallan(old),
      draft: draft,
      status: status,
      revision: old.currentRevision + 1,
      createdAt: old.createdAt,
    );
    items[index] = item;
    return item;
  }

  @override
  Future<Bill> cancel(int id, {String? reason}) async {
    final index = items.indexWhere((value) => value.id == id);
    final old = items[index];
    final item = _copyBill(
      old,
      status: BillStatus.cancelled,
      revision: old.currentRevision + 1,
      cancellationReason: reason,
    );
    items[index] = item;
    return item;
  }

  @override
  Future<Bill?> syncFromChallan(Challan challan) async {
    final bill = await getByChallanId(challan.id);
    if (bill == null) return null;
    final index = items.indexWhere((value) => value.id == bill.id);
    final updated = Bill(
      id: bill.id,
      challanId: challan.id,
      financialYear: challan.financialYear,
      documentNumber: challan.documentNumber,
      status: bill.status,
      currentRevision: bill.currentRevision + 1,
      company: challan.company,
      partyId: challan.partyId,
      party: challan.party,
      broker: challan.broker,
      quality: challan.quality,
      challanDate: challan.challanDate,
      totalTaka: challan.totalTaka,
      totalMetresHundredths: challan.totalMetresHundredths,
      billDate: bill.billDate,
      supplyDate: bill.supplyDate,
      dueDays: bill.dueDays,
      dueDate: bill.dueDate,
      rate: bill.rate,
      placeOfSupplyState: bill.placeOfSupplyState,
      placeOfSupplyStateCode: bill.placeOfSupplyStateCode,
      remark: bill.remark,
      calculation: bill.rate == null
          ? null
          : _calculator.calculate(
              totalMetresHundredths: challan.totalMetresHundredths,
              ratePaisePerMetre: bill.rate!.paisePerMetre,
              gstRateBasisPoints: challan.quality.gstRateBasisPoints,
              sellerStateCode: challan.company.stateCode,
              placeOfSupplyStateCode: bill.placeOfSupplyStateCode,
            ),
      cancellationReason: bill.cancellationReason,
      createdAt: bill.createdAt,
      updatedAt: PreviewSampleData.now,
      finalisedAt: bill.finalisedAt,
    );
    items[index] = updated;
    return updated;
  }

  @override
  Future<List<BillRevision>> listRevisions(int billId) async {
    final item = await getById(billId);
    if (item == null) return [];
    final revisions = <BillRevision>[
      BillRevision(
        revisionNumber: item.currentRevision,
        eventType: item.status == BillStatus.cancelled
            ? 'cancelled'
            : item.status == BillStatus.draft
            ? 'draft_created'
            : 'updated',
        snapshotJson: item.encodedSnapshot(),
        createdAt: item.updatedAt,
      ),
    ];
    if (item.currentRevision > 1) {
      final historical = Map<String, dynamic>.from(
        jsonDecode(item.encodedSnapshot()) as Map,
      );
      final party = Map<String, dynamic>.from(historical['party'] as Map);
      final quality = Map<String, dynamic>.from(historical['quality'] as Map);
      party['partyName'] = 'Historical Bill Party';
      quality['qualityName'] = 'Historical Bill Quality';
      historical
        ..['currentRevision'] = item.currentRevision - 1
        ..['status'] = BillStatus.finalised.storageValue
        ..['party'] = party
        ..['brokerName'] = 'Historical Bill Broker'
        ..['quality'] = quality
        ..['ratePaisePerMetre'] = 12000
        ..['remark'] = 'Historical Bill Remark'
        ..['taxableAmountPaise'] = 100000
        ..['cgstPaise'] = 2500
        ..['sgstPaise'] = 2500
        ..['preRoundTotalPaise'] = 105000
        ..['roundOffPaise'] = 0
        ..['finalAmountPaise'] = 105000
        ..['amountInWords'] = 'Rupees One Thousand Fifty Only'
        ..['cancellationReason'] = null;
      revisions.add(
        BillRevision(
          revisionNumber: item.currentRevision - 1,
          eventType: 'finalised',
          snapshotJson: jsonEncode(historical),
          createdAt: item.createdAt,
        ),
      );
    }
    return revisions;
  }

  @override
  Future<void> recordGeneratedPdf({
    required int billId,
    required int challanId,
    required int revisionNumber,
    required String filePath,
    required String contentSha256,
  }) async {
    _pdfs[billId] = BillPdfRecord(
      filePath: filePath,
      contentSha256: contentSha256,
      revisionNumber: revisionNumber,
      createdAt: PreviewSampleData.now,
    );
  }

  @override
  Future<BillPdfRecord?> getCurrentPdf(int billId) async => _pdfs[billId];

  Bill _fromDraft({
    required int id,
    required Challan challan,
    required BillDraft draft,
    required BillStatus status,
    required int revision,
    DateTime? createdAt,
  }) {
    final normalized = draft.normalized();
    final calculation = normalized.rate == null
        ? null
        : _calculator.calculate(
            totalMetresHundredths: challan.totalMetresHundredths,
            ratePaisePerMetre: normalized.rate!.paisePerMetre,
            gstRateBasisPoints: challan.quality.gstRateBasisPoints,
            sellerStateCode: challan.company.stateCode,
            placeOfSupplyStateCode: normalized.placeOfSupplyStateCode,
          );
    return Bill(
      id: id,
      challanId: challan.id,
      financialYear: challan.financialYear,
      documentNumber: challan.documentNumber,
      status: status,
      currentRevision: revision,
      company: challan.company,
      partyId: challan.partyId,
      party: challan.party,
      broker: challan.broker,
      quality: challan.quality,
      challanDate: challan.challanDate,
      totalTaka: challan.totalTaka,
      totalMetresHundredths: challan.totalMetresHundredths,
      billDate: normalized.billDate,
      supplyDate: normalized.supplyDate,
      dueDays: normalized.dueDays,
      dueDate: normalized.dueDate,
      rate: normalized.rate,
      placeOfSupplyState: normalized.placeOfSupplyState,
      placeOfSupplyStateCode: normalized.placeOfSupplyStateCode,
      remark: normalized.remark,
      calculation: calculation,
      createdAt: createdAt ?? PreviewSampleData.now,
      updatedAt: PreviewSampleData.now,
      finalisedAt: status == BillStatus.finalised
          ? PreviewSampleData.now
          : null,
    );
  }

  Challan _asChallan(Bill bill) => Challan(
    id: bill.challanId,
    financialYear: bill.financialYear,
    documentNumber: bill.documentNumber,
    challanDate: bill.challanDate,
    status: ChallanStatus.billed,
    currentRevision: bill.currentRevision,
    company: bill.company,
    partyId: bill.partyId,
    party: bill.party,
    broker: bill.broker,
    quality: bill.quality,
    takaEntries: List.generate(
      bill.totalTaka,
      (index) => ChallanTakaEntry(
        serialNumber: index + 1,
        takaNumber: 'P-${index + 1}',
        metres: Metres.fromHundredths(
          (bill.totalMetresHundredths ~/ bill.totalTaka).clamp(1, 1000000000),
        ),
      ),
    ),
    remarks: bill.remark,
    createdAt: bill.createdAt,
    updatedAt: bill.updatedAt,
  );

  Bill _copyBill(
    Bill bill, {
    required BillStatus status,
    required int revision,
    String? cancellationReason,
  }) => Bill(
    id: bill.id,
    challanId: bill.challanId,
    financialYear: bill.financialYear,
    documentNumber: bill.documentNumber,
    status: status,
    currentRevision: revision,
    company: bill.company,
    partyId: bill.partyId,
    party: bill.party,
    broker: bill.broker,
    quality: bill.quality,
    challanDate: bill.challanDate,
    totalTaka: bill.totalTaka,
    totalMetresHundredths: bill.totalMetresHundredths,
    billDate: bill.billDate,
    supplyDate: bill.supplyDate,
    dueDays: bill.dueDays,
    dueDate: bill.dueDate,
    rate: bill.rate,
    placeOfSupplyState: bill.placeOfSupplyState,
    placeOfSupplyStateCode: bill.placeOfSupplyStateCode,
    remark: bill.remark,
    calculation: bill.calculation,
    cancellationReason: cancellationReason,
    createdAt: bill.createdAt,
    updatedAt: PreviewSampleData.now,
    finalisedAt: bill.finalisedAt,
  );
}

class PreviewDocumentTransactionRepository
    implements DocumentTransactionRepository {
  PreviewDocumentTransactionRepository(this._challans, this._bills);
  final PreviewChallanRepository _challans;
  final PreviewBillRepository _bills;

  List<DocumentTransaction> _all() => _challans.items
      .map(
        (challan) => DocumentTransaction(
          challan: challan,
          bill: _bills.items
              .where((bill) => bill.challanId == challan.id)
              .firstOrNull,
        ),
      )
      .toList();
  @override
  Future<List<DocumentTransaction>> listForFinancialYear(
    String financialYear, {
    DocumentTransactionStatus? status,
  }) async => _all()
      .where((value) => value.financialYear == financialYear)
      .where((value) => status == null || value.status == status)
      .toList();
  @override
  Future<List<DocumentTransaction>> listHistory({
    String query = '',
    String? financialYear,
    DocumentTransactionStatus? status,
  }) async {
    final needle = query.toLowerCase();
    return _all()
        .where(
          (value) =>
              financialYear == null || value.financialYear == financialYear,
        )
        .where((value) => status == null || value.status == status)
        .where(
          (value) =>
              needle.isEmpty ||
              value.partyName.toLowerCase().contains(needle) ||
              value.documentNumber.toString().contains(needle),
        )
        .toList();
  }

  @override
  Future<List<String>> listFinancialYears() async =>
      _all().map((value) => value.financialYear).toSet().toList();
  @override
  Future<DocumentTransaction?> getByChallanId(int challanId) async =>
      _all().where((value) => value.challan.id == challanId).firstOrNull;
}

enum PreviewSalesRegisterMode { success, validationBlocked, failed, slow }

class PreviewSalesRegisterRepository implements SalesRegisterRepository {
  PreviewSalesRegisterRepository({
    this.mode = PreviewSalesRegisterMode.success,
  });

  final PreviewSalesRegisterMode mode;
  String? lastCountFinancialYear;
  String? lastListFinancialYear;

  SalesRegisterRow get _row {
    final bill = PreviewSampleData.bills.first;
    final interstate = mode == PreviewSalesRegisterMode.validationBlocked;
    final placeCode = interstate ? '27' : bill.placeOfSupplyStateCode;
    final calculation = const BillCalculator().calculate(
      totalMetresHundredths: bill.totalMetresHundredths,
      ratePaisePerMetre: bill.rate!.paisePerMetre,
      gstRateBasisPoints: bill.quality.gstRateBasisPoints,
      sellerStateCode: bill.company.stateCode,
      placeOfSupplyStateCode: placeCode,
    );
    return SalesRegisterRow(
      billId: bill.id,
      financialYear: bill.financialYear,
      billNumber: bill.documentNumber,
      billDate: bill.billDate,
      partyName: bill.party.partyName,
      partyGstin: bill.party.gstin,
      totalTaka: bill.totalTaka,
      totalMetresHundredths: bill.totalMetresHundredths,
      unit: bill.quality.unit,
      ratePaisePerUnit: bill.rate!.paisePerMetre,
      taxableAmountPaise: calculation.taxableAmountPaise,
      cgstPaise: calculation.cgstPaise,
      sgstPaise: calculation.sgstPaise,
      igstPaise: calculation.igstPaise,
      finalAmountPaise: calculation.finalAmountPaise,
      status: SalesRegisterBillStatus.finalised,
      remark: null,
      gstRateBasisPoints: bill.quality.gstRateBasisPoints,
      sellerStateCode: bill.company.stateCode,
      placeOfSupplyStateCode: placeCode,
    );
  }

  @override
  Future<List<String>> listAvailableFinancialYears() async => [
    '2026-27',
    '2025-26',
  ];
  @override
  Future<int> countEligibleBills(String financialYear) async {
    lastCountFinancialYear = financialYear;
    return 1;
  }

  @override
  Future<List<SalesRegisterRow>> listEligibleBills(String financialYear) async {
    lastListFinancialYear = financialYear;
    if (mode == PreviewSalesRegisterMode.slow) {
      await Future<void>.delayed(const Duration(seconds: 5));
    }
    if (mode == PreviewSalesRegisterMode.failed) {
      throw StateError('Preview export failure');
    }
    return [_row];
  }
}

class PreviewSalesRegisterFileService implements SalesRegisterFileService {
  PreviewSalesRegisterFileService({
    this.savePath = r'C:\Preview\SpeedyBill_Sales_Register.xlsx',
  });

  final String? savePath;

  @override
  Future<String?> chooseSavePath(String suggestedFileName) async => savePath;
  @override
  Future<bool> exists(String path) async => false;
  @override
  Future<void> openFile(String savedFilePath) async {}
  @override
  Future<void> save(
    String path,
    Uint8List bytes, {
    required bool overwrite,
  }) async {}
  @override
  Future<void> openFolder(String savedFilePath) async {}
}

class PreviewSalesRegisterWorkbookService
    implements SalesRegisterWorkbookService {
  @override
  Uint8List generate(List<SalesRegisterRow> rows) => Uint8List(0);
}
