import 'password_recovery_models.dart';

abstract interface class PasswordRecoveryService {
  Future<PasswordRecoveryChallenge> createRequest({required String username});

  Future<void> discardLocalChallenge(PasswordRecoveryChallenge challenge);

  Future<void> redeemAndReset({
    required PasswordRecoveryChallenge challenge,
    required String authorizationCode,
    required String newPassword,
    required String confirmedPassword,
  });
}
