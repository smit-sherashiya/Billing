import 'dart:convert';

import 'package:cryptography/cryptography.dart';

abstract interface class PasswordHasher {
  Future<String> hash(String password);

  Future<bool> verify(String password, String encodedHash);
}

class Pbkdf2PasswordHasher implements PasswordHasher {
  Pbkdf2PasswordHasher({this.iterations = 210000});

  static const _algorithmName = 'pbkdf2-hmac-sha256';
  static const _derivedBits = 256;
  static const _saltLength = 16;

  final int iterations;

  @override
  Future<String> hash(String password) async {
    final salt = SecretKeyData.random(length: _saltLength);
    try {
      final derived = await _derive(password, salt.bytes, iterations);
      return [
        _algorithmName,
        iterations.toString(),
        base64UrlEncode(salt.bytes),
        base64UrlEncode(derived),
      ].join(r'$');
    } finally {
      salt.destroy();
    }
  }

  @override
  Future<bool> verify(String password, String encodedHash) async {
    try {
      final parts = encodedHash.split(r'$');
      if (parts.length != 4 || parts.first != _algorithmName) {
        return false;
      }
      final storedIterations = int.parse(parts[1]);
      if (storedIterations < 100000 || storedIterations > 2000000) {
        return false;
      }
      final salt = base64Url.decode(parts[2]);
      final expected = base64Url.decode(parts[3]);
      final actual = await _derive(password, salt, storedIterations);
      return Mac(actual) == Mac(expected);
    } on FormatException {
      return false;
    }
  }

  Future<List<int>> _derive(String password, List<int> salt, int rounds) async {
    final algorithm = Pbkdf2.hmacSha256(iterations: rounds, bits: _derivedBits);
    final result = await algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return result.extractBytes();
  }
}
