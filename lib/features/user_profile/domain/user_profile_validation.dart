import 'user_profile.dart';

class UserProfileValidation {
  const UserProfileValidation();

  static final _mobile = RegExp(r'^[6-9][0-9]{9}$');
  static final _email = RegExp(
    r'^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$',
    caseSensitive: false,
  );
  static final _unsafeControls = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  Map<String, String> validate(UserProfileData raw) {
    final profile = raw.normalized();
    final errors = <String, String>{};
    if (profile.displayName.isEmpty) {
      errors['displayName'] = 'Display name is required.';
    } else if (_unsafeControls.hasMatch(profile.displayName)) {
      errors['displayName'] = 'Display name contains unsupported characters.';
    } else if (profile.displayName.length > 100) {
      errors['displayName'] = 'Display name must be 100 characters or fewer.';
    }
    if (profile.phoneNumber != null &&
        !_mobile.hasMatch(profile.phoneNumber!)) {
      errors['phoneNumber'] = 'Enter a valid 10-digit Indian mobile number.';
    }
    if (profile.email != null && !_email.hasMatch(profile.email!)) {
      errors['email'] = 'Enter a valid email address.';
    }
    return errors;
  }
}

class UserProfileValidationException implements Exception {
  const UserProfileValidationException(this.errors);

  final Map<String, String> errors;
}
