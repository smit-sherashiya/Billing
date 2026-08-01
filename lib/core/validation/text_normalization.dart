class TextNormalization {
  static String requiredText(String value) => value.trim();

  static String? optionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String? optionalUppercase(String? value) =>
      optionalText(value)?.toUpperCase();

  static String normalizedName(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  static String searchKey(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  static String? digitsOnly(String? value) {
    final cleaned = optionalText(value)?.replaceAll(RegExp(r'[\s-]+'), '');
    return cleaned == null || cleaned.isEmpty ? null : cleaned;
  }
}

class StrongNameSimilarity {
  const StrongNameSimilarity({this.threshold = 0.86});

  final double threshold;

  bool isStrongMatch(String first, String second) {
    final a = TextNormalization.normalizedName(first);
    final b = TextNormalization.normalizedName(second);
    if (a.isEmpty || b.isEmpty) {
      return false;
    }
    if (a == b) {
      return true;
    }
    if (a.length < 5 || b.length < 5) {
      return false;
    }
    final distance = _levenshtein(a, b);
    final longest = a.length > b.length ? a.length : b.length;
    return 1 - (distance / longest) >= threshold;
  }

  int _levenshtein(String first, String second) {
    var previous = List<int>.generate(second.length + 1, (index) => index);
    for (var i = 0; i < first.length; i++) {
      final current = <int>[i + 1];
      for (var j = 0; j < second.length; j++) {
        final insertion = current[j] + 1;
        final deletion = previous[j + 1] + 1;
        final substitution = previous[j] + (first[i] == second[j] ? 0 : 1);
        current.add(
          insertion < deletion
              ? (insertion < substitution ? insertion : substitution)
              : (deletion < substitution ? deletion : substitution),
        );
      }
      previous = current;
    }
    return previous.last;
  }
}
