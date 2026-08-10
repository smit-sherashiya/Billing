import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/services/device_identity_service.dart';
import '../../features/authentication/domain/authentication_models.dart';
import '../../features/backup/application/backup_controller.dart';
import '../../features/backup/domain/backup_models.dart';
import '../../features/licensing/domain/license_models.dart';
import '../../features/startup/application/app_coordinator.dart';
import 'preview_fakes.dart';
import 'preview_sample_data.dart';

final previewRuntimeProvider = Provider<PreviewRuntime>(
  (ref) => throw StateError(
    'previewRuntimeProvider must be overridden by SpeedyBillPreview.',
  ),
);

class PreviewDependencies {
  PreviewDependencies._({required this.runtime, required this.coordinator});

  factory PreviewDependencies.create() {
    final runtime = PreviewRuntime();
    final coordinator = PreviewAppCoordinator(runtime)
      ..initialized = true
      ..licenseStatus = LicenseStatus.active
      ..hasProvisionedUser = true
      ..authenticated = true
      ..currentUser = const AuthenticatedUser(id: 1, username: 'preview')
      ..profileComplete = true
      ..activeProfile = PreviewSampleData.businessProfile
      ..currentUserProfile = PreviewSampleData.userProfile;
    return PreviewDependencies._(runtime: runtime, coordinator: coordinator);
  }

  final PreviewRuntime runtime;
  final AppCoordinator coordinator;

  List<Override> get overrides => [
    previewRuntimeProvider.overrideWithValue(runtime),
    databaseLocationProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production database location is blocked in Preview.',
      ),
    ),
    databaseLifecycleProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production database lifecycle is blocked in Preview.',
      ),
    ),
    databaseProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production database is blocked in Preview.',
      ),
    ),
    licenseServiceProvider.overrideWithValue(runtime.licensing),
    licenseRepositoryProvider.overrideWithValue(runtime.licenseRecords),
    authenticationRepositoryProvider.overrideWithValue(runtime.authentication),
    businessProfileRepositoryProvider.overrideWithValue(
      runtime.businessProfiles,
    ),
    userProfileRepositoryProvider.overrideWithValue(runtime.userProfiles),
    managedAssetRepositoryProvider.overrideWithValue(runtime.assets),
    managedFileStorageServiceProvider.overrideWithValue(runtime.managedFiles),
    partyRepositoryProvider.overrideWithValue(runtime.parties),
    brokerRepositoryProvider.overrideWithValue(runtime.brokers),
    qualityRepositoryProvider.overrideWithValue(runtime.qualities),
    challanRepositoryProvider.overrideWithValue(runtime.challans),
    billRepositoryProvider.overrideWithValue(runtime.bills),
    documentTransactionRepositoryProvider.overrideWithValue(
      runtime.transactions,
    ),
    pdfFolderRepositoryProvider.overrideWithValue(runtime.pdfFolders),
    billCopyLabelSettingsRepositoryProvider.overrideWithValue(
      runtime.billCopyLabels,
    ),
    documentPdfStorageServiceProvider.overrideWithValue(runtime.pdfStorage),
    challanPdfServiceProvider.overrideWithValue(runtime.challanPdfs),
    billPdfServiceProvider.overrideWithValue(runtime.billPdfs),
    challanPrintServiceProvider.overrideWithValue(PreviewChallanPrintService()),
    billPrintServiceProvider.overrideWithValue(PreviewBillPrintService()),
    salesRegisterRepositoryProvider.overrideWithValue(runtime.salesRegister),
    salesRegisterFileServiceProvider.overrideWithValue(
      PreviewSalesRegisterFileService(),
    ),
    salesRegisterWorkbookServiceProvider.overrideWithValue(
      PreviewSalesRegisterWorkbookService(),
    ),
    backupPlatformServiceProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production backup platform is blocked in Preview.',
      ),
    ),
    backupStoreProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production backup store is blocked in Preview.',
      ),
    ),
    sqliteSnapshotServiceProvider.overrideWith(
      (ref) => throw UnsupportedError(
        'The production SQLite snapshot service is blocked in Preview.',
      ),
    ),
    backupServiceProvider.overrideWithValue(runtime.backup),
    backupControllerProvider.overrideWith(
      (ref) => BackupController(runtime.backup)
        ..status = BackupUiStatus.success
        ..lastSuccessfulBackupUtc = PreviewSampleData.now.subtract(
          const Duration(hours: 3),
        ),
    ),
    restoreServiceProvider.overrideWith(
      (ref) => throw UnsupportedError('Restore is unavailable in Preview.'),
    ),
    restoreControllerProvider.overrideWith(
      (ref) => throw UnsupportedError('Restore is unavailable in Preview.'),
    ),
    appCoordinatorProvider.overrideWith((ref) => coordinator),
  ];
}

class PreviewAppCoordinator extends AppCoordinator {
  PreviewAppCoordinator(PreviewRuntime runtime)
    : super(
        licenseService: runtime.licensing,
        licenseRepository: runtime.licenseRecords,
        deviceIdentityService: const FixedDeviceIdentityService(
          'speedybill-preview-device',
        ),
        authenticationRepository: runtime.authentication,
        businessProfileRepository: runtime.businessProfiles,
        userProfileRepository: runtime.userProfiles,
        managedAssetRepository: runtime.assets,
      );

  @override
  Future<void> initialize() async {}

  @override
  void recordActivity() {}

  @override
  void lockNow() {}

  @override
  void logout() {}

  @override
  void clearSessionOnClose() {}
}
