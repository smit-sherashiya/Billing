import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class PasswordRecoveryUsernameBinding {
  static const _domain = 'speedybill-password-recovery:v1\u0000';

  static String normalize(String username) => username.trim().toLowerCase();

  static String compute(String username) {
    final normalized = normalize(username);
    final digest = sha256.convert(utf8.encode('$_domain$normalized'));
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }
}
