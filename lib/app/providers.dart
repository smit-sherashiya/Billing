import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/database_lifecycle.dart';
import '../core/database/database_location.dart';
import '../core/security/password_hasher.dart';
import '../core/services/device_identity_service.dart';
import '../core/services/document_pdf_storage_service.dart';
import '../core/services/managed_file_storage_service.dart';
import '../features/authentication/data/drift_authentication_repository.dart';
import '../features/authentication/data/drift_password_recovery_repository.dart';
import '../features/authentication/data/http_password_recovery_service.dart';
import '../features/authentication/domain/authentication_repository.dart';
import '../features/authentication/domain/password_recovery_service.dart';
import '../features/backup/application/backup_controller.dart';
import '../features/backup/application/backup_operation_gate.dart';
import '../features/backup/application/backup_service.dart';
import '../features/backup/application/restore_controller.dart';
import '../features/backup/application/restore_service.dart';
import '../features/backup/data/local_backup_store.dart';
import '../features/backup/data/sqlite_snapshot_service.dart';
import '../features/backup/data/windows_backup_platform_service.dart';
import '../features/backup/domain/backup_platform_service.dart';
import '../features/bills/application/bill_application_service.dart';
import '../features/bills/application/bill_linked_update_hook.dart';
import '../features/bills/data/drift_bill_repository.dart';
import '../features/bills/data/local_bill_pdf_service.dart';
import '../features/bills/domain/bill_calculator.dart';
import '../features/bills/domain/bill_pdf_service.dart';
import '../features/bills/domain/bill_repository.dart';
import '../features/bills/domain/bill_validation_service.dart';
import '../features/broker_master/application/broker_list_controller.dart';
import '../features/broker_master/data/drift_broker_repository.dart';
import '../features/broker_master/domain/broker_duplicate_detector.dart';
import '../features/broker_master/domain/broker_repository.dart';
import '../features/broker_master/domain/broker_validation_service.dart';
import '../features/business_profile/data/drift_business_profile_repository.dart';
import '../features/business_profile/domain/business_profile_repository.dart';
import '../features/challans/application/challan_application_service.dart';
import '../features/challans/data/drift_challan_repository.dart';
import '../features/challans/data/local_challan_pdf_service.dart';
import '../features/challans/domain/challan_pdf_service.dart';
import '../features/challans/domain/challan_repository.dart';
import '../features/challans/domain/challan_validation_service.dart';
import '../features/licensing/data/drift_license_repository.dart';
import '../features/licensing/data/fake_license_service.dart';
import '../features/licensing/data/http_license_service.dart';
import '../features/licensing/data/license_client_configuration.dart';
import '../features/licensing/data/unconfigured_license_service.dart';
import '../features/licensing/domain/license_repository.dart';
import '../features/licensing/domain/license_service.dart';
import '../features/managed_assets/data/drift_managed_asset_repository.dart';
import '../features/managed_assets/domain/managed_asset_repository.dart';
import '../features/party_master/application/party_list_controller.dart';
import '../features/party_master/data/drift_party_repository.dart';
import '../features/party_master/domain/party_duplicate_detector.dart';
import '../features/party_master/domain/party_repository.dart';
import '../features/party_master/domain/party_validation_service.dart';
import '../features/quality_master/data/drift_quality_repository.dart';
import '../features/quality_master/domain/quality_duplicate_detector.dart';
import '../features/quality_master/domain/quality_repository.dart';
import '../features/quality_master/domain/quality_validation_service.dart';
import '../features/sales_register/application/sales_register_export_controller.dart';
import '../features/sales_register/application/sales_register_export_service.dart';
import '../features/sales_register/data/drift_sales_register_repository.dart';
import '../features/sales_register/data/local_sales_register_file_service.dart';
import '../features/sales_register/data/xlsx_sales_register_workbook_service.dart';
import '../features/sales_register/domain/sales_register_file_service.dart';
import '../features/sales_register/domain/sales_register_repository.dart';
import '../features/sales_register/domain/sales_register_validator.dart';
import '../features/sales_register/domain/sales_register_workbook_service.dart';
import '../features/settings/data/drift_pdf_folder_repository.dart';
import '../features/settings/data/drift_bill_copy_label_settings_repository.dart';
import '../features/settings/domain/bill_copy_label_settings_repository.dart';
import '../features/settings/domain/pdf_folder_repository.dart';
import '../features/startup/application/app_coordinator.dart';
import '../features/transactions/data/drift_document_transaction_repository.dart';
import '../features/transactions/domain/document_transaction_repository.dart';
import '../features/user_profile/data/drift_user_profile_repository.dart';
import '../features/user_profile/domain/user_profile_repository.dart';

