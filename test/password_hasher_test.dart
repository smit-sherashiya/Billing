import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'PBKDF2 verifies the correct password and rejects an incorrect one',
    () async {
      final hasher = Pbkdf2PasswordHasher(iterations: 100000);
      final encoded = await hasher.hash('test-only secure phrase');

      expect(encoded, startsWith(r'pbkdf2-hmac-sha256$100000$'));
      expect(await hasher.verify('test-only secure phrase', encoded), isTrue);
      expect(await hasher.verify('incorrect phrase', encoded), isFalse);
      expect(encoded, isNot(contains('test-only secure phrase')));
    },
  );

  test('malformed hashes fail closed', () async {
    final hasher = Pbkdf2PasswordHasher(iterations: 100000);
    expect(await hasher.verify('anything', 'sha256\$bad'), isFalse);
  });
}
