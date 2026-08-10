import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/settings/data/drift_bill_copy_label_settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Bill copy labels default on and persist without a schema change',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftBillCopyLabelSettingsRepository(database);

      expect(await repository.areCopyLabelsEnabled(), isTrue);

      await repository.setCopyLabelsEnabled(false);
      expect(await repository.areCopyLabelsEnabled(), isFalse);

      await repository.setCopyLabelsEnabled(true);
      expect(await repository.areCopyLabelsEnabled(), isTrue);

      final settings = await database.select(database.appSettings).get();
      expect(settings, hasLength(1));
      expect(
        settings.single.settingKey,
        DriftBillCopyLabelSettingsRepository.settingKey,
      );
    },
  );
}
