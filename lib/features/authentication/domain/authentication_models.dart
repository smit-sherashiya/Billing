enum AuthenticationStatus {
  success,
  invalidCredentials,
  temporarilyLocked,
  userNotProvisioned,
}

class AuthenticatedUser {
  const AuthenticatedUser({required this.id, required this.username});

  final int id;
  final String username;
}

class AuthenticationResult {
  const AuthenticationResult({
    required this.status,
    this.user,
    this.retryAfter,
  });

  final AuthenticationStatus status;
  final AuthenticatedUser? user;
  final Duration? retryAfter;

  bool get isSuccess => status == AuthenticationStatus.success;
}
