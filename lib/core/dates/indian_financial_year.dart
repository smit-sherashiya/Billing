abstract final class IndianFinancialYear {
  static String fromDate(DateTime date) {
    final startYear = date.month >= DateTime.april ? date.year : date.year - 1;
    final endYear = ((startYear + 1) % 100).toString().padLeft(2, '0');
    return '$startYear-$endYear';
  }

  static bool containsDate(String financialYear, DateTime date) =>
      financialYear.trim() == fromDate(date);
}
