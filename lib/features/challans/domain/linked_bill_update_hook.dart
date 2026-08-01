import 'challan.dart';

class LinkedBillUpdateOutcome {
  const LinkedBillUpdateOutcome({required this.billUpdated, this.pdfError});

  final bool billUpdated;
  final Object? pdfError;
}

abstract interface class LinkedBillUpdateHook {
  Future<LinkedBillUpdateOutcome> onChallanEdited(Challan challan);
}

class NoOpLinkedBillUpdateHook implements LinkedBillUpdateHook {
  const NoOpLinkedBillUpdateHook();

  @override
  Future<LinkedBillUpdateOutcome> onChallanEdited(Challan challan) async {
    return const LinkedBillUpdateOutcome(billUpdated: false);
  }
}
