import 'sales_register_row.dart';

abstract interface class SalesRegisterRepository {
  Future<List<String>> listAvailableFinancialYears();

  Future<int> countEligibleBills(String financialYear);

  Future<List<SalesRegisterRow>> listEligibleBills(String financialYear);
}
