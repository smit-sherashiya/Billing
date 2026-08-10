import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel_community/excel_community.dart';
import 'package:xml/xml.dart';

import '../domain/sales_register_row.dart';
import '../domain/sales_register_workbook_service.dart';

class XlsxSalesRegisterWorkbookService implements SalesRegisterWorkbookService {
  const XlsxSalesRegisterWorkbookService();

  static const sheetName = 'Sales Register';
  static const gstContext = 'GST: CGST 2.5% + SGST 2.5%';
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
    sheet.setRowHeight(0, 24);
    sheet.setRowHeight(1, 34);
    _setColumnWidths(sheet);

    excel.merge(
      sheetName,
      _cell(0, 0),
      _cell(salesRegisterHeadings.length - 1, 0),
      customValue: TextCellValue(gstContext),
    );
    sheet.updateCell(
      _cell(0, 0),
      TextCellValue(gstContext),
      cellStyle: _contextStyle(),
    );

    final headerStyle = _headerStyle();
    for (var column = 0; column < salesRegisterHeadings.length; column++) {
      sheet.updateCell(
        _cell(column, 1),
        TextCellValue(salesRegisterHeadings[column]),
        cellStyle: headerStyle,
      );
    }

    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final rowIndex = index + 2;
      final cancelled = row.status == SalesRegisterBillStatus.cancelled;
      final values = <CellValue>[
        IntCellValue(index + 1),
        IntCellValue(row.billNumber),
        DateCellValue.fromDateTime(row.billDate),
        TextCellValue(_xmlSafeText(row.partyName)),
        TextCellValue(_xmlSafeText(row.partyGstin ?? '')),
        IntCellValue(row.totalTaka),
        DoubleCellValue(row.totalMetresHundredths / 100),
        TextCellValue(_xmlSafeText(row.unit)),
        DoubleCellValue(_required(row.ratePaisePerUnit, row) / 100),
        DoubleCellValue(_required(row.taxableAmountPaise, row) / 100),
        DoubleCellValue(_required(row.cgstPaise, row) / 100),
        DoubleCellValue(_required(row.sgstPaise, row) / 100),
        DoubleCellValue(_required(row.finalAmountPaise, row) / 100),
        TextCellValue(_xmlSafeText(row.remark ?? '')),
      ];
      for (var column = 0; column < values.length; column++) {
        sheet.updateCell(
          _cell(column, rowIndex),
          values[column],
          cellStyle: _dataStyle(column: column, cancelled: cancelled),
        );
      }
      final needsWrap =
          row.partyName.length > 32 ||
          row.unit.length > 12 ||
          (row.remark?.length ?? 0) > 40;
      sheet.setRowHeight(rowIndex, needsWrap ? 40 : 25);
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('The XLSX library did not return workbook bytes.');
    }
    return _addWorksheetControls(Uint8List.fromList(encoded), rows.length + 2);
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
      12,
      16,
      18,
      18,
      18,
      17,
      34,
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

  CellStyle _contextStyle() {
    return CellStyle(
      fontFamily: 'Aptos',
      fontSize: 10,
      bold: true,
      fontColorHex: _color('FF174A5B'),
      backgroundColorHex: _color('FFEAF1F4'),
      horizontalAlign: HorizontalAlign.Left,
      verticalAlign: VerticalAlign.Center,
      leftBorder: _border(),
      rightBorder: _border(),
      topBorder: _border(),
      bottomBorder: _border(),
    );
  }

  CellStyle _dataStyle({required int column, required bool cancelled}) {
    final border = _border();
    final numberFormat = switch (column) {
      2 => const CustomDateTimeNumFormat(formatCode: _dateFormat),
      5 || 6 => const CustomNumericNumFormat(formatCode: _decimalFormat),
      8 ||
      9 ||
      10 ||
      11 ||
      12 => const CustomNumericNumFormat(formatCode: _currencyFormat),
      _ => NumFormat.standard_0,
    };
    final alignment = switch (column) {
      0 || 1 || 5 || 6 || 8 || 9 || 10 || 11 || 12 => HorizontalAlign.Right,
      2 => HorizontalAlign.Center,
      _ => HorizontalAlign.Left,
    };
    return CellStyle(
      fontFamily: 'Aptos',
      fontSize: 10,
      fontColorHex: cancelled ? _color('FF7A2E21') : _color('FF17232A'),
      backgroundColorHex: cancelled ? _color('FFFFF1E8') : ExcelColor.white,
      horizontalAlign: alignment,
      verticalAlign: VerticalAlign.Center,
      textWrapping: column == 3 || column == 7 || column == 13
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

  String _xmlSafeText(String value) {
    final safe = StringBuffer();
    for (final rune in value.runes) {
      final valid =
          rune == 0x9 ||
          rune == 0xA ||
          rune == 0xD ||
          (rune >= 0x20 && rune <= 0xD7FF) ||
          (rune >= 0xE000 && rune <= 0xFFFD) ||
          (rune >= 0x10000 && rune <= 0x10FFFF);
      if (valid) safe.writeCharCode(rune);
    }
    return safe.toString();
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
    final document = XmlDocument.parse(utf8.decode(file.content));
    final root = document.rootElement;
    final dimension = root.findElements('dimension').firstOrNull;
    final sheetFormat = root.findElements('sheetFormatPr').firstOrNull;
    final sheetData = root.findElements('sheetData').firstOrNull;
    if (dimension == null || sheetData == null) {
      throw StateError('Worksheet structure metadata is missing.');
    }
    dimension.setAttribute('ref', 'A1:N$lastRow');

    for (final view in root.findElements('sheetViews').toList()) {
      root.children.remove(view);
    }
    root.children.add(
      XmlElement(XmlName('sheetViews'), [], [
        XmlElement(
          XmlName('sheetView'),
          [
            XmlAttribute(XmlName('workbookViewId'), '0'),
            XmlAttribute(XmlName('tabSelected'), '1'),
          ],
          [
            XmlElement(XmlName('pane'), [
              XmlAttribute(XmlName('ySplit'), '2'),
              XmlAttribute(XmlName('topLeftCell'), 'A3'),
              XmlAttribute(XmlName('activePane'), 'bottomLeft'),
              XmlAttribute(XmlName('state'), 'frozen'),
            ]),
            XmlElement(XmlName('selection'), [
              XmlAttribute(XmlName('pane'), 'bottomLeft'),
              XmlAttribute(XmlName('activeCell'), 'A3'),
              XmlAttribute(XmlName('sqref'), 'A3'),
            ]),
          ],
        ),
      ]),
    );

    for (final filter in root.findElements('autoFilter').toList()) {
      root.children.remove(filter);
    }
    root.children.add(
      XmlElement(XmlName('autoFilter'), [
        XmlAttribute(XmlName('ref'), 'A2:N$lastRow'),
      ]),
    );

    _orderWorksheetChildren(root);
    if (sheetFormat != null &&
        root.children.indexOf(sheetFormat) < root.children.indexOf(dimension)) {
      throw StateError('Worksheet properties were not ordered correctly.');
    }
    archive.add(ArchiveFile.string(file.name, document.toXmlString()));
    _normalizeStyles(archive);
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  void _orderWorksheetChildren(XmlElement root) {
    const order = <String>[
      'sheetPr',
      'dimension',
      'sheetViews',
      'sheetFormatPr',
      'cols',
      'sheetData',
      'sheetCalcPr',
      'sheetProtection',
      'protectedRanges',
      'scenarios',
      'autoFilter',
      'sortState',
      'dataConsolidate',
      'customSheetViews',
      'mergeCells',
      'phoneticPr',
      'conditionalFormatting',
      'dataValidations',
      'hyperlinks',
      'printOptions',
      'pageMargins',
      'pageSetup',
      'headerFooter',
      'rowBreaks',
      'colBreaks',
      'customProperties',
      'cellWatches',
      'ignoredErrors',
      'smartTags',
      'drawing',
      'legacyDrawing',
      'legacyDrawingHF',
      'picture',
      'oleObjects',
      'controls',
      'webPublishItems',
      'tableParts',
      'extLst',
    ];
    final ranks = <String, int>{
      for (var index = 0; index < order.length; index++) order[index]: index,
    };
    final elements = root.children.whereType<XmlElement>().toList()
      ..sort(
        (left, right) => (ranks[left.name.local] ?? order.length).compareTo(
          ranks[right.name.local] ?? order.length,
        ),
      );
    root.children
      ..clear()
      ..addAll(elements);
  }

  void _normalizeStyles(Archive archive) {
    final file = archive.findFile('xl/styles.xml');
    if (file == null || !file.isFile) {
      throw StateError('Workbook styles metadata is missing.');
    }
    final document = XmlDocument.parse(utf8.decode(file.content));
    const fontOrder = <String>[
      'b',
      'i',
      'strike',
      'condense',
      'extend',
      'outline',
      'shadow',
      'u',
      'vertAlign',
      'sz',
      'color',
      'name',
      'family',
      'charset',
      'scheme',
    ];
    final ranks = <String, int>{
      for (var index = 0; index < fontOrder.length; index++)
        fontOrder[index]: index,
    };
    for (final font in document.findAllElements('font')) {
      final elements = font.children.whereType<XmlElement>().toList()
        ..sort(
          (left, right) => (ranks[left.name.local] ?? fontOrder.length)
              .compareTo(ranks[right.name.local] ?? fontOrder.length),
        );
      font.children
        ..clear()
        ..addAll(elements);
    }
    archive.add(ArchiveFile.string(file.name, document.toXmlString()));
  }
}
