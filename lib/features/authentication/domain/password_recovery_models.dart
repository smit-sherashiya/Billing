enum PasswordRecoveryFailure {
  internetRequired,
  verificationFailed,
  requestExpired,
  newRequestRequired,
}

class PasswordRecoveryException implements Exception {
  const PasswordRecoveryException(this.failure);

  final PasswordRecoveryFailure failure;
}

class PasswordRecoveryChallenge {
  const PasswordRecoveryChallenge({
    required this.recoveryRequestId,
    required this.supportReference,
    required this.userId,
    required this.normalizedUsername,
    required this.usernameBinding,
    required this.requestNonce,
    required this.licenceIdentifier,
    required this.licenceTokenVersion,
    required this.applicationVersion,
    required this.requestExpiresAt,
    required this.createdAt,
  });

  final String recoveryRequestId;
  final String supportReference;
  final int userId;
  final String normalizedUsername;
  final String usernameBinding;
  final String requestNonce;
  final String licenceIdentifier;
  final int licenceTokenVersion;
  final String applicationVersion;
  final DateTime requestExpiresAt;
  final DateTime createdAt;
}
