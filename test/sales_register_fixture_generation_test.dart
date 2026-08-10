import 'dart:io';

import 'package:dreamt_billing/features/sales_register/data/xlsx_sales_register_workbook_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sales_register_test_data.dart';

void main() {
  test('generate representative Phase 5 Sales Register fixture', () async {
    final rows = [
      salesRegisterRow(
        billId: 1,
        billNumber: 1,
        totalMetresHundredths: 297050,
        ratePaisePerUnit: 2650,
        remark: 'Handle with care',
      ),
      salesRegisterRow(
        billId: 2,
        billNumber: 2,
        partyName:
            'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT',
        totalTaka: 17,
        totalMetresHundredths: 123456,
        ratePaisePerUnit: 2675,
        status: SalesRegisterBillStatus.cancelled,
        remark:
            'Cancelled after client confirmation. This sample Sales Register '
            'Remark verifies '
            'readable wrapping without clipping in the '
            'exported yearly Sales Register.',
      ),
    ];
    final bytes = const XlsxSalesRegisterWorkbookService().generate(rows);
    final output = Directory('output/excel');
    await output.create(recursive: true);
    final file = File(
      '${output.path}/SpeedyBill_Sales_Register_2026-27_2026-08-09.xlsx',
    );
    await file.writeAsBytes(bytes, flush: true);

    final reopened = Excel.decodeBytes(await file.readAsBytes());
    expect(reopened.tables.keys, ['Sales Register']);
    expect(reopened['Sales Register'].maxColumns, 14);
    expect(reopened['Sales Register'].maxRows, 4);
  });
}
