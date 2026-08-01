import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/models/active_status_filter.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';

void main() {
  late AppDatabase database;
  late DriftPartyRepository repository;
  late DateTime now;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 7, 30);
    repository = DriftPartyRepository(database, clock: () => now);
  });

  tearDown(() => database.close());

  test('add and view party', () async {
    final added = await repository.add(validParty());
    final viewed = await repository.getById(added.id);
    expect(added.id, greaterThan(0));
    expect(viewed?.details.partyName, 'Aarav Textiles');
    expect(viewed?.isActive, isTrue);
  });

  test('edit party preserves ID and created timestamp', () async {
    final added = await repository.add(validParty());
    now = now.add(const Duration(hours: 1));
    final edited = await repository.update(
      added.id,
      validParty(partyName: 'Aarav Textiles Private Limited'),
    );
    expect(edited.id, added.id);
    expect(edited.createdAt, added.createdAt);
    expect(edited.updatedAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    expect(edited.details.partyName, contains('Private Limited'));
  });

  test('activate and deactivate without deleting party', () async {
    final added = await repository.add(validParty());
    await repository.setActive(added.id, false);
    expect(await repository.list(status: ActiveStatusFilter.active), isEmpty);
    expect(
      await repository.list(status: ActiveStatusFilter.inactive),
      hasLength(1),
    );
    await repository.setActive(added.id, true);
    expect((await repository.getById(added.id))?.isActive, isTrue);
  });

  test('searches by name and GSTIN', () async {
    await repository.add(validParty());
    expect(await repository.list(query: 'aarav'), hasLength(1));
    expect(await repository.list(query: '24ABCDE1234F1Z5'), hasLength(1));
    expect(await repository.list(query: 'missing'), isEmpty);
  });

  test('active-status filtering includes all when requested', () async {
    final first = await repository.add(validParty());
    await repository.add(
      validParty(
        partyName: 'Second Textiles',
        mobileNumber: '9000000000',
        gstin: '24FGHIJ5678K1Z5',
        pan: 'FGHIJ5678K',
      ),
    );
    await repository.setActive(first.id, false);
    expect(await repository.list(status: ActiveStatusFilter.all), hasLength(2));
  });
}
