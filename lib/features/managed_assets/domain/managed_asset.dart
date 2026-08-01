import 'dart:typed_data';

enum ManagedAssetType {
  clientCompanyLogo('client_company_logo'),
  userProfilePhoto('user_profile_photo'),
  documentCompanyLogoSnapshot('document_company_logo_snapshot');

  const ManagedAssetType(this.storageValue);

  final String storageValue;

  static ManagedAssetType fromStorage(String value) => values.firstWhere(
    (type) => type.storageValue == value,
    orElse: () => throw FormatException('Unknown managed asset type: $value'),
  );
}

class ManagedAsset {
  const ManagedAsset({
    required this.id,
    required this.type,
    required this.mimeType,
    required this.originalFilename,
    required this.bytes,
    required this.sha256,
    required this.width,
    required this.height,
    required this.createdAt,
    required this.isActive,
  });

  final String id;
  final ManagedAssetType type;
  final String mimeType;
  final String originalFilename;
  final Uint8List bytes;
  final String sha256;
  final int width;
  final int height;
  final DateTime createdAt;
  final bool isActive;
}

class ValidatedImageAsset {
  const ValidatedImageAsset({
    required this.bytes,
    required this.mimeType,
    required this.originalFilename,
    required this.sha256,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final String mimeType;
  final String originalFilename;
  final String sha256;
  final int width;
  final int height;
}
