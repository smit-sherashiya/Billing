import '../../../core/validation/text_normalization.dart';
import 'party.dart';

enum PartyDuplicateReason { exactGstin, exactMobile, similarName }

class PartyDuplicateMatch {
  const PartyDuplicateMatch({required this.party, required this.reasons});

  final Party party;
  final Set<PartyDuplicateReason> reasons;

  bool get requiresExplicitConfirmation =>
      reasons.contains(PartyDuplicateReason.exactGstin);
}

class PartyDuplicateDetector {
  const PartyDuplicateDetector({
    this.nameSimilarity = const StrongNameSimilarity(),
  });

  final StrongNameSimilarity nameSimilarity;

  List<PartyDuplicateMatch> findMatches(
    PartyDetails raw,
    Iterable<Party> candidates, {
    int? excludingPartyId,
  }) {
    final input = raw.normalized();
    final matches = <PartyDuplicateMatch>[];
    for (final candidate in candidates) {
      if (candidate.id == excludingPartyId) {
        continue;
      }
      final existing = candidate.details.normalized();
      final reasons = <PartyDuplicateReason>{};
      if (input.gstin != null && input.gstin == existing.gstin) {
        reasons.add(PartyDuplicateReason.exactGstin);
      }
      if (input.mobileNumber != null &&
          input.mobileNumber == existing.mobileNumber) {
        reasons.add(PartyDuplicateReason.exactMobile);
      }
      if (nameSimilarity.isStrongMatch(input.partyName, existing.partyName)) {
        reasons.add(PartyDuplicateReason.similarName);
      }
      if (reasons.isNotEmpty) {
        matches.add(PartyDuplicateMatch(party: candidate, reasons: reasons));
      }
    }
    return matches;
  }
}
