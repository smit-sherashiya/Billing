class ExactRate {
  const ExactRate._(this.paisePerMetre);

  final int paisePerMetre;

  factory ExactRate.parse(String raw) {
    final value = raw.trim();
    if (!RegExp(r'^[0-9]+(?:\.[0-9]{1,2})?$').hasMatch(value)) {
      throw const FormatException(
        'Rate must be a positive number with at most two decimal places.',
      );
    }
    final parts = value.split('.');
    final whole = int.parse(parts.first);
    final fraction = parts.length == 1
        ? 0
        : int.parse(parts.last.padRight(2, '0'));
    final paise = whole * 100 + fraction;
    if (paise <= 0) {
      throw const FormatException('Rate must be greater than zero.');
    }
    return ExactRate._(paise);
  }

  factory ExactRate.fromPaise(int paise) {
    if (paise <= 0) throw ArgumentError.value(paise, 'paise');
    return ExactRate._(paise);
  }

  String get formatted => formatPaise(paisePerMetre);
}

class BillCalculation {
  const BillCalculation({
    required this.taxableAmountPaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.igstPaise,
    required this.preRoundTotalPaise,
    required this.roundOffPaise,
    required this.finalAmountPaise,
    required this.amountInWords,
    required this.saleAverageRateMillis,
  });

  final int taxableAmountPaise;
  final int cgstPaise;
  final int sgstPaise;
  final int igstPaise;
  final int preRoundTotalPaise;
  final int roundOffPaise;
  final int finalAmountPaise;
  final String amountInWords;
  final int saleAverageRateMillis;

  int get totalTaxPaise => cgstPaise + sgstPaise + igstPaise;
  bool get isInterstate => igstPaise != 0;
}

class BillCalculator {
  const BillCalculator();

  BillCalculation calculate({
    required int totalMetresHundredths,
    required int ratePaisePerMetre,
    required int gstRateBasisPoints,
    required String sellerStateCode,
    required String placeOfSupplyStateCode,
  }) {
    if (totalMetresHundredths <= 0) {
      throw ArgumentError.value(totalMetresHundredths, 'totalMetresHundredths');
    }
    if (ratePaisePerMetre <= 0) {
      throw ArgumentError.value(ratePaisePerMetre, 'ratePaisePerMetre');
    }
    if (gstRateBasisPoints < 0 || gstRateBasisPoints > 10000) {
      throw ArgumentError.value(gstRateBasisPoints, 'gstRateBasisPoints');
    }
    if (!_validStateCode(sellerStateCode) ||
        !_validStateCode(placeOfSupplyStateCode)) {
      throw const FormatException(
        'Seller and Place of Supply state codes must contain two digits.',
      );
    }

    final taxable = _roundHalfUp(
      totalMetresHundredths * ratePaisePerMetre,
      100,
    );
    var cgst = 0;
    var sgst = 0;
    var igst = 0;
    if (sellerStateCode == placeOfSupplyStateCode) {
      // Each equal half is rounded independently to paise. Total GST is the
      // exact sum of these two displayed components.
      cgst = _roundHalfUp(taxable * gstRateBasisPoints, 20000);
      sgst = _roundHalfUp(taxable * gstRateBasisPoints, 20000);
    } else {
      igst = _roundHalfUp(taxable * gstRateBasisPoints, 10000);
    }
    final preRound = taxable + cgst + sgst + igst;
    final finalAmount = _roundHalfUp(preRound, 100) * 100;
    final roundOff = finalAmount - preRound;
    final averageMillis = _roundHalfUp(
      finalAmount * 1000,
      totalMetresHundredths,
    );

    return BillCalculation(
      taxableAmountPaise: taxable,
      cgstPaise: cgst,
      sgstPaise: sgst,
      igstPaise: igst,
      preRoundTotalPaise: preRound,
      roundOffPaise: roundOff,
      finalAmountPaise: finalAmount,
      amountInWords: IndianAmountInWords.convert(finalAmount ~/ 100),
      saleAverageRateMillis: averageMillis,
    );
  }

  static int _roundHalfUp(int numerator, int denominator) {
    if (numerator < 0 || denominator <= 0) {
      throw ArgumentError('Half-up rounding expects non-negative values.');
    }
    return (numerator + denominator ~/ 2) ~/ denominator;
  }

  static bool _validStateCode(String value) =>
      RegExp(r'^[0-9]{2}$').hasMatch(value);
}

class IndianAmountInWords {
  const IndianAmountInWords._();

  static const _ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const _tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static String convert(int rupees) {
    if (rupees < 0 || rupees > 999999999999) {
      throw ArgumentError.value(rupees, 'rupees');
    }
    if (rupees == 0) return 'Zero Only';
    final parts = <String>[];
    var remaining = rupees;
    void take(int divisor, String label) {
      final value = remaining ~/ divisor;
      if (value == 0) return;
      parts.add('${_underThousand(value)} $label');
      remaining %= divisor;
    }

    take(10000000, 'Crore');
    take(100000, 'Lakh');
    take(1000, 'Thousand');
    if (remaining > 0) parts.add(_underThousand(remaining));
    return '${parts.join(' ')} Only';
  }

  static String _underThousand(int value) {
    final words = <String>[];
    if (value >= 100) {
      words.add('${_ones[value ~/ 100]} Hundred');
      value %= 100;
    }
    if (value >= 20) {
      words.add(_tens[value ~/ 10]);
      value %= 10;
    }
    if (value > 0) words.add(_ones[value]);
    return words.join(' ');
  }
}

String formatPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final absolute = paise.abs();
  return '$sign${absolute ~/ 100}.${(absolute % 100).toString().padLeft(2, '0')}';
}

String formatIndianPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final absolute = paise.abs();
  final whole = (absolute ~/ 100).toString();
  final grouped = whole.length <= 3
      ? whole
      : '${_groupIndianDigits(whole.substring(0, whole.length - 3))},'
            '${whole.substring(whole.length - 3)}';
  return '$sign$grouped.${(absolute % 100).toString().padLeft(2, '0')}';
}

String _groupIndianDigits(String digits) {
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 2) {
    final start = end - 2 < 0 ? 0 : end - 2;
    groups.add(digits.substring(start, end));
  }
  return groups.reversed.join(',');
}

String formatMilliRate(int millis) {
  final whole = millis ~/ 1000;
  final fraction = (millis % 1000).toString().padLeft(3, '0');
  return '$whole.${fraction.replaceFirst(RegExp(r'0+$'), '')}'.replaceFirst(
    RegExp(r'\.$'),
    '',
  );
}
