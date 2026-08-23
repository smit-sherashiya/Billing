import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../core/validation/text_normalization.dart';
import '../domain/quality.dart';
import '../domain/quality_repository.dart';
import '../domain/quality_validation_service.dart';

class DriftQualityRepository implements QualityRepository {
  DriftQualityRepository(
    this._database, {
    DateTime Function()? clock,
    QualityValidationService? validationService,
  }) : _clock = clock ?? DateTime.now,
       _validationService = validationService ?? QualityValidationService();

  final AppDatabase _database;
  final DateTime Function() _clock;
  final QualityValidationService _validationService;

  @override
  Future<void> ensureDefaultSeeded() => _database.ensureDefaultQualitySeeded();

  @override
  Future<Quality> add(QualityDetails raw) async {
    final details = _validated(raw);
    final now = _clock().toUtc();
    late int id;
    await _database.transaction(() async {
      id = await _database
          .into(_database.qualities)
          .insert(_companion(details, createdAt: now, updatedAt: now));
      await _audit('quality_created', id, now);
    });
    return (await getById(id))!;
  }

  @override
  Future<Quality?> getById(int id) async {
    final row = await (_database.select(
      _database.qualities,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<Quality>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final statement = _database.select(_database.qualities);
    if (status == ActiveStatusFilter.active) {
      statement.where((row) => row.isActive.equals(true));
    } else if (status == ActiveStatusFilter.inactive) {
      statement.where((row) => row.isActive.equals(false));
    }
    final key = TextNormalization.searchKey(query);
    if (key.isNotEmpty) {
      statement.where(
        (row) =>
            row.normalizedName.contains(key) |
            row.hsnSac.lower().contains(key) |
            row.unit.lower().contains(key),
      );
    }
    statement.orderBy([(row) => OrderingTerm.asc(row.normalizedName)]);
    return (await statement.get()).map(_map).toList(growable: false);
  }

  @override
  Future<void> setActive(int id, bool isActive) async {
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.qualities,
      )..where((row) => row.id.equals(id))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Quality $id was not found.');
      }
      if (!isActive && existing.isActive) {
        final activeCount = _database.qualities.id.count(
          filter: _database.qualities.isActive.equals(true),
        );
        final count =
            await (_database.selectOnly(_database.qualities)
                  ..addColumns([activeCount]))
                .map((row) => row.read(activeCount)!)
                .getSingle();
        if (count <= 1) {
          throw const LastActiveQualityException();
        }
      }
      final changed =
          await (_database.update(
            _database.qualities,
          )..where((row) => row.id.equals(id))).write(
            QualitiesCompanion(
              isActive: Value(isActive),
              updatedAt: Value(now),
            ),
          );
      if (changed != 1) {
        throw StateError('Quality $id was not found.');
      }
      await _audit(
        isActive ? 'quality_activated' : 'quality_deactivated',
        id,
        now,
      );
    });
  }

  @override
  Future<Quality> update(int id, QualityDetails raw) async {
    final details = _validated(raw);
    final existing = await getById(id);
    if (existing == null) {
      throw StateError('Quality $id was not found.');
    }
    final now = _clock().toUtc();
    await _database.transaction(() async {
      await (_database.update(
        _database.qualities,
      )..where((row) => row.id.equals(id))).write(
        _companion(
          details,
          createdAt: existing.createdAt,
          updatedAt: now,
          isActive: existing.isActive,
        ),
      );
      await _audit('quality_updated', id, now);
    });
    return (await getById(id))!;
  }

  QualityDetails _validated(QualityDetails raw) {
    final normalized = raw.normalized();
    final errors = _validationService.validate(normalized);
    if (errors.isNotEmpty) {
      throw QualityValidationException(errors);
    }
    return normalized;
  }

  QualitiesCompanion _companion(
    QualityDetails details, {
    required DateTime createdAt,
    required DateTime updatedAt,
    bool isActive = true,
  }) {
    return QualitiesCompanion(
      qualityName: Value(details.qualityName),
      normalizedName: Value(
        TextNormalization.normalizedName(details.qualityName),
      ),
      hsnSac: Value(details.hsnSac),
      unit: Value(details.unit),
      gstRateBasisPoints: Value(details.gstRateBasisPoints),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  Quality _map(QualityRow row) {
    return Quality(
      id: row.id,
      details: QualityDetails(
        qualityName: row.qualityName,
        hsnSac: row.hsnSac,
        unit: row.unit,
        gstRateBasisPoints: row.gstRateBasisPoints,
      ),
      isActive: row.isActive,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Future<void> _audit(String event, int id, DateTime occurredAt) {
    return _database
        .into(_database.auditEvents)
        .insert(
          AuditEventsCompanion.insert(
            eventType: event,
            redactedDetails: Value('quality_id:$id'),
            occurredAt: occurredAt,
          ),
        );
  }
}
