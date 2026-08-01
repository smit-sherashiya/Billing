import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../core/validation/text_normalization.dart';
import '../domain/broker.dart';
import '../domain/broker_repository.dart';
import '../domain/broker_validation_service.dart';

class DriftBrokerRepository implements BrokerRepository {
  DriftBrokerRepository(
    this._database, {
    DateTime Function()? clock,
    BrokerValidationService? validationService,
  }) : _clock = clock ?? DateTime.now,
       _validationService = validationService ?? BrokerValidationService();

  final AppDatabase _database;
  final DateTime Function() _clock;
  final BrokerValidationService _validationService;

  @override
  Future<Broker> add(BrokerDetails raw) async {
    final details = _validated(raw);
    final now = _clock().toUtc();
    late int id;
    await _database.transaction(() async {
      id = await _database
          .into(_database.brokers)
          .insert(_companion(details, createdAt: now, updatedAt: now));
      await _audit('broker_created', id, now);
    });
    return (await getById(id))!;
  }

  @override
  Future<Broker?> getById(int id) async {
    final row = await (_database.select(
      _database.brokers,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<Broker>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final statement = _database.select(_database.brokers);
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
            row.normalizedContactName.contains(key) |
            row.mobileNumber.contains(key) |
            row.alternateMobileNumber.contains(key),
      );
    }
    statement.orderBy([(row) => OrderingTerm.asc(row.normalizedName)]);
    return (await statement.get()).map(_map).toList(growable: false);
  }

  @override
  Future<List<Broker>> listAllForDuplicateCheck() =>
      list(status: ActiveStatusFilter.all);

  @override
  Future<void> setActive(int id, bool isActive) async {
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final changed =
          await (_database.update(
            _database.brokers,
          )..where((row) => row.id.equals(id))).write(
            BrokersCompanion(isActive: Value(isActive), updatedAt: Value(now)),
          );
      if (changed != 1) {
        throw StateError('Broker $id was not found.');
      }
      await _audit(
        isActive ? 'broker_activated' : 'broker_deactivated',
        id,
        now,
      );
    });
  }

  @override
  Future<Broker> update(int id, BrokerDetails raw) async {
    final details = _validated(raw);
    final existing = await getById(id);
    if (existing == null) {
      throw StateError('Broker $id was not found.');
    }
    final now = _clock().toUtc();
    await _database.transaction(() async {
      await (_database.update(
        _database.brokers,
      )..where((row) => row.id.equals(id))).write(
        _companion(
          details,
          createdAt: existing.createdAt,
          updatedAt: now,
          isActive: existing.isActive,
        ),
      );
      await _audit('broker_updated', id, now);
    });
    return (await getById(id))!;
  }

  BrokerDetails _validated(BrokerDetails raw) {
    final normalized = raw.normalized();
    final errors = _validationService.validate(normalized);
    if (errors.isNotEmpty) {
      throw BrokerValidationException(errors);
    }
    return normalized;
  }

  BrokersCompanion _companion(
    BrokerDetails details, {
    required DateTime createdAt,
    required DateTime updatedAt,
    bool isActive = true,
  }) {
    return BrokersCompanion(
      brokerName: Value(details.brokerName),
      normalizedName: Value(
        TextNormalization.normalizedName(details.brokerName),
      ),
      contactPersonName: Value(details.contactPersonName),
      normalizedContactName: Value(
        details.contactPersonName == null
            ? null
            : TextNormalization.normalizedName(details.contactPersonName!),
      ),
      mobileNumber: Value(details.mobileNumber),
      alternateMobileNumber: Value(details.alternateMobileNumber),
      email: Value(details.email),
      addressLine1: Value(details.addressLine1),
      addressLine2: Value(details.addressLine2),
      city: Value(details.city),
      state: Value(details.state),
      pinCode: Value(details.pinCode),
      notes: Value(details.notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  Broker _map(BrokerRow row) {
    return Broker(
      id: row.id,
      details: BrokerDetails(
        brokerName: row.brokerName,
        contactPersonName: row.contactPersonName,
        mobileNumber: row.mobileNumber,
        alternateMobileNumber: row.alternateMobileNumber,
        email: row.email,
        addressLine1: row.addressLine1,
        addressLine2: row.addressLine2,
        city: row.city,
        state: row.state,
        pinCode: row.pinCode,
        notes: row.notes,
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
            redactedDetails: Value('broker_id:$id'),
            occurredAt: occurredAt,
          ),
        );
  }
}

class BrokerValidationException implements Exception {
  const BrokerValidationException(this.errors);

  final Map<String, String> errors;
}
