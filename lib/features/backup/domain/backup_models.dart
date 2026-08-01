import 'dart:convert';

enum BackupType {
  automatic('automatic', 'Automatic'),
  manual('manual', 'Manual'),
  beforeRestore('before_restore', 'Before Restore');

  const BackupType(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static BackupType fromStorage(String value) => values.firstWhere(
    (type) => type.storageValue == value,
    orElse: () => throw FormatException('Unknown backup type: $value'),
  );
}

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.applicationVersion,
    required this.createdAtUtc,
    required this.type,
    required this.databaseSizeBytes,
    required this.databaseSha256,
  });

  static const currentFormatVersion = 1;

  final int formatVersion;
  final int schemaVersion;
  final String applicationVersion;
  final DateTime createdAtUtc;
  final BackupType type;
  final int databaseSizeBytes;
  final String databaseSha256;

  Map<String, Object> toJson() => {
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'applicationVersion': applicationVersion,
    'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
    'backupType': type.storageValue,
    'databaseSizeBytes': databaseSizeBytes,
    'databaseSha256': databaseSha256,
  };

  String encode() => jsonEncode(toJson());

  factory BackupManifest.decode(String source) {
    final json = (jsonDecode(source) as Map).cast<String, Object?>();
    final checksum = json['databaseSha256'] as String;
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(checksum)) {
      throw const FormatException('The database checksum is invalid.');
    }
    return BackupManifest(
      formatVersion: json['formatVersion'] as int,
      schemaVersion: json['schemaVersion'] as int,
      applicationVersion: json['applicationVersion'] as String,
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String).toUtc(),
      type: BackupType.fromStorage(json['backupType'] as String),
      databaseSizeBytes: json['databaseSizeBytes'] as int,
      databaseSha256: checksum,
    );
  }
}

enum BackupValidationStatus { valid, invalid, incompatible }

class BackupRestorePoint {
  const BackupRestorePoint({
    required this.id,
    required this.packagePath,
    required this.packageSizeBytes,
    required this.status,
    this.manifest,
    this.validationMessage,
  });

  final String id;
  final String packagePath;
  final int packageSizeBytes;
  final BackupValidationStatus status;
  final BackupManifest? manifest;
  final String? validationMessage;

  bool get canRestore => status == BackupValidationStatus.valid;
}

class BackupCreationResult {
  const BackupCreationResult({
    required this.restorePoint,
    this.retentionWarning,
  });

  final BackupRestorePoint restorePoint;
  final String? retentionWarning;
}

enum BackupUiStatus { idle, running, success, failure }

class RestoreResult {
  const RestoreResult({
    required this.success,
    required this.requiresRestart,
    required this.message,
    this.rolledBack = false,
  });

  final bool success;
  final bool rolledBack;
  final bool requiresRestart;
  final String message;
}

class BackupBusyException implements Exception {
  const BackupBusyException();

  @override
  String toString() => 'A backup or restore operation is already running.';
}

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

DateTime indiaTime(DateTime utc) =>
    utc.toUtc().add(const Duration(hours: 5, minutes: 30));

String indiaDateKey(DateTime utc) {
  final date = indiaTime(utc);
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
