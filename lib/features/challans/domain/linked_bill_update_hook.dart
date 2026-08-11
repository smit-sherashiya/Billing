import 'challan.dart';

class LinkedBillUpdateOutcome {
  const LinkedBillUpdateOutcome({required this.billUpdated, this.pdfError});

  final bool billUpdated;
  final Object? pdfError;
}

abstract interface class LinkedBillUpdateHook {
  Future<LinkedBillUpdateOutcome> synchronizeForChallanEdit(Challan challan);

  Future<LinkedBillUpdateOutcome> regenerateAfterChallanEdit(Challan challan);

  Future<LinkedBillUpdateOutcome> regenerateAfterCancellation(Challan challan);
}

class NoOpLinkedBillUpdateHook implements LinkedBillUpdateHook {
  const NoOpLinkedBillUpdateHook();

  @override
  Future<LinkedBillUpdateOutcome> synchronizeForChallanEdit(
    Challan challan,
  ) async {
    return const LinkedBillUpdateOutcome(billUpdated: false);
  }

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterChallanEdit(
    Challan challan,
  ) async {
    return const LinkedBillUpdateOutcome(billUpdated: false);
  }

  @override
  Future<LinkedBillUpdateOutcome> regenerateAfterCancellation(
    Challan challan,
  ) async {
    return const LinkedBillUpdateOutcome(billUpdated: false);
  }
}
