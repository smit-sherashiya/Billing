import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:dreamt_billing/features/sales_register/data/xlsx_sales_register_workbook_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:excel_community/excel_community.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

import 'helpers/sales_register_test_data.dart';

void main() {
  const service = XlsxSalesRegisterWorkbookService();

  test('workbook has one exact worksheet and the confirmed 14 columns', () {
    final bytes = service.generate([salesRegisterRow()]);
    final excel = Excel.decodeBytes(bytes);

    expect(excel.tables.keys, [XlsxSalesRegisterWorkbookService.sheetName]);
    final sheet = excel[XlsxSalesRegisterWorkbookService.sheetName];
    expect(sheet.maxColumns, 14);
    expect(
      _value(sheet, 'A1').toString(),
      XlsxSalesRegisterWorkbookService.gstContext,
    );
    expect(
      sheet.rows[1].map((cell) => cell!.value.toString()).toList(),
      salesRegisterHeadings,
    );
    expect(salesRegisterHeadings, const [
      'Sr. No.',
      'Bill No.',
      'Bill Date',
      'Party Name',
      'Party GSTIN',
      'Total Taka',
      'Total Metres',
      'Unit',
      'Rate',
      'Taxable Amount',
      'CGST Amount',
      'SGST Amount',
      'Bill Amount',
      'Remark',
    ]);
  });

  test(
    'rows use typed date/numeric cells, Bill ordering and sequential serials',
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

      expect(_value(sheet, 'A3'), const IntCellValue(1));
      expect(_value(sheet, 'A4'), const IntCellValue(2));
      expect(_value(sheet, 'B3'), const IntCellValue(2));
      expect(_value(sheet, 'B4'), const IntCellValue(9));
      expect(_value(sheet, 'C3'), isA<DateCellValue>());
      expect(_value(sheet, 'D3'), isA<TextCellValue>());
      expect(_value(sheet, 'E3'), isA<TextCellValue>());
      expect(_value(sheet, 'F3'), isA<IntCellValue>());
      expect(_value(sheet, 'G3'), isA<DoubleCellValue>());
      expect(_value(sheet, 'H3'), isA<TextCellValue>());
      expect(_value(sheet, 'N3'), isA<TextCellValue>());
      for (final address in ['I3', 'J3', 'K3', 'L3', 'M3']) {
        expect(
          _value(sheet, address),
          anyOf(isA<IntCellValue>(), isA<DoubleCellValue>()),
        );
      }

      final worksheet = _worksheetDocument(_archive(bytes));
      expect(_cell(worksheet, 'C3').getAttribute('t'), isNull);
      for (final address in ['F3', 'G3', 'I3', 'J3', 'K3', 'L3', 'M3']) {
        expect(_cell(worksheet, address).getAttribute('t'), isNull);
      }
    },
  );

  test(
    'all persisted values and GST amounts export without row percentages',
    () {
      final row = salesRegisterRow(
        totalMetresHundredths: 123456,
        ratePaisePerUnit: 2675,
        partyGstin: '24ABCDE1234F1Z5',
        unit: 'MTR',
        remark: 'Checked by accounts',
      );
      final sheet = Excel.decodeBytes(
        service.generate([row]),
      )[XlsxSalesRegisterWorkbookService.sheetName];

      expect(_value(sheet, 'B3'), IntCellValue(row.billNumber));
      expect(_value(sheet, 'E3').toString(), '24ABCDE1234F1Z5');
      expect((_value(sheet, 'G3') as DoubleCellValue).value, 1234.56);
      expect(_value(sheet, 'H3').toString(), 'MTR');
      expect((_value(sheet, 'I3') as DoubleCellValue).value, 26.75);
      expect(_number(_value(sheet, 'J3')), row.taxableAmountPaise! / 100);
      expect(_number(_value(sheet, 'K3')), row.cgstPaise! / 100);
      expect(_number(_value(sheet, 'L3')), row.sgstPaise! / 100);
      expect(_number(_value(sheet, 'M3')), row.finalAmountPaise! / 100);
      expect(_value(sheet, 'N3').toString(), 'Checked by accounts');
    },
  );

  test(
    'worksheet is valid XML with schema-ordered controls and full range',
    () {
      final bytes = service.generate([salesRegisterRow()]);
      final archive = _archive(bytes);
      final worksheet = _worksheetDocument(archive);
      final childNames = worksheet.rootElement.children
          .whereType<XmlElement>()
          .map((element) => element.name.local)
          .toList();

      expect(childNames, [
        'dimension',
        'sheetViews',
        'sheetFormatPr',
        'cols',
        'sheetData',
        'autoFilter',
        'mergeCells',
        'pageMargins',
      ]);
      expect(
        worksheet.findAllElements('dimension').single.getAttribute('ref'),
        'A1:N3',
      );
      expect(
        worksheet.findAllElements('pane').single.getAttribute('state'),
        'frozen',
      );
      expect(
        worksheet.findAllElements('pane').single.getAttribute('ySplit'),
        '2',
      );
      expect(
        worksheet.findAllElements('autoFilter').single.getAttribute('ref'),
        'A2:N3',
      );
    },
  );

  test('date and every business numeric value have two-decimal formats', () {
    final sheet = Excel.decodeBytes(
      service.generate([salesRegisterRow()]),
    )[XlsxSalesRegisterWorkbookService.sheetName];

    expect(
      sheet
          .cell(CellIndex.indexByString('C3'))
          .cellStyle!
          .numberFormat
          .formatCode,
      'dd/mm/yyyy',
    );
    for (final address in ['F3', 'G3', 'I3', 'J3', 'K3', 'L3', 'M3']) {
      expect(
        sheet
            .cell(CellIndex.indexByString(address))
            .cellStyle!
            .numberFormat
            .formatCode,
        contains('0.00'),
      );
    }
  });

  test('cancelled rows retain values and the confirmed warning style', () {
    final row = salesRegisterRow(
      status: SalesRegisterBillStatus.cancelled,
      totalMetresHundredths: 98765,
      ratePaisePerUnit: 3125,
    );
    final sheet = Excel.decodeBytes(
      service.generate([row]),
    )[XlsxSalesRegisterWorkbookService.sheetName];

    expect((_value(sheet, 'G3') as DoubleCellValue).value, 987.65);
    expect((_value(sheet, 'I3') as DoubleCellValue).value, 31.25);
    expect(_number(_value(sheet, 'M3')), row.finalAmountPaise! / 100);
    expect(
      sheet.cell(CellIndex.indexByString('A3')).cellStyle!.backgroundColor,
      isNot(ExcelColor.white),
    );
  });

  test(
    'user text is escaped and XML-invalid controls cannot corrupt parts',
    () {
      final bytes = service.generate([
        salesRegisterRow(
          partyName: 'A&B <Loom> "quoted" \u0001 😀',
          partyGstin: "24A&B<C>'\u0000",
          unit: 'M&TR <roll>\u000B',
          remark: 'Accounts & audit <note> \u0002',
        ),
      ]);
      final archive = _archive(bytes);

      for (final file in archive.files.where(
        (file) =>
            file.isFile &&
            (file.name.endsWith('.xml') || file.name.endsWith('.rels')),
      )) {
        expect(
          () => XmlDocument.parse(utf8.decode(file.content)),
          returnsNormally,
          reason: file.name,
        );
      }
      final sharedStrings = utf8.decode(
        archive.findFile('xl/sharedStrings.xml')!.content,
      );
      expect(sharedStrings, contains('A&amp;B &lt;Loom>'));
      expect(sharedStrings, isNot(contains('\u0001')));
      expect(sharedStrings, isNot(contains('\u0000')));
      expect(sharedStrings, isNot(contains('\u000B')));

      final sheet = Excel.decodeBytes(
        bytes,
      )[XlsxSalesRegisterWorkbookService.sheetName];
      expect(_value(sheet, 'D3').toString(), 'A&B <Loom> "quoted"  😀');
      expect(_value(sheet, 'E3').toString(), "24A&B<C>'");
      expect(_value(sheet, 'H3').toString(), 'M&TR <roll>');
      expect(_value(sheet, 'N3').toString(), 'Accounts & audit <note> ');
    },
  );

  test('workbook contains no formulas, hidden sheets or extra worksheets', () {
    final bytes = service.generate([salesRegisterRow()]);
    final archive = _archive(bytes);
    final worksheetFiles = archive.files.where(
      (file) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(file.name),
    );
    final workbookXml = utf8.decode(
      archive.findFile('xl/workbook.xml')!.content,
    );

    expect(worksheetFiles, hasLength(1));
    expect(_worksheetDocument(archive).findAllElements('f'), isEmpty);
    expect(workbookXml, isNot(contains('state="hidden"')));
    expect(workbookXml, contains('name="Sales Register"'));
  });

  test('operator profile photos are never part of the Sales Register', () {
    final archive = _archive(service.generate([salesRegisterRow()]));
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

Archive _archive(List<int> bytes) => ZipDecoder().decodeBytes(bytes);

XmlDocument _worksheetDocument(Archive archive) => XmlDocument.parse(
  utf8.decode(archive.findFile('xl/worksheets/sheet1.xml')!.content),
);

XmlElement _cell(XmlDocument worksheet, String address) => worksheet
    .findAllElements('c')
    .singleWhere((cell) => cell.getAttribute('r') == address);
