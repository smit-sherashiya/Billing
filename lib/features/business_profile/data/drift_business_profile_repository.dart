import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/business_profile.dart';
import '../domain/business_profile_repository.dart';
import '../domain/profile_validation.dart';

class DriftBusinessProfileRepository implements BusinessProfileRepository {
  DriftBusinessProfileRepository(this._database, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _clock;

  @override
  Future<BusinessProfileVersion> completeInitialSetup(
    BusinessProfileData data,
  ) async {
    if (await hasCompleteProfile()) {
      throw StateError('The initial business profile is already complete.');
    }
    return _insertActiveVersion(data, versionNumber: 1);
  }

  @override
  Future<BusinessProfileVersion> createNewVersion(
    BusinessProfileData data,
  ) async {
    final current = await getActive();
    if (current == null) {
      throw StateError('Complete the initial business profile first.');
    }
    if (current.data.sameAs(data)) return current;
    return _insertActiveVersion(data, versionNumber: current.versionNumber + 1);
  }

  @override
  Future<BusinessProfileVersion?> getActive() async {
    final row =
        await (_database.select(_database.businessProfileVersions)
              ..where(
                (item) =>
                    item.isActive.equals(true) & item.isDraft.equals(false),
              )
              ..orderBy([(item) => OrderingTerm.desc(item.versionNumber)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<BusinessProfileVersion?> getDraft() async {
    final row =
        await (_database.select(_database.businessProfileVersions)
              ..where((item) => item.isDraft.equals(true))
              ..orderBy([(item) => OrderingTerm.desc(item.updatedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<BusinessProfileVersion>> getVersionHistory() async {
    final rows =
        await (_database.select(_database.businessProfileVersions)
              ..where((item) => item.isDraft.equals(false))
              ..orderBy([(item) => OrderingTerm.desc(item.versionNumber)]))
            .get();
    return rows.map(_map).toList(growable: false);
  }

  @override
  Future<BusinessProfileVersion> restoreVersion(int versionId) async {
    final row =
        await (_database.select(_database.businessProfileVersions)
              ..where(
                (item) =>
                    item.id.equals(versionId) & item.isDraft.equals(false),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw StateError('The selected Business Profile version was not found.');
    }
    final current = await getActive();
    if (current == null) {
      throw StateError('Complete the initial business profile first.');
    }
    return _insertActiveVersion(
      _map(row).data,
      versionNumber: current.versionNumber + 1,
    );
  }

  @override
  Future<bool> hasCompleteProfile() async => await getActive() != null;

  @override
  Future<void> saveDraft(BusinessProfileData data) async {
    final normalized = data.normalized();
    final existing = await getDraft();
    final now = _clock().toUtc();
    if (existing == null) {
      await _database
          .into(_database.businessProfileVersions)
          .insert(
            _companion(
              normalized,
              versionNumber: 0,
              effectiveFrom: now,
              createdAt: now,
              updatedAt: now,
              isActive: false,
              isDraft: true,
            ),
          );
    } else {
      await (_database.update(
        _database.businessProfileVersions,
      )..where((row) => row.id.equals(existing.id))).write(
        _companion(
          normalized,
          versionNumber: 0,
          effectiveFrom: existing.effectiveFrom,
          createdAt: existing.createdAt,
          updatedAt: now,
          isActive: false,
          isDraft: true,
        ),
      );
    }
  }

  Future<BusinessProfileVersion> _insertActiveVersion(
    BusinessProfileData raw, {
    required int versionNumber,
  }) async {
    final data = raw.normalized();
    final errors = ProfileValidation.validate(data);
    if (errors.isNotEmpty) {
      throw ProfileValidationException(errors);
    }
    final now = _clock().toUtc();
    late int id;
    await _database.transaction(() async {
      await (_database.update(
        _database.businessProfileVersions,
      )..where((row) => row.isActive.equals(true))).write(
        const BusinessProfileVersionsCompanion(isActive: Value(false)),
      );
      id = await _database
          .into(_database.businessProfileVersions)
          .insert(
            _companion(
              data,
              versionNumber: versionNumber,
              effectiveFrom: now,
              createdAt: now,
              updatedAt: now,
              isActive: true,
              isDraft: false,
            ),
          );
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'business_profile_version_created',
              redactedDetails: Value('version:$versionNumber'),
              occurredAt: now,
            ),
          );
    });
    return (await (_database.select(
      _database.businessProfileVersions,
    )..where((row) => row.id.equals(id))).getSingle()).let(_map);
  }

  BusinessProfileVersionsCompanion _companion(
    BusinessProfileData data, {
    required int versionNumber,
    required DateTime effectiveFrom,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isActive,
    required bool isDraft,
  }) {
    return BusinessProfileVersionsCompanion(
      versionNumber: Value(versionNumber),
      effectiveFrom: Value(effectiveFrom),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isActive: Value(isActive),
      isDraft: Value(isDraft),
      legalBusinessName: Value(data.legalBusinessName),
      displayName: Value(data.displayName),
      logoPath: Value(data.logoPath),
      logoAssetId: Value(data.logoAssetId),
      addressLine1: Value(data.addressLine1),
      addressLine2: Value(data.addressLine2),
      city: Value(data.city),
      state: Value(data.state),
      stateCode: Value(data.stateCode),
      pinCode: Value(data.pinCode),
      mobileNumber: Value(data.mobileNumber),
      email: Value(data.email),
      gstin: Value(data.gstin),
      pan: Value(data.pan),
      bankName: Value(data.bankName),
      accountHolderName: Value(data.accountHolderName),
      accountNumber: Value(data.accountNumber),
      ifscCode: Value(data.ifscCode),
      branch: Value(data.branch),
      authorisedSignatoryName: Value(data.authorisedSignatoryName),
      signatureImagePath: Value(data.signatureImagePath),
      invoiceTerms: Value(data.invoiceTerms),
      defaultFinancialYear: Value(data.defaultFinancialYear),
    );
  }

  BusinessProfileVersion _map(BusinessProfileVersionRow row) {
    return BusinessProfileVersion(
      id: row.id,
      versionNumber: row.versionNumber,
      effectiveFrom: row.effectiveFrom,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      isActive: row.isActive,
      isDraft: row.isDraft,
      data: BusinessProfileData(
        legalBusinessName: row.legalBusinessName,
        displayName: row.displayName,
        logoPath: row.logoPath,
        logoAssetId: row.logoAssetId,
        addressLine1: row.addressLine1,
        addressLine2: row.addressLine2,
        city: row.city,
        state: row.state,
        stateCode: row.stateCode,
        pinCode: row.pinCode,
        mobileNumber: row.mobileNumber,
        email: row.email,
        gstin: row.gstin,
        pan: row.pan,
        bankName: row.bankName,
        accountHolderName: row.accountHolderName,
        accountNumber: row.accountNumber,
        ifscCode: row.ifscCode,
        branch: row.branch,
        authorisedSignatoryName: row.authorisedSignatoryName,
        signatureImagePath: row.signatureImagePath,
        invoiceTerms: row.invoiceTerms,
        defaultFinancialYear: row.defaultFinancialYear,
      ),
    );
  }
}

class ProfileValidationException implements Exception {
  const ProfileValidationException(this.errors);

  final Map<String, String> errors;
}

extension<T> on T {
  R let<R>(R Function(T value) transform) => transform(this);
}
