import 'authentication_models.dart';

abstract interface class AuthenticationRepository {
  Future<bool> hasProvisionedUser();

  Future<AuthenticatedUser> provisionInitialUser({
    required String username,
    required String password,
  });

  Future<AuthenticationResult> authenticate({
    required String username,
    required String password,
  });

  Future<bool> confirmPassword({required int userId, required String password});

  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  });
}