final databaseLocationProvider = Provider<DatabaseLocationService>(
  (ref) => const DatabaseLocationService(),
);

final databaseLifecycleProvider = Provider<DatabaseLifecycle>((ref) {
  final lifecycle = DatabaseLifecycle(ref.watch(databaseLocationProvider));
  ref.onDispose(lifecycle.dispose);
  return lifecycle;
});

final databaseProvider = Provider<AppDatabase>(
  (ref) => ref.watch(databaseLifecycleProvider).database,
);

final passwordHasherProvider = Provider<PasswordHasher>(
  (ref) => Pbkdf2PasswordHasher(),
);

final deviceIdentityServiceProvider = Provider<DeviceIdentityService>(
  (ref) => WindowsDeviceIdentityService(),
);

final managedFileStorageServiceProvider = Provider<ManagedFileStorageService>(
  (ref) => LocalManagedFileStorageService(),
);

final backupPlatformServiceProvider = Provider<BackupPlatformService>(
  (ref) => Platform.isWindows
      ? const WindowsBackupPlatformService()
      : const NoopBackupPlatformService(),
);

final backupStoreProvider = Provider<LocalBackupStore>(
  (ref) => LocalBackupStore(),
);

final backupOperationGateProvider = Provider<BackupOperationGate>(
  (ref) => BackupOperationGate(),
);

final sqliteSnapshotServiceProvider = Provider<SqliteSnapshotService>(
  (ref) => SqliteSnapshotService(ref.watch(databaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    snapshotService: ref.watch(sqliteSnapshotServiceProvider),
    store: ref.watch(backupStoreProvider),
    gate: ref.watch(backupOperationGateProvider),
    platformService: ref.watch(backupPlatformServiceProvider),
  ),
);

final backupControllerProvider = ChangeNotifierProvider<BackupController>(
  (ref) => BackupController(ref.watch(backupServiceProvider)),
);

final restoreServiceProvider = Provider<RestoreService>(
  (ref) => RestoreService(
    authenticationRepository: ref.watch(authenticationRepositoryProvider),
    databaseLifecycle: ref.watch(databaseLifecycleProvider),
    backupService: ref.watch(backupServiceProvider),
    store: ref.watch(backupStoreProvider),
    gate: ref.watch(backupOperationGateProvider),
    platformService: ref.watch(backupPlatformServiceProvider),
  ),
);

final restoreControllerProvider = ChangeNotifierProvider<RestoreController>(
  (ref) => RestoreController(
    backupService: ref.watch(backupServiceProvider),
    restoreService: ref.watch(restoreServiceProvider),
  ),
);

LicenseService createLicenseService({required bool debugMode}) {
  if (debugMode) {
    return FakeLicenseService();
  }
  final service = HttpLicenseService.fromEnvironment();
  return service.isConfigured ? service : UnconfiguredLicenseService();
}

final licenseServiceProvider = Provider<LicenseService>(
  (ref) => createLicenseService(debugMode: kDebugMode),
);

final licenseRepositoryProvider = Provider<LicenseRepository>(
  (ref) => DriftLicenseRepository(ref.watch(databaseProvider)),
);

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => DriftAuthenticationRepository(
    ref.watch(databaseProvider),
    ref.watch(passwordHasherProvider),
  ),
);

final passwordRecoveryRepositoryProvider =
    Provider<DriftPasswordRecoveryRepository>(
      (ref) => DriftPasswordRecoveryRepository(ref.watch(databaseProvider)),
    );

final passwordRecoveryServiceProvider = Provider<PasswordRecoveryService>(
  (ref) => HttpPasswordRecoveryService(
    configuration: LicenseClientConfiguration.fromEnvironment(),
    licenseRepository: ref.watch(licenseRepositoryProvider),
    deviceIdentityService: ref.watch(deviceIdentityServiceProvider),
    recoveryRepository: ref.watch(passwordRecoveryRepositoryProvider),
    passwordHasher: ref.watch(passwordHasherProvider),
  ),
);

