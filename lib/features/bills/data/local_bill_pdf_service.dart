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
import '../domain/bill_validation_service.dart';

class LocalBillPdfService implements BillPdfService {
  static const reservedGoodsTableHeight = 96.0;

  LocalBillPdfService({
    Future<Directory> Function()? supportDirectory,
    DocumentPdfStorageService? storageService,
    Future<Uint8List?> Function(String? assetId)? assetLoader,
    Future<bool> Function()? copyLabelsEnabledLoader,
  }) : _storageService =
           storageService ??
           DocumentPdfStorageService(
             CallbackPdfFolderRepository(
               () async => supportDirectory == null
                   ? '${(await getApplicationDocumentsDirectory()).path}'
                         '${Platform.pathSeparator}SpeedyBill'
                   : (await supportDirectory()).path,
             ),
           ),
       _supportDirectory = supportDirectory,
       _assetLoader = assetLoader,
       _copyLabelsEnabledLoader = copyLabelsEnabledLoader;

  final DocumentPdfStorageService _storageService;
  final Future<Directory> Function()? _supportDirectory;
  final Future<Uint8List?> Function(String? assetId)? _assetLoader;
  final Future<bool> Function()? _copyLabelsEnabledLoader;

  @override
  Future<Uint8List> buildPdf(Bill bill) async {
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    if (taxErrors.isNotEmpty) throw BillValidationException(taxErrors);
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
    final copyLabelsEnabled = await _copyLabelsEnabledLoader?.call() ?? true;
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
        build: (context) => _withCancelledMark(
          bill,
          _page(bill, logo, signature, copyLabelsEnabled: copyLabelsEnabled),
        ),
      ),
    );
    return document.save();
  }

  pw.Widget _withCancelledMark(Bill bill, pw.Widget content) {
    if (bill.status != BillStatus.cancelled) return content;
    return pw.Stack(
      children: [
        content,
        pw.Positioned.fill(
          child: pw.Center(
            child: pw.Transform.rotate(
              angle: -0.45,
              child: pw.Text(
                'CANCELLED',
                style: pw.TextStyle(
                  color: PdfColors.grey400,
                  fontSize: 72,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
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
      filePath: files.currentFilePath,
      latestFilePath: files.currentFilePath,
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

  pw.Widget _page(
    Bill bill,
    pw.MemoryImage? logo,
    pw.MemoryImage? signature, {
    required bool copyLabelsEnabled,
  }) {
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
    final border = pw.Border.all(color: PdfColors.grey900, width: 0.8);

    return pw.Container(
      decoration: pw.BoxDecoration(border: border),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            height: 94,
            padding: const pw.EdgeInsets.all(8),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null) ...[
                  pw.SizedBox(
                    width: 72,
                    height: 64,
                    child: pw.Image(logo, fit: pw.BoxFit.contain),
                  ),
                  pw.SizedBox(width: 8),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: logo == null
                        ? pw.CrossAxisAlignment.center
                        : pw.CrossAxisAlignment.start,
                    children: [
                      _fit(
                        company.legalBusinessName,
                        size: 16.5,
                        bold: true,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fit(
                        _join([
                          company.addressLine1,
                          company.addressLine2,
                          company.city,
                          company.state,
                          company.pinCode,
                        ]),
                        size: 9,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fit(
                        'Mobile: ${company.mobileNumber}'
                        '${company.email == null ? '' : ' | ${company.email}'}',
                        size: 8.5,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fit(
                        'GSTIN: ${company.gstin} | PAN: ${company.pan} | '
                        'State: ${company.state} (${company.stateCode})',
                        size: 8.5,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Container(
                  width: 150,
                  padding: const pw.EdgeInsets.only(left: 8),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      left: pw.BorderSide(color: PdfColors.grey500, width: 0.6),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _fit(
                        'TAX INVOICE',
                        size: 17,
                        bold: true,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fit(
                        'BILL NO. ${bill.documentNumber}',
                        size: 12,
                        bold: true,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fit(
                        'Bill Date: ${_date(bill.billDate)}',
                        size: 9,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fit(
                        'Supply Date: ${_date(bill.supplyDate)}',
                        size: 9,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fit(
                        'FY: ${bill.financialYear}',
                        size: 9,
                        alignment: pw.Alignment.centerRight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _rule(),
          pw.SizedBox(
            height: 114,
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
            height: 58,
            padding: const pw.EdgeInsets.all(6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: _detailColumn([
                    'Challan No: ${bill.documentNumber}',
                    'Challan Date: ${_date(bill.challanDate)}',
                  ]),
                ),
                pw.Expanded(
                  child: _detailColumn([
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
                if (copyLabelsEnabled) ...[
                  _verticalRule(),
                  pw.SizedBox(width: 132, child: _copyLabels()),
                ],
              ],
            ),
          ),
          _itemTable(bill),
          pw.SizedBox(
            height: 160,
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
                        if ((bill.remark ?? '').trim().isNotEmpty)
                          pw.Text(
                            bill.remark!.trim(),
                            maxLines: 5,
                            style: const pw.TextStyle(fontSize: 8.5),
                          )
                        else
                          pw.Container(
                            height: 34,
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(
                                bottom: pw.BorderSide(
                                  color: PdfColors.grey400,
                                  width: 0.4,
                                ),
                              ),
                            ),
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
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        _label('Calculation Summary'),
                        pw.SizedBox(height: 3),
                        _rule(color: PdfColors.grey400, width: 0.4),
                        pw.SizedBox(height: 2),
                        _amountRow(
                          'Taxable Amount',
                          calculation.taxableAmountPaise,
                        ),
                        _amountRow('CGST 2.5%', calculation.cgstPaise),
                        _amountRow('SGST 2.5%', calculation.sgstPaise),
                        pw.SizedBox(height: 2),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 7,
                          ),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.grey800,
                              width: 0.7,
                            ),
                            color: PdfColors.grey200,
                          ),
                          child: pw.Row(
                            children: [
                              pw.Expanded(
                                child: pw.Text(
                                  'FINAL BILL AMOUNT',
                                  style: pw.TextStyle(
                                    fontSize: 8.8,
                                    fontWeight: pw.FontWeight.bold,
                                  ),
                                ),
                              ),
                              pw.Text(
                                'Rs. ${_formatPdfPaise(calculation.finalAmountPaise)}',
                                style: pw.TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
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
          pw.SizedBox(
            height: 180,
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
                        pw.SizedBox(height: 3),
                        _bankRow('Bank', company.bankName),
                        _bankRow('Account Name', company.accountHolderName),
                        _bankRow('Account No.', company.accountNumber),
                        _bankRow(
                          'IFSC / Branch',
                          _join([company.ifscCode, company.branch]),
                        ),
                        pw.SizedBox(height: 7),
                        _rule(color: PdfColors.grey400, width: 0.4),
                        pw.SizedBox(height: 6),
                        _label('Terms and Conditions'),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          company.invoiceTerms ?? '-',
                          maxLines: 8,
                          style: const pw.TextStyle(fontSize: 7.4),
                        ),
                        pw.Spacer(),
                        pw.Text(
                          'We certify that the particulars shown in this '
                          'invoice are true and correct to the best of our knowledge.',
                          style: const pw.TextStyle(fontSize: 7),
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
                          size: 8.5,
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
                          size: 8,
                          bold: true,
                        ),
                        _fit('Authorised Signatory', size: 7.8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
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
          _label(heading.toUpperCase()),
          pw.SizedBox(height: 4),
          pw.Text(
            name,
            maxLines: 2,
            style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text(
            address,
            maxLines: 3,
            style: const pw.TextStyle(fontSize: 8.5),
          ),
          _fit('GSTIN: ${gstin ?? '-'} | PAN: ${pan ?? '-'}', size: 8.2),
          _fit('State: ${state ?? '-'} | Code: ${stateCode ?? '-'}', size: 8.2),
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
            _cell('Sr.', bold: true, height: 23, fontSize: 9),
            _cell(
              'Description of Goods / Quality',
              bold: true,
              height: 23,
              fontSize: 9,
            ),
            _cell('HSN/SAC', bold: true, height: 23, fontSize: 9),
            _cell('Taka', bold: true, height: 23, fontSize: 9),
            _cell('Metres', bold: true, height: 23, fontSize: 9),
            _cell('Unit', bold: true, height: 23, fontSize: 9),
            _cell('Rate', bold: true, height: 23, fontSize: 9),
            _cell('Taxable Amount', bold: true, height: 23, fontSize: 9),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('1', height: 29, fontSize: 9),
            _cell(
              bill.quality.qualityName,
              height: 29,
              fontSize: 8.5,
              maxLines: 2,
            ),
            _cell(bill.quality.hsnSac, height: 29, fontSize: 9),
            _cell('${bill.totalTaka}', right: true, height: 29, fontSize: 9),
            _cell(
              bill.totalMetresFormatted,
              right: true,
              height: 29,
              fontSize: 9,
            ),
            _cell(bill.quality.unit, height: 29, fontSize: 9),
            _cell(
              _formatPdfPaise(bill.rate!.paisePerMetre),
              right: true,
              height: 29,
              fontSize: 9,
            ),
            _cell(
              _formatPdfPaise(calculation.taxableAmountPaise),
              right: true,
              height: 29,
              fontSize: 9,
            ),
          ],
        ),
        pw.TableRow(
          children: [
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
            _cell('', height: reservedGoodsTableHeight),
          ],
        ),
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _cell('', bold: true, height: 24, fontSize: 9),
            _cell('TOTAL', bold: true, height: 24, fontSize: 9),
            _cell('', height: 24),
            _cell(
              '${bill.totalTaka}',
              bold: true,
              right: true,
              height: 24,
              fontSize: 9,
            ),
            _cell(
              bill.totalMetresFormatted,
              bold: true,
              right: true,
              height: 24,
              fontSize: 9,
            ),
            _cell(bill.quality.unit, bold: true, height: 24, fontSize: 9),
            _cell('', height: 24),
            _cell(
              _formatPdfPaise(calculation.taxableAmountPaise),
              bold: true,
              right: true,
              height: 24,
              fontSize: 9,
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
    double fontSize = 9,
    int maxLines = 1,
  }) {
    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.all(3),
      alignment: right ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
      child: text.isEmpty
          ? pw.SizedBox()
          : maxLines == 1
          ? _fit(text, size: fontSize, bold: bold)
          : pw.Text(
              text,
              maxLines: maxLines,
              style: pw.TextStyle(
                fontSize: fontSize,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
    );
  }

  pw.Widget _detailColumn(List<String> lines) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final line in lines) ...[
        pw.Text(line, maxLines: 2, style: const pw.TextStyle(fontSize: 9)),
        pw.SizedBox(height: 4),
      ],
    ],
  );

  pw.Widget _copyLabels() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        _fit(
          'Original for Buyer',
          size: 6.8,
          alignment: pw.Alignment.centerRight,
        ),
        _fit(
          'Duplicate for Supplier/Trans.',
          size: 6.8,
          alignment: pw.Alignment.centerRight,
        ),
        _fit(
          'Triplicate for Supplier',
          size: 6.8,
          alignment: pw.Alignment.centerRight,
        ),
      ],
    ),
  );

  pw.Widget _bankRow(String label, String? value) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 1.5),
    child: pw.Row(
      children: [
        pw.SizedBox(
          width: 64,
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 7.4, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Expanded(child: _fit(value ?? '-', size: 7.4)),
      ],
    ),
  );

  pw.Widget _amountRow(String label, int paise, {bool bold = false}) {
    final value = _formatPdfPaise(paise);
    return _plainRow(label, 'Rs. $value', bold: bold);
  }

  pw.Widget _plainRow(String label, String value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: bold ? 8.4 : 7.8,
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
    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
  );

  pw.Widget _fit(
    String text, {
    required double size,
    bool bold = false,
    pw.Alignment alignment = pw.Alignment.centerLeft,
  }) => pw.SizedBox(
    height: size + 3,
    child: pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: alignment,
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

  pw.Widget _rule({PdfColor color = PdfColors.grey700, double width = 0.6}) =>
      pw.Container(height: width, color: color);
  pw.Widget _verticalRule() =>
      pw.Container(width: 0.6, color: PdfColors.grey700);

  String _formatPdfPaise(int paise) {
    final negative = paise < 0;
    final absolute = paise.abs();
    final rupees = absolute ~/ 100;
    final fraction = (absolute % 100).toString().padLeft(2, '0');
    final digits = rupees.toString();
    final grouped = digits.length <= 3
        ? digits
        : '${digits.substring(0, digits.length - 3).replaceAllMapped(RegExp(r'(\d)(?=(\d{2})+(?!\d))'), (match) => '${match[1]},')},${digits.substring(digits.length - 3)}';
    return '${negative ? '-' : ''}$grouped.$fraction';
  }

  String _join(List<String?> values) => values
      .whereType<String>()
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join(', ');

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class PrintingBillPrintService implements BillPrintService {
  @override
  Future<void> printPdf(Bill bill, String filePath) async {
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    if (taxErrors.isNotEmpty) throw BillValidationException(taxErrors);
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
