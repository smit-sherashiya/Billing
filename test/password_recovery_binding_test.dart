import 'package:dreamt_billing/features/authentication/domain/username_binding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('username normalization is exactly trim plus lowercase', () {
    expect(
      PasswordRecoveryUsernameBinding.normalize('  OwNeR.Name  '),
      'owner.name',
    );
  });

  test('username binding is deterministic domain-separated SHA-256', () {
    expect(
      PasswordRecoveryUsernameBinding.compute('  OwNeR  '),
      'eXSvFK3y6y8tSmnHhCSZdDC1kgPboVq1WFZCNFUJLiA',
    );
    expect(PasswordRecoveryUsernameBinding.compute('owner'), hasLength(43));
    expect(
      PasswordRecoveryUsernameBinding.compute('owner'),
      PasswordRecoveryUsernameBinding.compute(' OWNER '),
    );
  });
}
