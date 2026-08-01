import 'dart:io';

import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/database/database_lifecycle.dart';
import 'package:dreamt_billing/core/database/database_location.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_repository.dart';
import 'package:dreamt_billing/features/backup/application/backup_controller.dart';
import 'package:dreamt_billing/features/backup/application/backup_operation_gate.dart';
import 'package:dreamt_billing/features/backup/application/backup_service.dart';
import 'package:dreamt_billing/features/backup/application/restore_controller.dart';
import 'package:dreamt_billing/features/backup/application/restore_service.dart';
import 'package:dreamt_billing/features/backup/data/local_backup_store.dart';
import 'package:dreamt_billing/features/backup/data/sqlite_snapshot_service.dart';
import 'package:dreamt_billing/features/backup/domain/backup_models.dart';
import 'package:dreamt_billing/features/backup/domain/backup_platform_service.dart';
import 'package:dreamt_billing/features/backup/presentation/local_backup_status_bar.dart';
import 'package:dreamt_billing/features/backup/presentation/restore_data_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('Home backup status shows protected, running and failed states', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_UiHarness.create))!;
    addTearDown(harness.dispose);

    await _pumpStatus(tester, harness.controller(BackupUiStatus.idle));
    expect(find.text('Data protected'), findsOneWidget);
    expect(find.text('Backup Now'), findsOneWidget);

    await _pumpStatus(tester, harness.controller(BackupUiStatus.running));
    expect(find.text('Backing up application data...'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await _pumpStatus(tester, harness.controller(BackupUiStatus.failure));
    expect(find.text('Backup could not be completed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('successful status never exposes backup location or filename', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_UiHarness.create))!;
    addTearDown(harness.dispose);
    final controller = harness.controller(BackupUiStatus.success)
      ..lastSuccessfulBackupUtc = DateTime.utc(2026, 7, 31, 13)
      ..message =
          'The new backup is safe, but older backups could not be pruned.';

    await _pumpStatus(tester, controller);

    expect(find.text('Backup completed'), findsOneWidget);
    expect(
      find.textContaining('older backups could not be pruned'),
      findsOneWidget,
    );
    expect(find.textContaining('.dbbackup'), findsNothing);
    expect(find.textContaining(harness.root.path), findsNothing);
    expect(find.text('Open Backup Folder'), findsNothing);
    expect(find.text('Change Backup Location'), findsNothing);
  });

  testWidgets('backup status reflows without overflow at narrow width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(540, 190);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = (await tester.runAsync(_UiHarness.create))!;
    addTearDown(harness.dispose);

    await _pumpStatus(tester, harness.controller(BackupUiStatus.idle));

    expect(find.text('Data protected'), findsOneWidget);
    expect(find.text('Backup Now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Restore Data requires password then explicit replacement confirmation',
    (tester) async {
      final harness = (await tester.runAsync(
        () => _UiHarness.create(withBackup: true),
      ))!;
      addTearDown(harness.dispose);
      await tester.runAsync(harness.restoreController.load);
      await harness.pumpRestore(tester);

      expect(find.text('Restore Data'), findsWidgets);
      expect(find.textContaining('Manual'), findsOneWidget);
      expect(find.textContaining('Validated'), findsOneWidget);
      expect(find.textContaining('.dbbackup'), findsNothing);
      expect(find.textContaining(harness.root.path), findsNothing);
      for (final forbidden in [
        'Open Backup Folder',
        'Change Backup Location',
        'Delete Backup',
        'Export Backup',
        'Share Backup',
      ]) {
        expect(find.text(forbidden), findsNothing);
      }

      await tester.tap(find.byIcon(Icons.radio_button_unchecked).first);
      await tester.pump();
      await tester.tap(find.text('Restore Selected'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm current password'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'current-password',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Replace current application data?'), findsOneWidget);
      expect(find.text('Restore Data'), findsWidgets);
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(harness.lifecycle.isClosed, isFalse);
    },
  );

  testWidgets('Restore Data screen remains readable at narrow desktop width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = (await tester.runAsync(
      () => _UiHarness.create(withBackup: true),
    ))!;
    addTearDown(harness.dispose);
    await tester.runAsync(harness.restoreController.load);

    await harness.pumpRestore(tester);

    expect(find.text('Restore Selected'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpStatus(
  WidgetTester tester,
  BackupController controller,
) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [backupControllerProvider.overrideWith((ref) => controller)],
      child: const MaterialApp(home: Scaffold(body: LocalBackupStatusBar())),
    ),
  );
  await tester.pump();
}

class _UiHarness {
  _UiHarness._({
    required this.root,
    required this.database,
    required this.lifecycle,
    required this.backupService,
    required this.restoreController,
  });

  final Directory root;
  final AppDatabase database;
  final DatabaseLifecycle lifecycle;
  final BackupService backupService;
  final RestoreController restoreController;

  static Future<_UiHarness> create({bool withBackup = false}) async {
    final root = await Directory.systemTemp.createTemp('dreamt_backup_ui_');
    final support = Directory(p.join(root.path, 'support'));
    final location = DatabaseLocationService(
      supportDirectory: () async => support,
    );
    final database = AppDatabase(
      NativeDatabase(await location.getDatabaseFile()),
    );
    await database.customSelect('SELECT 1').get();
    final lifecycle = DatabaseLifecycle(location, database: database);
    final store = LocalBackupStore(
      location: BackupStoreLocation(
        rootDirectory: () async => Directory(p.join(root.path, 'private')),
      ),
    );
    final gate = BackupOperationGate();
    final backupService = BackupService(
      snapshotService: SqliteSnapshotService(database),
      store: store,
      gate: gate,
      platformService: const NoopBackupPlatformService(),
      clock: () => DateTime.utc(2026, 7, 31, 13),
    );
    if (withBackup) {
      await backupService.create(BackupType.manual);
    }
    final restoreService = RestoreService(
      authenticationRepository: const _UiAuthenticationRepository(),
      databaseLifecycle: lifecycle,
      backupService: backupService,
      store: store,
      gate: gate,
      platformService: const NoopBackupPlatformService(),
    );
    return _UiHarness._(
      root: root,
      database: database,
      lifecycle: lifecycle,
      backupService: backupService,
      restoreController: RestoreController(
        backupService: backupService,
        restoreService: restoreService,
      ),
    );
  }

  BackupController controller(BackupUiStatus status) {
    final controller = BackupController(backupService)
      ..status = status
      ..lastSuccessfulBackupUtc = DateTime.utc(2026, 7, 31, 13);
    return controller;
  }

  Future<void> pumpRestore(WidgetTester tester) async {
    final coordinator = testCoordinator()
      ..currentUser = const AuthenticatedUser(id: 1, username: 'owner');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          restoreControllerProvider.overrideWith((ref) => restoreController),
        ],
        child: const MaterialApp(home: RestoreDataScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    await lifecycle.dispose();
    if (await root.exists()) await root.delete(recursive: true);
  }
}

class _UiAuthenticationRepository implements AuthenticationRepository {
  const _UiAuthenticationRepository();

  @override
  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) async => password == 'current-password';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
