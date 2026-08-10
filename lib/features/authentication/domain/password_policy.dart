abstract final class PasswordPolicy {
  static const minimumLength = 8;
  static const minimumLengthMessage =
      'Password must contain at least $minimumLength characters.';

  static bool meetsMinimumLength(String password) =>
      password.length >= minimumLength;
}
