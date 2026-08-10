import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../features/challans/domain/challan.dart';
import '../../features/managed_assets/domain/managed_asset.dart';
import '../../features/managed_assets/domain/managed_image_validator.dart';
import 'database_location.dart';

part 'app_database.g.dart';

class AppUsers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().withLength(min: 3, max: 64).unique()();
  TextColumn get passwordHash => text()();
  IntColumn get failedLoginAttempts =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get lockedUntil => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class LicenceCache extends Table {
  IntColumn get id => integer()();
  TextColumn get licenceIdentifier => text()();
  TextColumn get status => text()();
  TextColumn get registeredDeviceIdentifier => text()();
  TextColumn get registeredMobileNumber => text()();
  DateTimeColumn get activationDate => dateTime().nullable()();
  DateTimeColumn get lastValidationDate => dateTime().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get signedPayload => text().nullable()();
  TextColumn get signedSignature => text().nullable()();
  TextColumn get signingKeyId => text().nullable()();
  DateTimeColumn get offlineValidUntil => dateTime().nullable()();
  DateTimeColumn get lastTrustedServerTime => dateTime().nullable()();
  DateTimeColumn get lastAcceptedLocalTime => dateTime().nullable()();
  IntColumn get tokenVersion => integer().nullable()();
  TextColumn get minimumSupportedAppVersion => text().nullable()();
  TextColumn get tokenId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ManagedAssetRow')
@TableIndex(name: 'managed_assets_type_idx', columns: {#assetType})
@TableIndex(name: 'managed_assets_checksum_idx', columns: {#sha256})
class ManagedAssets extends Table {
  TextColumn get id => text()();
  TextColumn get assetType => text()();
  TextColumn get mimeType => text()();
  TextColumn get originalFilename => text()();
  BlobColumn get imageBytes => blob()();
  TextColumn get sha256 => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {assetType, sha256},
  ];
}

@DataClassName('UserProfileRevisionRow')
@TableIndex(name: 'user_profile_revisions_user_idx', columns: {#userId})
class UserProfileRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(AppUsers, #id, onDelete: KeyAction.restrict)();
  IntColumn get revisionNumber => integer()();
  TextColumn get displayName => text()();
  TextColumn get phoneNumber => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get photoAssetId => text().nullable().references(
    ManagedAssets,
    #id,
    onDelete: KeyAction.restrict,
  )();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isCurrent => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {userId, revisionNumber},
  ];
}

@DataClassName('BusinessProfileVersionRow')
class BusinessProfileVersions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get versionNumber => integer()();
  DateTimeColumn get effectiveFrom => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  BoolColumn get isDraft => boolean().withDefault(const Constant(true))();

  TextColumn get legalBusinessName => text()();
  TextColumn get displayName => text()();
  TextColumn get logoPath => text().nullable()();
  TextColumn get logoAssetId => text().nullable().references(
    ManagedAssets,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get addressLine1 => text()();
  TextColumn get addressLine2 => text().nullable()();
  TextColumn get city => text()();
  TextColumn get state => text()();
  TextColumn get stateCode => text()();
  TextColumn get pinCode => text()();
  TextColumn get mobileNumber => text()();
  TextColumn get email => text().nullable()();
  TextColumn get gstin => text()();
  TextColumn get pan => text()();
  TextColumn get bankName => text()();
  TextColumn get accountHolderName => text()();
  TextColumn get accountNumber => text()();
  TextColumn get ifscCode => text()();
  TextColumn get branch => text()();
  TextColumn get authorisedSignatoryName => text()();
  TextColumn get signatureImagePath => text().nullable()();
  TextColumn get invoiceTerms => text()();
  TextColumn get defaultFinancialYear => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {versionNumber},
  ];
}

class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {settingKey};
}

class AuditEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventType => text()();
  IntColumn get actorUserId => integer().nullable()();
  TextColumn get redactedDetails => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
}

@DataClassName('PartyRow')
@TableIndex(name: 'parties_normalized_name_idx', columns: {#normalizedName})
@TableIndex(name: 'parties_gstin_idx', columns: {#gstin})
@TableIndex(name: 'parties_pan_idx', columns: {#pan})
@TableIndex(name: 'parties_mobile_idx', columns: {#mobileNumber})
class Parties extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get partyName => text()();
  TextColumn get normalizedName => text()();
  TextColumn get contactPersonName => text().nullable()();
  TextColumn get normalizedContactName => text().nullable()();
  TextColumn get mobileNumber => text().nullable()();
  TextColumn get alternateMobileNumber => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get billingAddressLine1 => text().nullable()();
  TextColumn get billingAddressLine2 => text().nullable()();
  TextColumn get billingCity => text().nullable()();
  TextColumn get billingState => text().nullable()();
  TextColumn get billingStateCode => text().nullable()();
  TextColumn get billingPinCode => text().nullable()();
  BoolColumn get shippingSameAsBilling =>
      boolean().withDefault(const Constant(true))();
  TextColumn get shippingAddressLine1 => text().nullable()();
  TextColumn get shippingAddressLine2 => text().nullable()();
  TextColumn get shippingCity => text().nullable()();
  TextColumn get shippingState => text().nullable()();
  TextColumn get shippingStateCode => text().nullable()();
  TextColumn get shippingPinCode => text().nullable()();
  BoolColumn get gstRegistered =>
      boolean().withDefault(const Constant(false))();
  TextColumn get gstin => text().nullable()();
  TextColumn get pan => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('BrokerRow')
@TableIndex(name: 'brokers_normalized_name_idx', columns: {#normalizedName})
@TableIndex(name: 'brokers_mobile_idx', columns: {#mobileNumber})
class Brokers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get brokerName => text()();
  TextColumn get normalizedName => text()();
  TextColumn get contactPersonName => text().nullable()();
  TextColumn get normalizedContactName => text().nullable()();
  TextColumn get mobileNumber => text().nullable()();
  TextColumn get alternateMobileNumber => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get addressLine1 => text().nullable()();
  TextColumn get addressLine2 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get state => text().nullable()();
  TextColumn get pinCode => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('QualityRow')
@TableIndex(name: 'qualities_normalized_name_idx', columns: {#normalizedName})
class Qualities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get qualityName => text()();
  TextColumn get normalizedName => text()();
  TextColumn get hsnSac => text()();
  TextColumn get unit => text()();
  IntColumn get gstRateBasisPoints => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class FinancialYearDocumentSequences extends Table {
  TextColumn get financialYear => text()();
  IntColumn get nextNumber => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {financialYear};
}

@DataClassName('ChallanRow')
@TableIndex(name: 'challans_financial_year_idx', columns: {#financialYear})
@TableIndex(name: 'challans_party_idx', columns: {#partyId})
@TableIndex(name: 'challans_status_idx', columns: {#status})
@TableIndex(name: 'challans_number_idx', columns: {#documentNumber})
@TableIndex(name: 'challans_party_name_idx', columns: {#normalizedPartyName})
class Challans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clientSaveToken => text().unique()();
  TextColumn get financialYear => text()();
  IntColumn get documentNumber => integer()();
  DateTimeColumn get challanDate => dateTime()();
  TextColumn get status => text()();
  IntColumn get currentRevision => integer().withDefault(const Constant(1))();

  IntColumn get companyProfileVersionId => integer()();
  TextColumn get companySnapshotJson => text()();
  IntColumn get partyId => integer().nullable().references(
    Parties,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get normalizedPartyName => text()();
  TextColumn get partySnapshotJson => text()();
  IntColumn get brokerId => integer().nullable().references(
    Brokers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get brokerNameSnapshot => text().nullable()();
  IntColumn get qualityId => integer().nullable().references(
    Qualities,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get qualitySnapshotJson => text()();

  TextColumn get declaration =>
      text().withDefault(const Constant(defaultChallanDeclaration))();
  TextColumn get remarks => text().nullable()();
  IntColumn get totalTaka => integer()();
  IntColumn get totalMetresHundredths => integer()();
  TextColumn get cancellationReason => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {financialYear, documentNumber},
  ];
}

@DataClassName('ChallanTakaLineRow')
@TableIndex(name: 'challan_taka_lines_challan_idx', columns: {#challanId})
class ChallanTakaLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get challanId =>
      integer().references(Challans, #id, onDelete: KeyAction.restrict)();
  IntColumn get revisionNumber => integer()();
  IntColumn get serialNumber => integer()();
  TextColumn get takaNumber => text()();
  TextColumn get normalizedTakaNumber => text()();
  IntColumn get metresHundredths => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {challanId, revisionNumber, serialNumber},
    {challanId, revisionNumber, normalizedTakaNumber},
  ];
}

@DataClassName('ChallanRevisionRow')
@TableIndex(name: 'challan_revisions_challan_idx', columns: {#challanId})
class ChallanRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get challanId =>
      integer().references(Challans, #id, onDelete: KeyAction.restrict)();
  IntColumn get revisionNumber => integer()();
  TextColumn get eventType => text()();
  TextColumn get snapshotJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {challanId, revisionNumber},
  ];
}

@DataClassName('GeneratedDocumentRow')
@TableIndex(name: 'generated_documents_challan_idx', columns: {#challanId})
class GeneratedDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get challanId =>
      integer().references(Challans, #id, onDelete: KeyAction.restrict)();
  IntColumn get revisionNumber => integer()();
  TextColumn get documentType => text()();
  TextColumn get filePath => text()();
  TextColumn get contentSha256 => text()();
  BoolColumn get isCurrent => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('BillRow')
@TableIndex(name: 'bills_financial_year_idx', columns: {#financialYear})
@TableIndex(name: 'bills_status_idx', columns: {#status})
@TableIndex(name: 'bills_number_idx', columns: {#documentNumber})
@TableIndex(name: 'bills_party_name_idx', columns: {#normalizedPartyName})
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get challanId => integer().unique().references(
    Challans,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get financialYear => text()();
  IntColumn get documentNumber => integer()();
  TextColumn get status => text()();
  IntColumn get currentRevision => integer().withDefault(const Constant(1))();

  IntColumn get companyProfileVersionId => integer()();
  TextColumn get companySnapshotJson => text()();
  IntColumn get partyId => integer().nullable().references(
    Parties,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get normalizedPartyName => text()();
  TextColumn get partySnapshotJson => text()();
  IntColumn get brokerId => integer().nullable().references(
    Brokers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get brokerNameSnapshot => text().nullable()();
  IntColumn get qualityId => integer().nullable().references(
    Qualities,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get qualitySnapshotJson => text()();

  DateTimeColumn get challanDate => dateTime()();
  IntColumn get totalTaka => integer()();
  IntColumn get totalMetresHundredths => integer()();
  DateTimeColumn get billDate => dateTime()();
  DateTimeColumn get supplyDate => dateTime()();
  IntColumn get dueDays => integer()();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get ratePaisePerMetre => integer().nullable()();
  TextColumn get placeOfSupplyState => text()();
  TextColumn get placeOfSupplyStateCode => text()();
  TextColumn get billRemark => text().nullable()();

  IntColumn get taxableAmountPaise => integer().nullable()();
  IntColumn get cgstPaise => integer().nullable()();
  IntColumn get sgstPaise => integer().nullable()();
  IntColumn get igstPaise => integer().nullable()();
  IntColumn get preRoundTotalPaise => integer().nullable()();
  IntColumn get roundOffPaise => integer().nullable()();
  IntColumn get finalAmountPaise => integer().nullable()();
  TextColumn get amountInWords => text().nullable()();
  IntColumn get saleAverageRateMillis => integer().nullable()();

  TextColumn get cancellationReason => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get finalisedAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {financialYear, documentNumber},
  ];
}

@DataClassName('BillRevisionRow')
@TableIndex(name: 'bill_revisions_bill_idx', columns: {#billId})
class BillRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get billId =>
      integer().references(Bills, #id, onDelete: KeyAction.restrict)();
  IntColumn get revisionNumber => integer()();
  TextColumn get eventType => text()();
  TextColumn get snapshotJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {billId, revisionNumber},
  ];
}

@DriftDatabase(
  tables: [
    AppUsers,
    LicenceCache,
    ManagedAssets,
    UserProfileRevisions,
    BusinessProfileVersions,
    AppSettings,
    AuditEvents,
    Parties,
    Brokers,
    Qualities,
    FinancialYearDocumentSequences,
    Challans,
    ChallanTakaLines,
    ChallanRevisions,
    GeneratedDocuments,
    Bills,
    BillRevisions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static const currentSchemaVersion = 8;

  factory AppDatabase.local({DatabaseLocationService? location}) =>
      AppDatabase(_openConnection(location ?? const DatabaseLocationService()));

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createPasswordRecoveryChallengesTable();
    },
    onUpgrade: (migrator, from, to) async {
      if (to != currentSchemaVersion || from < 1 || from > 7) {
        throw StateError(
          'Unsupported database migration from version $from to $to.',
        );
      }
      if (from < 2) {
        await migrator.createTable(parties);
        await migrator.createTable(brokers);
      }
      if (from < 3) {
        await migrator.createTable(qualities);
        await migrator.createTable(financialYearDocumentSequences);
        await migrator.createTable(challans);
        await migrator.createTable(challanTakaLines);
        await migrator.createTable(challanRevisions);
        await migrator.createTable(generatedDocuments);
      }
      if (from < 4) {
        await migrator.createTable(bills);
        await migrator.createTable(billRevisions);
      }
      if (from < 5) {
        await migrator.createTable(managedAssets);
        await migrator.createTable(userProfileRevisions);
        await migrator.addColumn(
          businessProfileVersions,
          businessProfileVersions.logoAssetId,
        );
        await _importLegacyProfileLogos();
        await _initializeExistingUserProfiles();
      }
      if (from < 6) {
        await _addLicenceColumnIfMissing('signed_payload', 'TEXT NULL');
        await _addLicenceColumnIfMissing('signed_signature', 'TEXT NULL');
        await _addLicenceColumnIfMissing('signing_key_id', 'TEXT NULL');
        await _addLicenceColumnIfMissing('offline_valid_until', 'INTEGER NULL');
        await _addLicenceColumnIfMissing(
          'last_trusted_server_time',
          'INTEGER NULL',
        );
        await _addLicenceColumnIfMissing(
          'last_accepted_local_time',
          'INTEGER NULL',
        );
        await _addLicenceColumnIfMissing('token_version', 'INTEGER NULL');
        await _addLicenceColumnIfMissing(
          'minimum_supported_app_version',
          'TEXT NULL',
        );
        await _addLicenceColumnIfMissing('token_id', 'TEXT NULL');
      }
      if (from < 7) {
        await _addChallanDeclarationIfMissing();
        await _backfillLegacyChallanRevisionDeclarations();
      }
      if (from < 8) {
        await _createPasswordRecoveryChallengesTable();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await _seedDefaultQualityIfEmpty();
    },
  );

  Future<void> _createPasswordRecoveryChallengesTable() => customStatement(
    'CREATE TABLE IF NOT EXISTS password_recovery_challenges ('
    'recovery_request_id TEXT NOT NULL PRIMARY KEY, '
    'support_reference TEXT NOT NULL UNIQUE, '
    'user_id INTEGER NOT NULL REFERENCES app_users(id) ON DELETE RESTRICT, '
    'username_binding TEXT NOT NULL CHECK(length(username_binding) = 43), '
    'request_nonce TEXT NOT NULL CHECK(length(request_nonce) = 43), '
    'licence_identifier TEXT NOT NULL, '
    'licence_token_version INTEGER NOT NULL CHECK(licence_token_version > 0), '
    'application_version TEXT NOT NULL, '
    "state TEXT NOT NULL CHECK(state IN ('pending', 'completed')), "
    'request_expires_at INTEGER NOT NULL, '
    'created_at INTEGER NOT NULL, '
    'completed_at INTEGER NULL'
    ')',
  );

  Future<void> _addChallanDeclarationIfMissing() async {
    final columns = await customSelect("PRAGMA table_info('challans')").get();
    if (columns.any((row) => row.read<String>('name') == 'declaration')) {
      return;
    }
    await customStatement(
      "ALTER TABLE challans ADD COLUMN declaration TEXT NOT NULL "
      "DEFAULT 'NO DYEING GUARANTEE'",
    );
  }

  Future<void> _backfillLegacyChallanRevisionDeclarations() async {
    final revisions = await customSelect(
      'SELECT id, snapshot_json FROM challan_revisions',
    ).get();
    for (final revision in revisions) {
      final id = revision.read<int>('id');
      final encoded = revision.read<String>('snapshot_json');
      late final Map<String, Object?> snapshot;
      try {
        final decoded = jsonDecode(encoded);
        if (decoded is! Map) continue;
        snapshot = Map<String, Object?>.from(decoded);
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
      if (snapshot.containsKey('declaration')) continue;
      snapshot['declaration'] = defaultChallanDeclaration;
      await customStatement(
        'UPDATE challan_revisions SET snapshot_json = ? WHERE id = ?',
        [jsonEncode(snapshot), id],
      );
    }
  }

  Future<void> _seedDefaultQualityIfEmpty() async {
    final existing = await (select(qualities)..limit(1)).getSingleOrNull();
    if (existing != null) {
      return;
    }
    final now = DateTime.now().toUtc();
    await into(qualities).insert(
      QualitiesCompanion.insert(
        qualityName: 'MOSS MELO JEQARD BORDAR',
        normalizedName: 'moss melo jeqard bordar',
        hsnSac: '5407',
        unit: 'MTR',
        gstRateBasisPoints: 500,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> ensureDefaultQualitySeeded() => _seedDefaultQualityIfEmpty();

  Future<void> _addLicenceColumnIfMissing(
    String columnName,
    String declaration,
  ) async {
    final columns = await customSelect(
      "PRAGMA table_info('licence_cache')",
    ).get();
    if (columns.any((row) => row.read<String>('name') == columnName)) return;
    const allowedNames = {
      'signed_payload',
      'signed_signature',
      'signing_key_id',
      'offline_valid_until',
      'last_trusted_server_time',
      'last_accepted_local_time',
      'token_version',
      'minimum_supported_app_version',
      'token_id',
    };
    const allowedDeclarations = {'TEXT NULL', 'INTEGER NULL'};
    if (!allowedNames.contains(columnName) ||
        !allowedDeclarations.contains(declaration)) {
      throw StateError('Unexpected licence migration column.');
    }
    await customStatement(
      'ALTER TABLE licence_cache ADD COLUMN $columnName $declaration',
    );
  }

  Future<void> _initializeExistingUserProfiles() async {
    final users = await select(appUsers).get();
    for (final user in users) {
      final existing =
          await (select(userProfileRevisions)
                ..where((row) => row.userId.equals(user.id))
                ..limit(1))
              .getSingleOrNull();
      if (existing != null) continue;
      await into(userProfileRevisions).insert(
        UserProfileRevisionsCompanion.insert(
          userId: user.id,
          revisionNumber: 1,
          displayName: user.username,
          createdAt: user.createdAt,
        ),
      );
    }
  }

  Future<void> _importLegacyProfileLogos() async {
    const validator = ManagedImageValidator();
    final profiles = await select(businessProfileVersions).get();
    for (final profile in profiles) {
      final path = profile.logoPath?.trim();
      if (path == null || path.isEmpty) continue;
      try {
        final file = File(path);
        if (!await file.exists()) continue;
        final validated = validator.validate(
          bytes: await file.readAsBytes(),
          originalFilename: file.uri.pathSegments.last,
        );
        final type = ManagedAssetType.clientCompanyLogo;
        final id = sha256
            .convert(utf8.encode('${type.storageValue}:${validated.sha256}'))
            .toString();
        await into(managedAssets).insertOnConflictUpdate(
          ManagedAssetsCompanion.insert(
            id: id,
            assetType: type.storageValue,
            mimeType: validated.mimeType,
            originalFilename: validated.originalFilename,
            imageBytes: validated.bytes,
            sha256: validated.sha256,
            width: validated.width,
            height: validated.height,
            createdAt: profile.createdAt,
          ),
        );
        await (update(businessProfileVersions)
              ..where((row) => row.id.equals(profile.id)))
            .write(BusinessProfileVersionsCompanion(logoAssetId: Value(id)));
      } on Object {
        // Preserve the legacy profile and use its normal name fallback.
      }
    }
  }
}

LazyDatabase _openConnection(DatabaseLocationService location) {
  return LazyDatabase(() async {
    final databaseFile = await location.getDatabaseFile();
    return NativeDatabase.createInBackground(databaseFile);
  });
}
