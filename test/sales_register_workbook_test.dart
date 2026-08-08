import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dreamt_billing/features/sales_register/data/xlsx_sales_register_workbook_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sales_register_test_data.dart';

void main() {
  const service = XlsxSalesRegisterWorkbookService();

  test('workbook has one exact worksheet and exact 14-column headings', () {
    final bytes = service.generate([salesRegisterRow()]);
    final excel = Excel.decodeBytes(bytes);

    expect(excel.tables.keys, [XlsxSalesRegisterWorkbookService.sheetName]);
    final sheet = excel[XlsxSalesRegisterWorkbookService.sheetName];
    expect(sheet.maxColumns, 14);
    expect(
      sheet.rows.first.map((cell) => cell!.value.toString()).toList(),
      salesRegisterHeadings,
    );
    expect(salesRegisterHeadings, isNot(contains('IGST Amount')));
    expect(salesRegisterHeadings, isNot(contains('Unit')));
    expect(
      salesRegisterHeadings.where(
        (heading) =>
            heading == 'CGST Percentage' || heading == 'SGST Percentage',
      ),
      isEmpty,
    );
  });

  test(
    'rows use correct cell types, ordering and sequential serial numbers',
    () {
      final bytes = service.generate([
        salesRegisterRow(billId: 1, billNumber: 2),
        salesRegisterRow(
          billId: 2,
          billNumber: 9,
          status: SalesRegisterBillStatus.cancelled,
        ),
      ]);
      final sheet = Excel.decodeBytes(
        bytes,
      )[XlsxSalesRegisterWorkbookService.sheetName];

      expect(_value(sheet, 'A2'), const IntCellValue(1));
      expect(_value(sheet, 'A3'), const IntCellValue(2));
      expect(_value(sheet, 'B2'), const IntCellValue(2));
      expect(_value(sheet, 'C2'), isA<DateCellValue>());
      expect(_value(sheet, 'D2'), isA<TextCellValue>());
      expect(_value(sheet, 'E2'), isA<TextCellValue>());
      expect(_value(sheet, 'F2'), isA<IntCellValue>());
      expect(_value(sheet, 'G2'), isA<DoubleCellValue>());
      expect(_value(sheet, 'H2'), isA<DoubleCellValue>());
      expect(_value(sheet, 'I2'), isA<DoubleCellValue>());
      expect(_value(sheet, 'M3').toString(), 'Cancelled');
    },
  );

  test('GSTIN text and persisted decimal values are preserved', () {
    final row = salesRegisterRow(
      totalMetresHundredths: 123456,
      ratePaisePerUnit: 2675,
      partyGstin: '24ABCDE1234F1Z5',
    );
    final sheet = Excel.decodeBytes(
      service.generate([row]),
    )[XlsxSalesRegisterWorkbookService.sheetName];

    expect(_value(sheet, 'E2'), isA<TextCellValue>());
    expect(_value(sheet, 'E2').toString(), '24ABCDE1234F1Z5');
    expect((_value(sheet, 'G2') as DoubleCellValue).value, 1234.56);
    expect((_value(sheet, 'H2') as DoubleCellValue).value, 26.75);
    expect(
      (_value(sheet, 'I2') as DoubleCellValue).value,
      row.taxableAmountPaise! / 100,
    );
    expect(_number(_value(sheet, 'L2')), row.finalAmountPaise! / 100);
  });

  test('date and decimal formats, filters and frozen header are present', () {
    final bytes = service.generate([salesRegisterRow()]);
    final sheet = Excel.decodeBytes(
      bytes,
    )[XlsxSalesRegisterWorkbookService.sheetName];

    expect(
      sheet
          .cell(CellIndex.indexByString('C2'))
          .cellStyle!
          .numberFormat
          .formatCode,
      'dd/mm/yyyy',
    );
    for (final address in ['G2', 'H2', 'I2', 'J2', 'K2', 'L2']) {
      expect(
        sheet
            .cell(CellIndex.indexByString(address))
            .cellStyle!
            .numberFormat
            .formatCode,
        contains('0.00'),
      );
    }

    final archive = ZipDecoder().decodeBytes(bytes);
    final worksheetXml = _worksheetXml(archive);
    expect(worksheetXml, contains('ySplit="1"'));
    expect(worksheetXml, contains('state="frozen"'));
    expect(worksheetXml, contains('<autoFilter ref="A1:N2"/>'));
  });

  test('cancelled row retains values and has a subtle warning style', () {
    final row = salesRegisterRow(
      status: SalesRegisterBillStatus.cancelled,
      totalMetresHundredths: 98765,
      ratePaisePerUnit: 3125,
    );
    final sheet = Excel.decodeBytes(
      service.generate([row]),
    )[XlsxSalesRegisterWorkbookService.sheetName];

    expect((_value(sheet, 'G2') as DoubleCellValue).value, 987.65);
    expect((_value(sheet, 'H2') as DoubleCellValue).value, 31.25);
    expect(_number(_value(sheet, 'L2')), row.finalAmountPaise! / 100);
    expect(
      sheet.cell(CellIndex.indexByString('A2')).cellStyle!.backgroundColor,
      isNot(ExcelColor.white),
    );
  });

  test('workbook contains no formulas, hidden sheets or extra worksheets', () {
    final bytes = service.generate([salesRegisterRow()]);
    final archive = ZipDecoder().decodeBytes(bytes);
    final worksheetFiles = archive.files.where(
      (file) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(file.name),
    );
    final workbookXml = utf8.decode(
      archive.findFile('xl/workbook.xml')!.content,
    );

    expect(worksheetFiles, hasLength(1));
    expect(_worksheetXml(archive), isNot(contains('<f')));
    expect(workbookXml, isNot(contains('state="hidden"')));
    expect(workbookXml, contains('name="Sales Register"'));
  });

  test('operator profile photos are never part of the Sales Register', () {
    final archive = ZipDecoder().decodeBytes(
      service.generate([salesRegisterRow()]),
    );
    expect(
      archive.files.where((file) => file.name.startsWith('xl/media/')),
      isEmpty,
    );
  });
}

CellValue _value(Sheet sheet, String address) =>
    sheet.cell(CellIndex.indexByString(address)).value!;

num _number(CellValue value) => switch (value) {
  IntCellValue(:final value) => value,
  DoubleCellValue(:final value) => value,
  _ => throw StateError('Expected a numeric cell, got $value.'),
};

String _worksheetXml(Archive archive) {
  final file = archive.files.singleWhere(
    (item) =>
        item.isFile &&
        RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(item.name),
  );
  return utf8.decode(file.content);
}
