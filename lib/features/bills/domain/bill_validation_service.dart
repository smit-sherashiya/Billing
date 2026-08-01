import 'bill.dart';

class BillValidationService {
  const BillValidationService();

  static const int maximumDueDays = 3650;
  static const int maximumRemarkLength = 500;

  Map<String, String> validateDraft(BillDraft draft) {
    final errors = <String, String>{};
    if (draft.dueDays < 0 || draft.dueDays > maximumDueDays) {
      errors['dueDays'] = 'Due Days must be between 0 and $maximumDueDays.';
    }
    final state = draft.placeOfSupplyState.trim();
    final stateCode = draft.placeOfSupplyStateCode.trim();
    if (state.isEmpty) {
      errors['placeOfSupplyState'] = 'Place of Supply state is required.';
    }
    if (!RegExp(r'^[0-9]{2}$').hasMatch(stateCode)) {
      errors['placeOfSupplyStateCode'] =
          'Place of Supply state code must contain two digits.';
    }
    if ((draft.remark?.trim().length ?? 0) > maximumRemarkLength) {
      errors['remark'] =
          'Bill Remark must not exceed $maximumRemarkLength characters.';
    }
    return errors;
  }

  Map<String, String> validateForFinalisation(BillDraft draft) {
    final errors = validateDraft(draft);
    if (draft.rate == null) {
      errors['rate'] = 'Rate is required before finalising the Bill.';
    }
    return errors;
  }
}

class BillValidationException implements Exception {
  const BillValidationException(this.errors);

  final Map<String, String> errors;

  @override
  String toString() => 'Bill validation failed.';
}
