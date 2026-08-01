import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel_community/excel_community.dart';

import '../domain/sales_register_row.dart';
import '../domain/sales_register_workbook_service.dart';

class XlsxSalesRegisterWorkbookService implements SalesRegisterWorkbookService {
  const XlsxSalesRegisterWorkbookService();

  static const sheetName = 'Sales Register';
  static const _dateFormat = 'dd/mm/yyyy';
  static const _decimalFormat = '#,##0.00';
  static const _currencyFormat = r'[$₹-en-IN]#,##0.00';

  @override
  Uint8List generate(List<SalesRegisterRow> rows) {
    if (rows.isEmpty) {
      throw ArgumentError.value(rows, 'rows', 'Cannot create an empty export.');
    }
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet()!;
    excel.rename(defaultSheet, sheetName);
    final sheet = excel[sheetName];
    sheet.setDefaultRowHeight(22);
    sheet.setRowHeight(0, 34);
    _setColumnWidths(sheet);

    final headerStyle = _headerStyle();
    for (var column = 0; column < salesRegisterHeadings.length; column++) {
      sheet.updateCell(
        _cell(column, 0),
        TextCellValue(salesRegisterHeadings[column]),
        cellStyle: headerStyle,
      );
    }

    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final rowIndex = index + 1;
      final cancelled = row.status == SalesRegisterBillStatus.cancelled;
      final values = <CellValue>[
        IntCellValue(index + 1),
        IntCellValue(row.billNumber),
        DateCellValue.fromDateTime(row.billDate),
        TextCellValue(row.partyName),
        TextCellValue(row.partyGstin ?? ''),
        IntCellValue(row.totalTaka),
        DoubleCellValue(row.totalMetresHundredths / 100),
        TextCellValue(row.unit),
        DoubleCellValue(_required(row.ratePaisePerUnit, row) / 100),
        DoubleCellValue(_required(row.taxableAmountPaise, row) / 100),
        DoubleCellValue(_required(row.cgstPaise, row) / 100),
        DoubleCellValue(_required(row.sgstPaise, row) / 100),
        DoubleCellValue(_required(row.finalAmountPaise, row) / 100),
        TextCellValue(row.status.label),
        TextCellValue(row.remark ?? ''),
      ];
      for (var column = 0; column < values.length; column++) {
        sheet.updateCell(
          _cell(column, rowIndex),
          values[column],
          cellStyle: _dataStyle(column: column, cancelled: cancelled),
        );
      }
      final needsWrap =
          row.partyName.length > 32 || (row.remark?.length ?? 0) > 48;
      sheet.setRowHeight(rowIndex, needsWrap ? 40 : 25);
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('The XLSX library did not return workbook bytes.');
    }
    return _addWorksheetControls(Uint8List.fromList(encoded), rows.length + 1);
  }

  void _setColumnWidths(Sheet sheet) {
    const widths = <double>[
      9,
      11,
      13,
      32,
      19,
      12,
      14,
      9,
      16,
      18,
      20,
      20,
      17,
      13,
      42,
    ];
    for (var index = 0; index < widths.length; index++) {
      sheet.setColumnWidth(index, widths[index]);
    }
  }

  CellStyle _headerStyle() {
    final border = _border();
    return CellStyle(
      fontFamily: 'Aptos',
      fontSize: 10,
      bold: true,
      fontColorHex: ExcelColor.white,
      backgroundColorHex: _color('FF174A5B'),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
      leftBorder: border,
      rightBorder: border,
      topBorder: border,
      bottomBorder: border,
    );
  }

  CellStyle _dataStyle({required int column, required bool cancelled}) {
    final border = _border();
    final numberFormat = switch (column) {
      2 => const CustomDateTimeNumFormat(formatCode: _dateFormat),
      6 => const CustomNumericNumFormat(formatCode: _decimalFormat),
      8 ||
      9 ||
      10 ||
      11 ||
      12 => const CustomNumericNumFormat(formatCode: _currencyFormat),
      _ => NumFormat.standard_0,
    };
    final alignment = switch (column) {
      0 || 1 || 5 || 6 || 8 || 9 || 10 || 11 || 12 => HorizontalAlign.Right,
      2 || 7 || 13 => HorizontalAlign.Center,
      _ => HorizontalAlign.Left,
    };
    return CellStyle(
      fontFamily: 'Aptos',
      fontSize: 10,
      fontColorHex: cancelled ? _color('FF7A2E21') : _color('FF17232A'),
      backgroundColorHex: cancelled ? _color('FFFFF1E8') : ExcelColor.white,
      horizontalAlign: alignment,
      verticalAlign: VerticalAlign.Center,
      textWrapping: column == 3 || column == 14
          ? TextWrapping.WrapText
          : TextWrapping.Clip,
      leftBorder: border,
      rightBorder: border,
      topBorder: border,
      bottomBorder: border,
      numberFormat: numberFormat,
    );
  }

  Border _border() =>
      Border(borderStyle: BorderStyle.Thin, borderColorHex: _color('FFD7E0E4'));

  ExcelColor _color(String value) => ExcelColor.fromHexString(value);

  CellIndex _cell(int column, int row) =>
      CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row);

  int _required(int? value, SalesRegisterRow row) {
    if (value == null) {
      throw StateError(
        'Bill ${row.billNumber} has incomplete authoritative values.',
      );
    }
    return value;
  }

  Uint8List _addWorksheetControls(Uint8List bytes, int lastRow) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final worksheet = archive.files.where(
      (file) =>
          file.isFile &&
          RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(file.name),
    );
    if (worksheet.length != 1) {
      throw StateError(
        'The Sales Register must contain exactly one worksheet.',
      );
    }
    final file = worksheet.single;
    var xml = utf8.decode(file.content);
    const sheetViews =
        '<sheetViews><sheetView workbookViewId="0" tabSelected="1">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" '
        'state="frozen"/><selection pane="bottomLeft" activeCell="A2" '
        'sqref="A2"/></sheetView></sheetViews>';
    final existingViews = RegExp(r'<sheetViews>.*?</sheetViews>', dotAll: true);
    if (existingViews.hasMatch(xml)) {
      xml = xml.replaceFirst(existingViews, sheetViews);
    } else {
      final dimension = RegExp(r'<dimension[^>]*/>');
      if (!dimension.hasMatch(xml)) {
        throw StateError('Worksheet dimension metadata is missing.');
      }
      xml = xml.replaceFirstMapped(
        dimension,
        (match) => '${match.group(0)}$sheetViews',
      );
    }
    final existingFilter = RegExp(r'<autoFilter\b[^>]*/>');
    if (existingFilter.hasMatch(xml)) {
      xml = xml.replaceFirst(
        existingFilter,
        '<autoFilter ref="A1:O$lastRow"/>',
      );
    } else {
      if (!xml.contains('</sheetData>')) {
        throw StateError('Worksheet data metadata is missing.');
      }
      xml = xml.replaceFirst(
        '</sheetData>',
        '</sheetData><autoFilter ref="A1:O$lastRow"/>',
      );
    }
    archive.add(ArchiveFile.string(file.name, xml));
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }
}
