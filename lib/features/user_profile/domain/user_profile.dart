class UserProfileData {
  const UserProfileData({
    required this.displayName,
    this.phoneNumber,
    this.email,
    this.photoAssetId,
  });

  final String displayName;
  final String? phoneNumber;
  final String? email;
  final String? photoAssetId;

  UserProfileData normalized() {
    String? optional(String? value) {
      final clean = value?.trim();
      return clean == null || clean.isEmpty ? null : clean;
    }

    return UserProfileData(
      displayName: displayName.trim(),
      phoneNumber: optional(phoneNumber)?.replaceAll(RegExp(r'[\s-]+'), ''),
      email: optional(email)?.toLowerCase(),
      photoAssetId: optional(photoAssetId),
    );
  }

  bool sameAs(UserProfileData other) {
    final left = normalized();
    final right = other.normalized();
    return left.displayName == right.displayName &&
        left.phoneNumber == right.phoneNumber &&
        left.email == right.email &&
        left.photoAssetId == right.photoAssetId;
  }
}

class UserProfileRevision {
  const UserProfileRevision({
    required this.id,
    required this.userId,
    required this.revisionNumber,
    required this.data,
    required this.createdAt,
    required this.isCurrent,
  });

  final int id;
  final int userId;
  final int revisionNumber;
  final UserProfileData data;
  final DateTime createdAt;
  final bool isCurrent;
}
