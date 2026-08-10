import '../../../core/database/app_database.dart';
import '../domain/bill_copy_label_settings_repository.dart';

class DriftBillCopyLabelSettingsRepository
    implements BillCopyLabelSettingsRepository {
  DriftBillCopyLabelSettingsRepository(this._database);

  static const settingKey = 'bill_copy_labels_enabled';

  final AppDatabase _database;

  @override
  Future<bool> areCopyLabelsEnabled() async {
    final setting = await (_database.select(
      _database.appSettings,
    )..where((row) => row.settingKey.equals(settingKey))).getSingleOrNull();
    return setting?.settingValue.trim().toLowerCase() != 'false';
  }

  @override
  Future<void> setCopyLabelsEnabled(bool enabled) async {
    await _database
        .into(_database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            settingKey: settingKey,
            settingValue: enabled.toString(),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
}