final businessProfileRepositoryProvider = Provider<BusinessProfileRepository>(
  (ref) => DriftBusinessProfileRepository(ref.watch(databaseProvider)),
);

final managedAssetRepositoryProvider = Provider<ManagedAssetRepository>(
  (ref) => DriftManagedAssetRepository(ref.watch(databaseProvider)),
);

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => DriftUserProfileRepository(ref.watch(databaseProvider)),
);

final partyValidationServiceProvider = Provider<PartyValidationService>(
  (ref) => PartyValidationService(),
);

final partyDuplicateDetectorProvider = Provider<PartyDuplicateDetector>(
  (ref) => const PartyDuplicateDetector(),
);

final partyRepositoryProvider = Provider<PartyRepository>(
  (ref) => DriftPartyRepository(
    ref.watch(databaseProvider),
    validationService: ref.watch(partyValidationServiceProvider),
  ),
);

final partyListControllerProvider = ChangeNotifierProvider<PartyListController>(
  (ref) => PartyListController(ref.watch(partyRepositoryProvider)),
);

final brokerValidationServiceProvider = Provider<BrokerValidationService>(
  (ref) => BrokerValidationService(),
);

final brokerDuplicateDetectorProvider = Provider<BrokerDuplicateDetector>(
  (ref) => const BrokerDuplicateDetector(),
);

final brokerRepositoryProvider = Provider<BrokerRepository>(
  (ref) => DriftBrokerRepository(
    ref.watch(databaseProvider),
    validationService: ref.watch(brokerValidationServiceProvider),
  ),
);

final brokerListControllerProvider =
    ChangeNotifierProvider<BrokerListController>(
      (ref) => BrokerListController(ref.watch(brokerRepositoryProvider)),
    );

final qualityValidationServiceProvider = Provider<QualityValidationService>(
  (ref) => QualityValidationService(),
);

final qualityDuplicateDetectorProvider = Provider<QualityDuplicateDetector>(
  (ref) => const QualityDuplicateDetector(),
);

final qualityRepositoryProvider = Provider<QualityRepository>(
  (ref) => DriftQualityRepository(
    ref.watch(databaseProvider),
    validationService: ref.watch(qualityValidationServiceProvider),
  ),
);

final challanValidationServiceProvider = Provider<ChallanValidationService>(
  (ref) => ChallanValidationService(),
);

final challanRepositoryProvider = Provider<ChallanRepository>(
  (ref) => DriftChallanRepository(
    ref.watch(databaseProvider),
    validationService: ref.watch(challanValidationServiceProvider),
  ),
);

final pdfFolderRepositoryProvider = Provider<PdfFolderRepository>(
  (ref) => DriftPdfFolderRepository(ref.watch(databaseProvider)),
);

final billCopyLabelSettingsRepositoryProvider =
    Provider<BillCopyLabelSettingsRepository>(
      (ref) =>
          DriftBillCopyLabelSettingsRepository(ref.watch(databaseProvider)),
    );

final documentPdfStorageServiceProvider = Provider<DocumentPdfStorageService>(
  (ref) => DocumentPdfStorageService(ref.watch(pdfFolderRepositoryProvider)),
);

final challanPdfServiceProvider = Provider<ChallanPdfService>(
  (ref) => LocalChallanPdfService(
    storageService: ref.watch(documentPdfStorageServiceProvider),
    assetLoader: ref.watch(managedAssetRepositoryProvider).getBytes,
  ),
);

final challanPrintServiceProvider = Provider<ChallanPrintService>(
  (ref) => PrintingChallanPrintService(),
);

final billCalculatorProvider = Provider<BillCalculator>(
  (ref) => const BillCalculator(),
);

final billValidationServiceProvider = Provider<BillValidationService>(
  (ref) => const BillValidationService(),
);

final billRepositoryProvider = Provider<BillRepository>(
  (ref) => DriftBillRepository(
    ref.watch(databaseProvider),
    calculator: ref.watch(billCalculatorProvider),
    validationService: ref.watch(billValidationServiceProvider),
  ),
);

