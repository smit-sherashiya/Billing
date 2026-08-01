import '../../../core/validation/text_normalization.dart';
import 'quality.dart';

class QualityDuplicateDetector {
  const QualityDuplicateDetector();

  List<Quality> probableDuplicates(
    QualityDetails candidate,
    Iterable<Quality> existing, {
    int? excludingId,
  }) {
    final normalized = TextNormalization.normalizedName(candidate.qualityName);
    return existing
        .where(
          (quality) =>
              quality.id != excludingId &&
              (TextNormalization.normalizedName(quality.details.qualityName) ==
                      normalized ||
                  const StrongNameSimilarity().isStrongMatch(
                    quality.details.qualityName,
                    candidate.qualityName,
                  )),
        )
        .toList(growable: false);
  }
}
