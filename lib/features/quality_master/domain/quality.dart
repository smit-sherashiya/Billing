import '../../../core/validation/text_normalization.dart';

class QualityDetails {
  const QualityDetails({
    required this.qualityName,
    required this.hsnSac,
    required this.unit,
    required this.gstRateBasisPoints,
  });

  final String qualityName;
  final String hsnSac;
  final String unit;
  final int gstRateBasisPoints;

  QualityDetails normalized() {
    return QualityDetails(
      qualityName: TextNormalization.requiredText(qualityName),
      hsnSac: TextNormalization.requiredText(hsnSac).toUpperCase(),
      unit: TextNormalization.requiredText(unit).toUpperCase(),
      gstRateBasisPoints: gstRateBasisPoints,
    );
  }

  String get formattedGstPercentage {
    final whole = gstRateBasisPoints ~/ 100;
    final decimal = gstRateBasisPoints % 100;
    return decimal == 0
        ? '$whole%'
        : '$whole.${decimal.toString().padLeft(2, '0').replaceFirst(RegExp(r'0+$'), '')}%';
  }
}

class Quality {
  const Quality({
    required this.id,
    required this.details,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final QualityDetails details;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
