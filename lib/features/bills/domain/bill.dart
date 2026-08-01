import 'dart:convert';

import '../../challans/domain/challan.dart';
import 'bill_calculator.dart';

enum BillStatus {
  draft('draft', 'Bill Draft'),
  finalised('finalised', 'Billed'),
  cancelled('cancelled', 'Bill Cancelled');

  const BillStatus(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static BillStatus fromStorage(String value) => values.firstWhere(
    (status) => status.storageValue == value,
    orElse: () => throw FormatException('Unknown Bill status: $value'),
  );
}

class BillDraft {
  const BillDraft({
    required this.billDate,
    required this.supplyDate,
    required this.dueDays,
    required this.placeOfSupplyState,
    required this.placeOfSupplyStateCode,
    this.rate,
    this.remark,
  });

  final DateTime billDate;
  final DateTime supplyDate;
  final int dueDays;
  final ExactRate? rate;
  final String placeOfSupplyState;
  final String placeOfSupplyStateCode;
  final String? remark;

  DateTime get dueDate {
    final date = DateTime.utc(billDate.year, billDate.month, billDate.day);
    return date.add(Duration(days: dueDays));
  }

  BillDraft normalized() => BillDraft(
    billDate: DateTime.utc(billDate.year, billDate.month, billDate.day),
    supplyDate: DateTime.utc(supplyDate.year, supplyDate.month, supplyDate.day),
    dueDays: dueDays,
    rate: rate,
    placeOfSupplyState: placeOfSupplyState.trim(),
    placeOfSupplyStateCode: placeOfSupplyStateCode.trim(),
    remark: _clean(remark),
  );
}

class Bill {
  const Bill({
    required this.id,
    required this.challanId,
    required this.financialYear,
    required this.documentNumber,
    required this.status,
    required this.currentRevision,
    required this.company,
    required this.partyId,
    required this.party,
    required this.broker,
    required this.quality,
    required this.challanDate,
    required this.totalTaka,
    required this.totalMetresHundredths,
    required this.billDate,
    required this.supplyDate,
    required this.dueDays,
    required this.dueDate,
    required this.placeOfSupplyState,
    required this.placeOfSupplyStateCode,
    required this.createdAt,
    required this.updatedAt,
    this.rate,
    this.remark,
    this.calculation,
    this.cancellationReason,
    this.finalisedAt,
    this.currentPdfPath,
  });

  final int id;
  final int challanId;
  final String financialYear;
  final int documentNumber;
  final BillStatus status;
  final int currentRevision;
  final CompanySnapshot company;
  final int? partyId;
  final PartySnapshot party;
  final BrokerSnapshot broker;
  final QualitySnapshot quality;
  final DateTime challanDate;
  final int totalTaka;
  final int totalMetresHundredths;
  final DateTime billDate;
  final DateTime supplyDate;
  final int dueDays;
  final DateTime dueDate;
  final ExactRate? rate;
  final String placeOfSupplyState;
  final String placeOfSupplyStateCode;
  final String? remark;
  final BillCalculation? calculation;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? finalisedAt;
  final String? currentPdfPath;

  String get totalMetresFormatted => _formatHundredths(totalMetresHundredths);
  bool get isDraft => status == BillStatus.draft;
  bool get canEdit => status != BillStatus.cancelled;
  bool get canCancel => status != BillStatus.cancelled;

  Map<String, Object?> toSnapshotJson() => {
    'id': id,
    'challanId': challanId,
    'financialYear': financialYear,
    'documentNumber': documentNumber,
    'status': status.storageValue,
    'currentRevision': currentRevision,
    'company': company.toJson(),
    'partyId': partyId,
    'party': party.toJson(),
    'brokerId': broker.brokerId,
    'brokerName': broker.brokerName,
    'quality': quality.toJson(),
    'challanDate': challanDate.toIso8601String(),
    'totalTaka': totalTaka,
    'totalMetresHundredths': totalMetresHundredths,
    'billDate': billDate.toIso8601String(),
    'supplyDate': supplyDate.toIso8601String(),
    'dueDays': dueDays,
    'dueDate': dueDate.toIso8601String(),
    'ratePaisePerMetre': rate?.paisePerMetre,
    'placeOfSupplyState': placeOfSupplyState,
    'placeOfSupplyStateCode': placeOfSupplyStateCode,
    'remark': remark,
    'taxableAmountPaise': calculation?.taxableAmountPaise,
    'cgstPaise': calculation?.cgstPaise,
    'sgstPaise': calculation?.sgstPaise,
    'igstPaise': calculation?.igstPaise,
    'preRoundTotalPaise': calculation?.preRoundTotalPaise,
    'roundOffPaise': calculation?.roundOffPaise,
    'finalAmountPaise': calculation?.finalAmountPaise,
    'amountInWords': calculation?.amountInWords,
    'saleAverageRateMillis': calculation?.saleAverageRateMillis,
    'cancellationReason': cancellationReason,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'finalisedAt': finalisedAt?.toIso8601String(),
  };

  String encodedSnapshot() => jsonEncode(toSnapshotJson());
}

class BillRevision {
  const BillRevision({
    required this.revisionNumber,
    required this.eventType,
    required this.snapshotJson,
    required this.createdAt,
  });

  final int revisionNumber;
  final String eventType;
  final String snapshotJson;
  final DateTime createdAt;
}

class BillPdfRecord {
  const BillPdfRecord({
    required this.filePath,
    required this.contentSha256,
    required this.revisionNumber,
    required this.createdAt,
  });

  final String filePath;
  final String contentSha256;
  final int revisionNumber;
  final DateTime createdAt;
}

String? _clean(String? value) {
  final clean = value?.trim();
  return clean == null || clean.isEmpty ? null : clean;
}

String _formatHundredths(int value) {
  final whole = value ~/ 100;
  final fraction = value % 100;
  if (fraction == 0) return '$whole';
  if (fraction % 10 == 0) return '$whole.${fraction ~/ 10}';
  return '$whole.${fraction.toString().padLeft(2, '0')}';
}
