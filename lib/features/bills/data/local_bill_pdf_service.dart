import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/services/document_pdf_storage_service.dart';
import '../domain/bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/bill_pdf_service.dart';

class LocalBillPdfService implements BillPdfService {
  LocalBillPdfService({
    Future<Directory> Function()? supportDirectory,
    DocumentPdfStorageService? storageService,
    Future<Uint8List?> Function(String? assetId)? assetLoader,
  }) : _storageService =
           storageService ??
           DocumentPdfStorageService(
             CallbackPdfFolderRepository(
               () async => supportDirectory == null
                   ? '${(await getApplicationDocumentsDirectory()).path}'
                         '${Platform.pathSeparator}Dreamt Billing'
                   : (await supportDirectory()).path,
             ),
           ),
       _supportDirectory = supportDirectory,
       _assetLoader = assetLoader;

  final DocumentPdfStorageService _storageService;
  final Future<Directory> Function()? _supportDirectory;
  final Future<Uint8List?> Function(String? assetId)? _assetLoader;

  @override
  Future<Uint8List> buildPdf(Bill bill) async {
    final calculation = bill.calculation;
    final rate = bill.rate;
    if (calculation == null || rate == null) {
      throw StateError('Only a fully calculated Bill can generate a PDF.');
    }
    final logo = await _loadImage(
      bill.company.logoPath,
      assetId: bill.company.logoAssetId,
    );
    final signature = await _loadImage(bill.company.signatureImagePath);
    final document = pw.Document(
      compress: false,
      title: 'Tax Invoice ${bill.documentNumber}',
      author: bill.company.legalBusinessName,
      creator: bill.company.legalBusinessName,
    );
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => _page(bill, logo, signature),
      ),
    );
    return document.save();
  }

  @override
  Future<GeneratedBillPdf> generateAndSave(Bill bill) async {
    final bytes = await buildPdf(bill);
    final storage = _supportDirectory == null
        ? _storageService
        : DocumentPdfStorageService(
            FixedPdfFolderRepository((await _supportDirectory()).path),
          );
    final files = await storage.save(
      kind: PdfDocumentKind.bill,
      financialYear: bill.financialYear,
      documentNumber: bill.documentNumber,
      revisionNumber: bill.currentRevision,
      bytes: bytes,
    );
    return GeneratedBillPdf(
      filePath: files.revisionFilePath,
      latestFilePath: files.latestFilePath,
      contentSha256: sha256.convert(bytes).toString(),
      bytes: bytes,
    );
  }

  Future<pw.MemoryImage?> _loadImage(String? path, {String? assetId}) async {
    try {
      final bytes = await _assetLoader?.call(assetId);
      if (bytes != null && bytes.isNotEmpty) return pw.MemoryImage(bytes);
    } on Object {
      // Fall through to the legacy path for pre-migration snapshots.
    }
    if (path == null || path.trim().isEmpty) return null;
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return pw.MemoryImage(await file.readAsBytes());
    } on Object {
      return null;
    }
  }

  pw.Widget _page(Bill bill, pw.MemoryImage? logo, pw.MemoryImage? signature) {
    final company = bill.company;
    final party = bill.party;
    final calculation = bill.calculation!;
    final billedAddress = _join([
      party.billingAddressLine1,
      party.billingAddressLine2,
      party.billingCity,
      party.billingState,
      party.billingPinCode,
    ]);
    final shippedAddress = party.shippingSameAsBilling
        ? billedAddress
        : _join([
            party.shippingAddressLine1,
            party.shippingAddressLine2,
            party.shippingCity,
            party.shippingState,
            party.shippingPinCode,
          ]);
    final shippingState = party.shippingSameAsBilling
        ? party.billingState
        : party.shippingState;
    final shippingStateCode = party.shippingSameAsBilling
        ? party.billingStateCode
        : party.shippingStateCode;
    final border = pw.Border.all(color: PdfColors.grey700, width: 0.6);

    return pw.Container(
      decoration: pw.BoxDecoration(border: border),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            height: 74,
            padding: const pw.EdgeInsets.all(7),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 72,
                  child: logo == null
                      ? pw.Center(
                          child: _fit(
                            company.displayName,
                            size: 10,
                            bold: true,
                          ),
                        )
                      : pw.Image(logo, fit: pw.BoxFit.contain),
                ),
                pw.SizedBox(width: 7),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _fit(company.legalBusinessName, size: 15, bold: true),
                      _fit(
                        _join([
                          company.addressLine1,
                          company.addressLine2,
                          company.city,
                          company.state,
                          company.pinCode,
                        ]),
                        size: 7.3,
                      ),
                      _fit(
                        'Mobile: ${company.mobileNumber}'
                        '${company.email == null ? '' : ' | ${company.email}'}',
                        size: 7,
                      ),
                      _fit(
                        'GSTIN: ${company.gstin} | PAN: ${company.pan} | '
                        'State: ${company.state} (${company.stateCode})',
                        size: 7,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.SizedBox(
                  width: 142,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _fit('TAX INVOICE', size: 15, bold: true),
                      _fit(
                        'Bill No: ${bill.documentNumber}',
                        size: 9,
                        bold: true,
                      ),
                      _fit('Financial Year: ${bill.financialYear}', size: 7),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _rule(),
          pw.SizedBox(
            height: 107,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  child: _partyBox(
                    'Details of Receiver / Billed To',
                    party.partyName,
                    billedAddress,
                    gstin: party.gstin,
                    pan: party.pan,
                    state: party.billingState,
                    stateCode: party.billingStateCode,
                  ),
                ),
                _verticalRule(),
                pw.Expanded(
                  child: _partyBox(
                    'Details of Consignee / Shipped To',
                    party.partyName,
                    shippedAddress,
                    gstin: party.gstin,
                    pan: party.pan,
                    state: shippingState,
                    stateCode: shippingStateCode,
                  ),
                ),
              ],
            ),
          ),
          _rule(),
          pw.Container(
            height: 68,
            padding: const pw.EdgeInsets.all(6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: _detailColumn([
                    'Bill Date: ${_date(bill.billDate)}',
                    'Challan No: ${bill.documentNumber}',
                    'Challan Date: ${_date(bill.challanDate)}',
                  ]),
                ),
                pw.Expanded(
                  child: _detailColumn([
                    'Supply Date: ${_date(bill.supplyDate)}',
                    'Due Days: ${bill.dueDays}',
                    'Due Date: ${_date(bill.dueDate)}',
                  ]),
                ),
                pw.Expanded(
                  child: _detailColumn([
                    'Place of Supply: ${bill.placeOfSupplyState} '
                        '(${bill.placeOfSupplyStateCode})',
                    'Broker: ${bill.broker.brokerName ?? 'Direct / No Broker'}',
                  ]),
                ),
              ],
            ),
          ),
          _itemTable(bill),
          pw.SizedBox(
            height: 176,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(7),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _label('Amount in Words'),
                        pw.SizedBox(height: 3),
                        _fit(calculation.amountInWords, size: 9, bold: true),
                        pw.SizedBox(height: 12),
                        _label('Bill Remark'),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          bill.remark ?? '-',
                          maxLines: 5,
                          style: const pw.TextStyle(fontSize: 7.2),
                        ),
                      ],
                    ),
                  ),
                ),
                _verticalRule(),
                pw.Expanded(
                  flex: 2,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Column(
                      children: [
                        _amountRow(
                          'Taxable Amount',
                          calculation.taxableAmountPaise,
                        ),
                        if (calculation.igstPaise == 0) ...[
                          _amountRow(
                            'CGST ${_halfGst(bill.quality.gstRateBasisPoints)}',
                            calculation.cgstPaise,
                          ),
                          _amountRow(
                            'SGST ${_halfGst(bill.quality.gstRateBasisPoints)}',
                            calculation.sgstPaise,
                          ),
                        ] else
                          _amountRow(
                            'IGST ${_gst(bill.quality.gstRateBasisPoints)}',
                            calculation.igstPaise,
                          ),
                        _amountRow(
                          'Pre-Round Total',
                          calculation.preRoundTotalPaise,
                        ),
                        _amountRow(
                          'Round-Off',
                          calculation.roundOffPaise,
                          signed: true,
                        ),
                        pw.SizedBox(height: 2),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey800,
                              width: 0.7,
                            ),
                            color: PdfColors.grey200,
                          ),
                          child: _amountRow(
                            'Final Bill Amount',
                            calculation.finalAmountPaise,
                            bold: true,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        _plainRow(
                          'Sale Average Rate',
                          'Rs. ${formatMilliRate(calculation.saleAverageRateMillis)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _rule(),
          pw.Expanded(
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(7),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _label('Bank Details'),
                        _fit(
                          'Bank: ${company.bankName ?? '-'} | '
                          'A/c Name: ${company.accountHolderName ?? '-'}',
                          size: 7,
                        ),
                        _fit(
                          'A/c No: ${company.accountNumber ?? '-'} | '
                          'IFSC: ${company.ifscCode ?? '-'} | '
                          'Branch: ${company.branch ?? '-'}',
                          size: 7,
                        ),
                        pw.SizedBox(height: 8),
                        _label('Terms and Conditions'),
                        pw.Text(
                          company.invoiceTerms ?? '-',
                          maxLines: 6,
                          style: const pw.TextStyle(fontSize: 6.6),
                        ),
                        pw.Spacer(),
                        pw.Text(
                          'We certify that the particulars shown in this '
                          'invoice are true and correct to the best of our knowledge.',
                          style: const pw.TextStyle(fontSize: 6.4),
                        ),
                      ],
                    ),
                  ),
                ),
                _verticalRule(),
                pw.SizedBox(
                  width: 176,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(7),
                    child: pw.Column(
                      children: [
                        _fit(
                          'For ${company.legalBusinessName}',
                          size: 8,
                          bold: true,
                        ),
                        pw.Spacer(),
                        if (signature != null)
                          pw.SizedBox(
                            height: 48,
                            child: pw.Image(signature, fit: pw.BoxFit.contain),
                          ),
                        pw.SizedBox(height: 4),
                        _fit(
                          company.authorisedSignatoryName,
                          size: 7.2,
                          bold: true,
                        ),
                        _fit('Authorised Signatory', size: 7),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _partyBox(
    String heading,
    String name,
    String address, {
    String? gstin,
    String? pan,
    String? state,
    String? stateCode,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(7),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _label(heading),
          pw.SizedBox(height: 3),
          _fit(name, size: 8.5, bold: true),
          pw.Text(address, maxLines: 3, style: const pw.TextStyle(fontSize: 7)),
          _fit('GSTIN: ${gstin ?? '-'} | PAN: ${pan ?? '-'}', size: 6.8),
          _fit('State: ${state ?? '-'} | Code: ${stateCode ?? '-'}', size: 6.8),
        ],
      ),
    );
  }

  pw.Widget _itemTable(Bill bill) {
    final calculation = bill.calculation!;
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey700, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(0.45),
        1: pw.FlexColumnWidth(3.1),
        2: pw.FlexColumnWidth(0.9),
        3: pw.FlexColumnWidth(0.65),
        4: pw.FlexColumnWidth(0.9),
        5: pw.FlexColumnWidth(0.55),
        6: pw.FlexColumnWidth(0.85),
        7: pw.FlexColumnWidth(1.2),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _cell('Sr.', bold: true),
            _cell('Description of Goods / Quality', bold: true),
            _cell('HSN/SAC', bold: true),
            _cell('Taka', bold: true),
            _cell('Metres', bold: true),
            _cell('Unit', bold: true),
            _cell('Rate', bold: true),
            _cell('Taxable Amount', bold: true),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('1'),
            _cell(bill.quality.qualityName),
            _cell(bill.quality.hsnSac),
            _cell('${bill.totalTaka}', right: true),
            _cell(bill.totalMetresFormatted, right: true),
            _cell(bill.quality.unit),
            _cell(formatPaise(bill.rate!.paisePerMetre), right: true),
            _cell(formatPaise(calculation.taxableAmountPaise), right: true),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
            _cell('', height: 35),
          ],
        ),
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _cell('', bold: true),
            _cell('TOTAL', bold: true),
            _cell(''),
            _cell('${bill.totalTaka}', bold: true, right: true),
            _cell(bill.totalMetresFormatted, bold: true, right: true),
            _cell(bill.quality.unit, bold: true),
            _cell(''),
            _cell(
              formatPaise(calculation.taxableAmountPaise),
              bold: true,
              right: true,
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _cell(
    String text, {
    bool bold = false,
    bool right = false,
    double height = 29,
  }) {
    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.all(3),
      alignment: right ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
      child: text.isEmpty ? pw.SizedBox() : _fit(text, size: 6.7, bold: bold),
    );
  }

  pw.Widget _detailColumn(List<String> lines) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final line in lines) ...[
        _fit(line, size: 7),
        pw.SizedBox(height: 4),
      ],
    ],
  );

  pw.Widget _amountRow(
    String label,
    int paise, {
    bool signed = false,
    bool bold = false,
  }) {
    final value = formatPaise(paise);
    return _plainRow(
      label,
      'Rs. ${signed && paise >= 0 ? '+' : ''}$value',
      bold: bold,
    );
  }

  pw.Widget _plainRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 8 : 7,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(label, style: style)),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  pw.Widget _label(String value) => pw.Text(
    value,
    style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold),
  );

  pw.Widget _fit(String text, {required double size, bool bold = false}) =>
      pw.SizedBox(
        height: size + 3,
        child: pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          alignment: pw.Alignment.centerLeft,
          child: pw.Text(
            text,
            maxLines: 1,
            style: pw.TextStyle(
              fontSize: size,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
      );

  pw.Widget _rule() => pw.Container(height: 0.6, color: PdfColors.grey700);
  pw.Widget _verticalRule() =>
      pw.Container(width: 0.6, color: PdfColors.grey700);

  String _join(List<String?> values) => values
      .whereType<String>()
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join(', ');

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String _gst(int basisPoints) => '${_percent(basisPoints)}%';
  String _halfGst(int basisPoints) => '${_percentHalf(basisPoints)}%';

  String _percent(int basisPoints) {
    final whole = basisPoints ~/ 100;
    final fraction = basisPoints % 100;
    return fraction == 0
        ? '$whole'
        : '$whole.${fraction.toString().padLeft(2, '0')}'.replaceFirst(
            RegExp(r'0+$'),
            '',
          );
  }

  String _percentHalf(int basisPoints) {
    final thousandths = basisPoints * 5;
    final whole = thousandths ~/ 1000;
    final fraction = (thousandths % 1000).toString().padLeft(3, '0');
    return '$whole.${fraction.replaceFirst(RegExp(r'0+$'), '')}'.replaceFirst(
      RegExp(r'\.$'),
      '',
    );
  }
}

class PrintingBillPrintService implements BillPrintService {
  @override
  Future<void> printPdf(Bill bill, String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('The Bill PDF is unavailable.', filePath);
    }
    final bytes = await file.readAsBytes();
    await Printing.layoutPdf(
      name: 'Tax Invoice ${bill.documentNumber}',
      onLayout: (_) async => bytes,
    );
  }
}
