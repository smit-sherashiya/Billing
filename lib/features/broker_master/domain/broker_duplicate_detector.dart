import '../../../core/validation/text_normalization.dart';
import 'broker.dart';

enum BrokerDuplicateReason { exactMobile, similarName }

class BrokerDuplicateMatch {
  const BrokerDuplicateMatch({required this.broker, required this.reasons});

  final Broker broker;
  final Set<BrokerDuplicateReason> reasons;
}

class BrokerDuplicateDetector {
  const BrokerDuplicateDetector({
    this.nameSimilarity = const StrongNameSimilarity(),
  });

  final StrongNameSimilarity nameSimilarity;

  List<BrokerDuplicateMatch> findMatches(
    BrokerDetails raw,
    Iterable<Broker> candidates, {
    int? excludingBrokerId,
  }) {
    final input = raw.normalized();
    final matches = <BrokerDuplicateMatch>[];
    for (final candidate in candidates) {
      if (candidate.id == excludingBrokerId) {
        continue;
      }
      final existing = candidate.details.normalized();
      final reasons = <BrokerDuplicateReason>{};
      if (input.mobileNumber != null &&
          input.mobileNumber == existing.mobileNumber) {
        reasons.add(BrokerDuplicateReason.exactMobile);
      }
      if (nameSimilarity.isStrongMatch(input.brokerName, existing.brokerName)) {
        reasons.add(BrokerDuplicateReason.similarName);
      }
      if (reasons.isNotEmpty) {
        matches.add(BrokerDuplicateMatch(broker: candidate, reasons: reasons));
      }
    }
    return matches;
  }
}
