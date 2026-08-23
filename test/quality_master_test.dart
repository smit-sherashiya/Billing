import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/models/active_status_filter.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/quality_master/domain/quality.dart';
import 'package:dreamt_billing/features/quality_master/domain/quality_duplicate_detector.dart';
import 'package:dreamt_billing/features/quality_master/domain/quality_repository.dart';
import 'package:dreamt_billing/features/quality_master/domain/quality_validation_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftQualityRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftQualityRepository(
      database,
      clock: () => DateTime.utc(2026, 8, 1),
    );
  });

  tearDown(() => database.close());

  test(
    'default quality is seeded once and not recreated after editing',
    () async {
      await repository.ensureDefaultSeeded();
      final initial = await repository.list(status: ActiveStatusFilter.all);
      expect(initial, hasLength(1));
      expect(initial.single.details.qualityName, 'MOSS MELO JEQARD BORDAR');
      expect(initial.single.details.hsnSac, '5407');
      expect(initial.single.details.unit, 'MTR');
      expect(initial.single.details.gstRateBasisPoints, 500);

      await repository.update(
        initial.single.id,
        const QualityDetails(
          qualityName: 'Edited Default Quality',
          hsnSac: '5407',
          unit: 'MTR',
          gstRateBasisPoints: 500,
        ),
      );
      await repository.ensureDefaultSeeded();

      final after = await repository.list(status: ActiveStatusFilter.all);
      expect(after, hasLength(1));
      expect(after.single.details.qualityName, 'Edited Default Quality');
    },
  );

  test('add edit activate deactivate and search quality', () async {
    await repository.ensureDefaultSeeded();
    final added = await repository.add(
      const QualityDetails(
        qualityName: 'Cotton Jacquard',
        hsnSac: '5208',
        unit: 'MTR',
        gstRateBasisPoints: 500,
      ),
    );
    expect((await repository.list(query: 'cotton')).single.id, added.id);

    expect(
      () => repository.update(
        added.id,
        const QualityDetails(
          qualityName: 'Cotton Jacquard Premium',
          hsnSac: '5208',
          unit: 'MTR',
          gstRateBasisPoints: 1200,
        ),
      ),
      throwsA(
        isA<QualityValidationException>().having(
          (error) => error.errors,
          'errors',
          contains('gstRate'),
        ),
      ),
    );
    expect(
      (await repository.getById(added.id))!.details.gstRateBasisPoints,
      500,
    );

    await repository.setActive(added.id, false);
    expect(
      (await repository.list(
        status: ActiveStatusFilter.inactive,
      )).any((quality) => quality.id == added.id),
      isTrue,
    );
    await repository.setActive(added.id, true);
    expect((await repository.getById(added.id))!.isActive, isTrue);
  });

  test(
    'last active Quality cannot be deactivated and no write is made',
    () async {
      await repository.ensureDefaultSeeded();
      final only = (await repository.list()).single;
      final auditBefore = await database.select(database.auditEvents).get();

      await expectLater(
        repository.setActive(only.id, false),
        throwsA(isA<LastActiveQualityException>()),
      );

      final unchanged = (await repository.getById(only.id))!;
      expect(unchanged.isActive, isTrue);
      expect(unchanged.updatedAt, only.updatedAt);
      expect(await database.select(database.auditEvents).get(), auditBefore);
    },
  );

  test(
    'deactivation remains allowed when another active Quality exists',
    () async {
      await repository.ensureDefaultSeeded();
      final additional = await repository.add(
        const QualityDetails(
          qualityName: 'Second Active Quality',
          hsnSac: '5407',
          unit: 'MTR',
          gstRateBasisPoints: 500,
        ),
      );

      await repository.setActive(additional.id, false);

      expect((await repository.getById(additional.id))!.isActive, isFalse);
      expect(await repository.list(), hasLength(1));
    },
  );

  test('duplicate quality warning is testable outside UI', () async {
    final existing = await repository.add(
      const QualityDetails(
        qualityName: 'Cotton Jacquard',
        hsnSac: '5208',
        unit: 'MTR',
        gstRateBasisPoints: 500,
      ),
    );
    final duplicates = const QualityDuplicateDetector().probableDuplicates(
      const QualityDetails(
        qualityName: 'Cotton Jacquard',
        hsnSac: '5208',
        unit: 'MTR',
        gstRateBasisPoints: 500,
      ),
      [existing],
    );
    expect(duplicates.single.id, existing.id);
  });

  test('Quality schema has no selling rate field', () async {
    final columns = await database
        .customSelect('PRAGMA table_info(qualities)')
        .get();
    final names = columns.map((row) => row.read<String>('name')).toSet();
    expect(names, isNot(contains('selling_rate')));
    expect(names, isNot(contains('rate')));
  });
}
