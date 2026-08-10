import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/models/active_status_filter.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';

void main() {
  late AppDatabase database;
  late DriftBrokerRepository repository;
  late DateTime now;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 7, 30);
    repository = DriftBrokerRepository(database, clock: () => now);
  });

  tearDown(() => database.close());

  test('add and view broker', () async {
    final added = await repository.add(validBroker());
    final viewed = await repository.getById(added.id);
    expect(viewed?.details.brokerName, 'Mehta Brokerage');
    expect(viewed?.isActive, isTrue);
  });

  test('repository rejects a normal broker without mobile', () async {
    await expectLater(
      repository.add(validBroker(mobileNumber: null)),
      throwsA(
        isA<BrokerValidationException>().having(
          (error) => error.errors['mobileNumber'],
          'mobile error',
          'Mobile number is required.',
        ),
      ),
    );
  });

  test('edit broker preserves stable ID', () async {
    final added = await repository.add(validBroker());
    now = now.add(const Duration(minutes: 30));
    final edited = await repository.update(
      added.id,
      validBroker(brokerName: 'Mehta Brokerage Services'),
    );
    expect(edited.id, added.id);
    expect(edited.createdAt, added.createdAt);
    expect(edited.updatedAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
  });

  test('activate and deactivate broker without deletion', () async {
    final added = await repository.add(validBroker());
    await repository.setActive(added.id, false);
    expect(await repository.list(status: ActiveStatusFilter.active), isEmpty);
    expect(
      await repository.list(status: ActiveStatusFilter.inactive),
      hasLength(1),
    );
    await repository.setActive(added.id, true);
    expect((await repository.getById(added.id))?.isActive, isTrue);
  });

  test('searches broker by name and mobile', () async {
    await repository.add(validBroker());
    expect(await repository.list(query: 'mehta'), hasLength(1));
    expect(await repository.list(query: '9876543210'), hasLength(1));
    expect(await repository.list(query: 'missing'), isEmpty);
  });

  test('all filter returns active and inactive brokers', () async {
    final first = await repository.add(validBroker());
    await repository.add(
      validBroker(brokerName: 'Second Broker', mobileNumber: '9000000000'),
    );
    await repository.setActive(first.id, false);
    expect(await repository.list(status: ActiveStatusFilter.all), hasLength(2));
  });
}
