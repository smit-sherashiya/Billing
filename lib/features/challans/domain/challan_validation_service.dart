import '../../../core/dates/indian_financial_year.dart';
import 'challan.dart';

class ChallanValidationService {
  static const maximumTakaEntries = 48;
  static const maximumRemarksLength = 180;
  static final _financialYearPattern = RegExp(r'^[0-9]{4}-[0-9]{2}$');

  Map<String, String> validate(ChallanDraft draft) {
    final errors = <String, String>{};
    if (!_financialYearPattern.hasMatch(draft.financialYear)) {
      errors['financialYear'] = 'A configured financial year is required.';
    } else if (!IndianFinancialYear.containsDate(
      draft.financialYear,
      draft.challanDate,
    )) {
      errors['challanDate'] =
          'Challan Date must remain within FY ${draft.financialYear}.';
    }
    if (draft.partyId <= 0 || draft.party.partyName.trim().isEmpty) {
      errors['party'] = 'Select a party.';
    }
    if (draft.quality.qualityId <= 0 ||
        draft.quality.qualityName.trim().isEmpty) {
      errors['quality'] = 'Select a quality from Quality Master.';
    }
    if (draft.declaration != null && draft.declaration!.trim().isEmpty) {
      errors['declaration'] = 'Declaration is required.';
    }
    final remarks = draft.remarks?.trim();
    if (remarks != null && remarks.length > maximumRemarksLength) {
      errors['remarks'] =
          'Remark must be $maximumRemarksLength characters or fewer.';
    }
    if (draft.takaEntries.isEmpty) {
      errors['takaEntries'] = 'Add at least one Taka entry.';
    } else if (draft.takaEntries.length > maximumTakaEntries) {
      errors['takaEntries'] =
          'A Challan can contain at most $maximumTakaEntries Taka entries.';
    }
    final seen = <String>{};
    for (var index = 0; index < draft.takaEntries.length; index++) {
      final entry = draft.takaEntries[index];
      final field = 'taka.$index';
      if (entry.takaNumber.trim().isEmpty) {
        errors[field] = 'Taka number is required.';
      } else if (!seen.add(entry.normalizedTakaNumber)) {
        errors[field] = 'Duplicate Taka number.';
      }
      if (entry.metres.hundredths <= 0) {
        errors['metres.$index'] = 'Metres must be greater than zero.';
      }
    }
    return errors;
  }
}

class ChallanValidationException implements Exception {
  const ChallanValidationException(this.errors);

  final Map<String, String> errors;
}
