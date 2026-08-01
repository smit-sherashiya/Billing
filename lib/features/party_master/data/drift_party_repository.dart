import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../core/validation/text_normalization.dart';
import '../domain/party.dart';
import '../domain/party_repository.dart';
import '../domain/party_validation_service.dart';

class DriftPartyRepository implements PartyRepository {
  DriftPartyRepository(
    this._database, {
    DateTime Function()? clock,
    PartyValidationService? validationService,
  }) : _clock = clock ?? DateTime.now,
       _validationService = validationService ?? PartyValidationService();

  final AppDatabase _database;
  final DateTime Function() _clock;
  final PartyValidationService _validationService;

  @override
  Future<Party> add(PartyDetails raw) async {
    final details = _validated(raw);
    final now = _clock().toUtc();
    late int id;
    await _database.transaction(() async {
      id = await _database
          .into(_database.parties)
          .insert(_companion(details, createdAt: now, updatedAt: now));
      await _audit('party_created', id, now);
    });
    return (await getById(id))!;
  }

  @override
  Future<Party?> getById(int id) async {
    final row = await (_database.select(
      _database.parties,
    )..where((item) => item.id.equals(id))).getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<Party>> list({
    String query = '',
    ActiveStatusFilter status = ActiveStatusFilter.active,
  }) async {
    final statement = _database.select(_database.parties);
    switch (status) {
      case ActiveStatusFilter.active:
        statement.where((row) => row.isActive.equals(true));
      case ActiveStatusFilter.inactive:
        statement.where((row) => row.isActive.equals(false));
      case ActiveStatusFilter.all:
        break;
    }
    final key = TextNormalization.searchKey(query);
    if (key.isNotEmpty) {
      statement.where(
        (row) =>
            row.normalizedName.contains(key) |
            row.normalizedContactName.contains(key) |
            row.mobileNumber.contains(key) |
            row.alternateMobileNumber.contains(key) |
            row.gstin.lower().contains(key) |
            row.pan.lower().contains(key),
      );
    }
    statement.orderBy([(row) => OrderingTerm.asc(row.normalizedName)]);
    return (await statement.get()).map(_map).toList(growable: false);
  }

  @override
  Future<List<Party>> listAllForDuplicateCheck() =>
      list(status: ActiveStatusFilter.all);

  @override
  Future<void> setActive(int id, bool isActive) async {
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final changed =
          await (_database.update(
            _database.parties,
          )..where((row) => row.id.equals(id))).write(
            PartiesCompanion(isActive: Value(isActive), updatedAt: Value(now)),
          );
      if (changed != 1) {
        throw StateError('Party $id was not found.');
      }
      await _audit(isActive ? 'party_activated' : 'party_deactivated', id, now);
    });
  }

  @override
  Future<Party> update(int id, PartyDetails raw) async {
    final details = _validated(raw);
    final existing = await getById(id);
    if (existing == null) {
      throw StateError('Party $id was not found.');
    }
    final now = _clock().toUtc();
    await _database.transaction(() async {
      await (_database.update(
        _database.parties,
      )..where((row) => row.id.equals(id))).write(
        _companion(
          details,
          createdAt: existing.createdAt,
          updatedAt: now,
          isActive: existing.isActive,
        ),
      );
      await _audit('party_updated', id, now);
    });
    return (await getById(id))!;
  }

  PartyDetails _validated(PartyDetails raw) {
    final normalized = raw.normalized();
    final errors = _validationService.validate(normalized);
    if (errors.isNotEmpty) {
      throw PartyValidationException(errors);
    }
    return normalized;
  }

  PartiesCompanion _companion(
    PartyDetails details, {
    required DateTime createdAt,
    required DateTime updatedAt,
    bool isActive = true,
  }) {
    return PartiesCompanion(
      partyName: Value(details.partyName),
      normalizedName: Value(
        TextNormalization.normalizedName(details.partyName),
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
      billingAddressLine1: Value(details.billingAddressLine1),
      billingAddressLine2: Value(details.billingAddressLine2),
      billingCity: Value(details.billingCity),
      billingState: Value(details.billingState),
      billingStateCode: Value(details.billingStateCode),
      billingPinCode: Value(details.billingPinCode),
      shippingSameAsBilling: Value(details.shippingSameAsBilling),
      shippingAddressLine1: Value(details.shippingAddressLine1),
      shippingAddressLine2: Value(details.shippingAddressLine2),
      shippingCity: Value(details.shippingCity),
      shippingState: Value(details.shippingState),
      shippingStateCode: Value(details.shippingStateCode),
      shippingPinCode: Value(details.shippingPinCode),
      gstRegistered: Value(details.gstRegistered),
      gstin: Value(details.gstin),
      pan: Value(details.pan),
      notes: Value(details.notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  Party _map(PartyRow row) {
    return Party(
      id: row.id,
      details: PartyDetails(
        partyName: row.partyName,
        contactPersonName: row.contactPersonName,
        mobileNumber: row.mobileNumber,
        alternateMobileNumber: row.alternateMobileNumber,
        email: row.email,
        billingAddressLine1: row.billingAddressLine1,
        billingAddressLine2: row.billingAddressLine2,
        billingCity: row.billingCity,
        billingState: row.billingState,
        billingStateCode: row.billingStateCode,
        billingPinCode: row.billingPinCode,
        shippingSameAsBilling: row.shippingSameAsBilling,
        shippingAddressLine1: row.shippingAddressLine1,
        shippingAddressLine2: row.shippingAddressLine2,
        shippingCity: row.shippingCity,
        shippingState: row.shippingState,
        shippingStateCode: row.shippingStateCode,
        shippingPinCode: row.shippingPinCode,
        gstRegistered: row.gstRegistered,
        gstin: row.gstin,
        pan: row.pan,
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
            redactedDetails: Value('party_id:$id'),
            occurredAt: occurredAt,
          ),
        );
  }
}

class PartyValidationException implements Exception {
  const PartyValidationException(this.errors);

  final Map<String, String> errors;
}
