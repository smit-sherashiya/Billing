import 'quality.dart';

class QualityValidationService {
  static final _hsnPattern = RegExp(r'^[A-Z0-9]{4,8}$');
  static final _unitPattern = RegExp(r'^[A-Z][A-Z0-9 ]{0,9}$');

  Map<String, String> validate(QualityDetails raw) {
    final details = raw.normalized();
    final errors = <String, String>{};
    if (details.qualityName.isEmpty) {
      errors['qualityName'] = 'Quality name is required.';
    } else if (details.qualityName.length > 100) {
      errors['qualityName'] = 'Quality name must be 100 characters or fewer.';
    }
    if (!_hsnPattern.hasMatch(details.hsnSac)) {
      errors['hsnSac'] = 'Enter a valid 4 to 8 character HSN/SAC.';
    }
    if (!_unitPattern.hasMatch(details.unit)) {
      errors['unit'] = 'Enter a valid unit such as MTR.';
    }
    if (details.gstRateBasisPoints < 0 || details.gstRateBasisPoints > 10000) {
      errors['gstRate'] = 'GST percentage must be between 0 and 100.';
    }
    return errors;
  }
}

class QualityValidationException implements Exception {
  const QualityValidationException(this.errors);

  final Map<String, String> errors;
}
