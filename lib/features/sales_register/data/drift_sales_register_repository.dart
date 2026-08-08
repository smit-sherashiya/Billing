import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../bills/domain/bill.dart';
import '../../challans/domain/challan.dart';
import '../domain/sales_register_repository.dart';
import '../domain/sales_register_row.dart';

class DriftSalesRegisterRepository implements SalesRegisterRepository {
  DriftSalesRegisterRepository(this._database);

  final AppDatabase _database;

  static final _eligibleStatuses = <String>[
    BillStatus.finalised.storageValue,
    BillStatus.cancelled.storageValue,
  ];

  @override
  Future<List<String>> listAvailableFinancialYears() async {
    final query = _database.selectOnly(_database.bills, distinct: true)
      ..addColumns([_database.bills.financialYear])
      ..where(_database.bills.status.isIn(_eligibleStatuses))
      ..orderBy([OrderingTerm.desc(_database.bills.financialYear)]);
    final rows = await query.get();
    return rows
        .map((row) => row.read(_database.bills.financialYear))
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  Future<int> countEligibleBills(String financialYear) async {
    final count = _database.bills.id.count();
    final query = _database.selectOnly(_database.bills)
      ..addColumns([count])
      ..where(
        _database.bills.financialYear.equals(financialYear) &
            _database.bills.status.isIn(_eligibleStatuses),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Future<List<SalesRegisterRow>> listEligibleBills(String financialYear) async {
    final rows =
        await (_database.select(_database.bills)
              ..where(
                (bill) =>
                    bill.financialYear.equals(financialYear) &
                    bill.status.isIn(_eligibleStatuses),
              )
              ..orderBy([(bill) => OrderingTerm.asc(bill.documentNumber)]))
            .get();
    return rows.map(_map).toList(growable: false);
  }

  SalesRegisterRow _map(BillRow row) {
    final party = PartySnapshot.fromJson(_decode(row.partySnapshotJson));
    final company = CompanySnapshot.fromJson(_decode(row.companySnapshotJson));
    final quality = QualitySnapshot.fromJson(_decode(row.qualitySnapshotJson));
    return SalesRegisterRow(
      billId: row.id,
      financialYear: row.financialYear,
      billNumber: row.documentNumber,
      billDate: row.billDate,
      partyName: party.partyName,
      partyGstin: party.gstin,
      totalTaka: row.totalTaka,
      totalMetresHundredths: row.totalMetresHundredths,
      unit: quality.unit,
      ratePaisePerUnit: row.ratePaisePerMetre,
      taxableAmountPaise: row.taxableAmountPaise,
      cgstPaise: row.cgstPaise,
      sgstPaise: row.sgstPaise,
      igstPaise: row.igstPaise,
      finalAmountPaise: row.finalAmountPaise,
      status: row.status == BillStatus.cancelled.storageValue
          ? SalesRegisterBillStatus.cancelled
          : SalesRegisterBillStatus.finalised,
      // Sales Register Remark is an independent internal field. v1.0 has no
      // persisted source for it yet, so never substitute a document Remark.
      remark: null,
      gstRateBasisPoints: quality.gstRateBasisPoints,
      sellerStateCode: company.stateCode,
      placeOfSupplyStateCode: row.placeOfSupplyStateCode,
    );
  }

  Map<String, Object?> _decode(String value) =>
      (jsonDecode(value) as Map).cast<String, Object?>();
}