final billPdfServiceProvider = Provider<BillPdfService>(
  (ref) => LocalBillPdfService(
    storageService: ref.watch(documentPdfStorageServiceProvider),
    assetLoader: ref.watch(managedAssetRepositoryProvider).getBytes,
    copyLabelsEnabledLoader: ref
        .watch(billCopyLabelSettingsRepositoryProvider)
        .areCopyLabelsEnabled,
  ),
);

final billPrintServiceProvider = Provider<BillPrintService>(
  (ref) => PrintingBillPrintService(),
);

final billApplicationServiceProvider = Provider<BillApplicationService>(
  (ref) => BillApplicationService(
    repository: ref.watch(billRepositoryProvider),
    pdfService: ref.watch(billPdfServiceProvider),
    cancelLinkedTransaction: (challanId, {reason}) async {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .cancel(challanId, reason: reason);
      return LinkedCancellationOutcome(
        pdfError: outcome.pdfError,
        linkedBillPdfError: outcome.linkedBillPdfError,
      );
    },
  ),
);

final linkedBillUpdateHookProvider = Provider<BillLinkedUpdateHook>(
  (ref) => BillLinkedUpdateHook(
    repository: ref.watch(billRepositoryProvider),
    pdfService: ref.watch(billPdfServiceProvider),
  ),
);

final documentTransactionRepositoryProvider =
    Provider<DocumentTransactionRepository>(
      (ref) => DriftDocumentTransactionRepository(
        ref.watch(challanRepositoryProvider),
        ref.watch(billRepositoryProvider),
      ),
    );

final salesRegisterRepositoryProvider = Provider<SalesRegisterRepository>(
  (ref) => DriftSalesRegisterRepository(ref.watch(databaseProvider)),
);

final salesRegisterValidatorProvider = Provider<SalesRegisterValidator>(
  (ref) => const SalesRegisterValidator(),
);

final salesRegisterWorkbookServiceProvider =
    Provider<SalesRegisterWorkbookService>(
      (ref) => const XlsxSalesRegisterWorkbookService(),
    );

final salesRegisterFileServiceProvider = Provider<SalesRegisterFileService>(
  (ref) => const LocalSalesRegisterFileService(),
);

final salesRegisterExportServiceProvider = Provider<SalesRegisterExportService>(
  (ref) => SalesRegisterExportService(
    repository: ref.watch(salesRegisterRepositoryProvider),
    validator: ref.watch(salesRegisterValidatorProvider),
    workbookService: ref.watch(salesRegisterWorkbookServiceProvider),
    fileService: ref.watch(salesRegisterFileServiceProvider),
  ),
  dependencies: [
    salesRegisterRepositoryProvider,
    salesRegisterValidatorProvider,
    salesRegisterWorkbookServiceProvider,
    salesRegisterFileServiceProvider,
  ],
);

final salesRegisterExportControllerProvider =
    ChangeNotifierProvider.autoDispose<SalesRegisterExportController>(
      (ref) => SalesRegisterExportController(
        repository: ref.watch(salesRegisterRepositoryProvider),
        exportService: ref.watch(salesRegisterExportServiceProvider),
      ),
      dependencies: [
        salesRegisterRepositoryProvider,
        salesRegisterExportServiceProvider,
      ],
    );

final challanApplicationServiceProvider = Provider<ChallanApplicationService>(
  (ref) => ChallanApplicationService(
    repository: ref.watch(challanRepositoryProvider),
    pdfService: ref.watch(challanPdfServiceProvider),
    linkedBillUpdateHook: ref.watch(linkedBillUpdateHookProvider),
  ),
);

final appCoordinatorProvider = ChangeNotifierProvider<AppCoordinator>((ref) {
  return AppCoordinator(
    licenseService: ref.watch(licenseServiceProvider),
    licenseRepository: ref.watch(licenseRepositoryProvider),
    deviceIdentityService: ref.watch(deviceIdentityServiceProvider),
    authenticationRepository: ref.watch(authenticationRepositoryProvider),
    businessProfileRepository: ref.watch(businessProfileRepositoryProvider),
    userProfileRepository: ref.watch(userProfileRepositoryProvider),
    managedAssetRepository: ref.watch(managedAssetRepositoryProvider),
    onAuthenticated: () =>
        ref.read(backupControllerProvider).runAutomaticIfEligible(),
  );
});
