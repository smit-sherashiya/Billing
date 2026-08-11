import 'dart:io';

import 'package:dreamt_billing/features/bills/data/local_bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/bill_test_data.dart';

void main() {
  test('generate Phase 4 Bill PDF verification fixtures', () async {
    final output = Directory('output/pdf/bills');
    await output.create(recursive: true);
    final service = LocalBillPdfService();
    final fixtures = {
      'bill_reference_same_state.pdf': testBill(),
      'bill_long_content.pdf': testBill(longContent: true),
      'bill_finalised_edited_r003.pdf': testBill(
        longContent: true,
        revision: 3,
      ),
      'bill_linked_challan_updated_r004.pdf': testBill(
        longContent: true,
        revision: 4,
      ),
      'bill_zero_due_days.pdf': testBill(dueDays: 0),
      'bill_month_end_due.pdf': testBill(
        billDate: DateTime.utc(2026, 1, 31),
        dueDays: 30,
      ),
      'bill_year_end_due.pdf': testBill(
        billDate: DateTime.utc(2026, 12, 31),
        dueDays: 1,
      ),
      'bill_leap_year_due.pdf': testBill(
        billDate: DateTime.utc(2028, 2, 28),
        dueDays: 1,
      ),
      'bill_positive_roundoff.pdf': testBill(
        totalMetresHundredths: 151,
        rate: '1.00',
      ),
      'bill_negative_roundoff.pdf': testBill(
        totalMetresHundredths: 149,
        rate: '1.00',
      ),
      'bill_missing_optional_fields.pdf': testBill(missingOptionalFields: true),
      'bill_cancelled.pdf': testBill(
        status: BillStatus.cancelled,
        cancellationReason: 'Cancelled fixture',
        revision: 3,
      ),
    };
    for (final entry in fixtures.entries) {
      final bytes = await service.buildPdf(entry.value);
      await File(
        '${output.path}/${entry.key}',
      ).writeAsBytes(bytes, flush: true);
    }
    final withoutCopyLabels = await LocalBillPdfService(
      copyLabelsEnabledLoader: () async => false,
    ).buildPdf(testBill());
    await File(
      '${output.path}/bill_copy_labels_disabled.pdf',
    ).writeAsBytes(withoutCopyLabels, flush: true);
    expect(
      output.listSync().whereType<File>().where((file) {
        return file.path.toLowerCase().endsWith('.pdf');
      }),
      hasLength(greaterThanOrEqualTo(5)),
    );
  });
}
