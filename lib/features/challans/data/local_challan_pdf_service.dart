import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/services/document_pdf_storage_service.dart';
import '../domain/challan.dart';
import '../domain/challan_pdf_service.dart';
import '../domain/challan_taka_pdf_layout_policy.dart';

class LocalChallanPdfService implements ChallanPdfService {
  LocalChallanPdfService({
    Future<Directory> Function()? supportDirectory,
    DocumentPdfStorageService? storageService,
    Future<Uint8List?> Function(String? assetId)? assetLoader,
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
       _assetLoader = assetLoader;

  final DocumentPdfStorageService _storageService;
  final Future<Directory> Function()? _supportDirectory;
  final Future<Uint8List?> Function(String? assetId)? _assetLoader;

  @override
  Future<Uint8List> buildPdf(Challan challan) async {
    final layout = ChallanPdfLayout.fromChallan(challan);
    final document = pw.Document(
      compress: false,
      title: 'Delivery Challan ${challan.documentNumber}',
      author: challan.company.legalBusinessName,
      creator: challan.company.legalBusinessName,
    );
    final logo = await _loadOptionalImage(
      challan.company.logoPath,
      challan.company.logoAssetId,
    );
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(14),
        build: (context) => pw.Column(
          children: [
            pw.Expanded(child: _withCancelledMark(layout.copies.first, logo)),
            pw.Container(
              height: 8,
              alignment: pw.Alignment.center,
              child: pw.Container(height: 0.7, color: PdfColors.grey700),
            ),
            pw.Expanded(child: _withCancelledMark(layout.copies.last, logo)),
          ],
        ),
      ),
    );
    return document.save();
  }

  pw.Widget _withCancelledMark(
    ChallanPdfCopyLayout copy,
    pw.MemoryImage? logo,
  ) {
    final content = _buildCopy(copy, logo);
    if (copy.challan.status != ChallanStatus.cancelled) return content;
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
                  fontSize: 42,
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
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async {
    final bytes = await buildPdf(challan);
    final storage = _supportDirectory == null
        ? _storageService
        : DocumentPdfStorageService(
            FixedPdfFolderRepository((await _supportDirectory()).path),
          );
    final files = await storage.save(
      kind: PdfDocumentKind.challan,
      financialYear: challan.financialYear,
      documentNumber: challan.documentNumber,
      revisionNumber: challan.currentRevision,
      bytes: bytes,
    );
    return GeneratedChallanPdf(
      filePath: files.currentFilePath,
      latestFilePath: files.currentFilePath,
      contentSha256: sha256.convert(bytes).toString(),
      bytes: bytes,
    );
  }

  Future<pw.MemoryImage?> _loadOptionalImage(
    String? path,
    String? assetId,
  ) async {
    try {
      final bytes = await _assetLoader?.call(assetId);
      if (bytes != null && bytes.isNotEmpty) return pw.MemoryImage(bytes);
    } on Object {
      // Fall through to the legacy managed path for older snapshots.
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

  pw.Widget _buildCopy(ChallanPdfCopyLayout copy, pw.MemoryImage? logo) {
    final challan = copy.challan;
    final company = challan.company;
    final party = challan.party;
    final balanceShortFooter = challan.totalTaka < 36;
    final takaBodyFontSize = challan.totalTaka <= 24
        ? 9.25
        : challan.totalTaka <= 35
        ? 9.0
        : 8.6;
    final broker = challan.broker.brokerName ?? 'Direct / No Broker';
    final partyAddress = [
      party.billingAddressLine1,
      party.billingAddressLine2,
      party.billingCity,
      party.billingState,
      party.billingPinCode,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');
    final companyAddress = [
      company.addressLine1,
      company.addressLine2,
      company.city,
      company.state,
      company.pinCode,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey900, width: 0.8),
      ),
      padding: const pw.EdgeInsets.all(6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.SizedBox(
            height: 58,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logo != null) ...[
                  pw.SizedBox(
                    width: 54,
                    height: 50,
                    child: pw.Image(logo, fit: pw.BoxFit.contain),
                  ),
                  pw.SizedBox(width: 6),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: logo == null
                        ? pw.CrossAxisAlignment.center
                        : pw.CrossAxisAlignment.start,
                    children: [
                      _fitText(
                        company.legalBusinessName,
                        fontSize: 16.5,
                        bold: true,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fitText(
                        companyAddress,
                        fontSize: 9,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fitText(
                        'Mobile: ${company.mobileNumber}'
                        '${company.email == null ? '' : ' | ${company.email}'}',
                        fontSize: 8.5,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                      _fitText(
                        'GSTIN: ${company.gstin} | PAN: ${company.pan} | State: ${company.stateCode}',
                        fontSize: 8.5,
                        alignment: logo == null
                            ? pw.Alignment.center
                            : pw.Alignment.centerLeft,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 6),
                pw.Container(
                  width: 142,
                  padding: const pw.EdgeInsets.only(left: 6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      left: pw.BorderSide(color: PdfColors.grey500, width: 0.5),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _fitText(
                        'DELIVERY CHALLAN',
                        fontSize: 17,
                        bold: true,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fitText(
                        'CHALLAN NO. ${challan.documentNumber}',
                        fontSize: 11.5,
                        bold: true,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fitText(
                        'Date: ${_date(challan.challanDate)}',
                        fontSize: 9,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _fitText(
                        'FY: ${challan.financialYear}',
                        fontSize: 9,
                        alignment: pw.Alignment.centerRight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.Container(height: 0.5, color: PdfColors.grey700),
          pw.SizedBox(
            height: 54,
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 2, right: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _fitText(
                          'PARTY / DELIVER TO',
                          fontSize: 8.5,
                          bold: true,
                        ),
                        _fitText(party.partyName, fontSize: 10.5, bold: true),
                        _fitText(partyAddress, fontSize: 8.2),
                        _fitText(
                          'Contact: ${party.contactPersonName ?? '-'} | Mobile: ${party.mobileNumber}',
                          fontSize: 8.1,
                        ),
                        _fitText(
                          'GSTIN: ${party.gstin ?? '-'} | State: ${party.billingStateCode ?? '-'}',
                          fontSize: 8.1,
                        ),
                      ],
                    ),
                  ),
                ),
                pw.Container(width: 0.5, color: PdfColors.grey500),
                pw.Expanded(
                  flex: 2,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 2, left: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _fitText('GOODS & BROKER', fontSize: 8.5, bold: true),
                        _fitText(
                          challan.quality.qualityName,
                          fontSize: 9,
                          bold: true,
                        ),
                        _fitText(
                          'HSN: ${challan.quality.hsnSac} | Unit: ${challan.quality.unit} | GST: ${_gst(challan.quality.gstRateBasisPoints)}',
                          fontSize: 8,
                        ),
                        _fitText('Broker: $broker', fontSize: 8.2),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.Container(height: 0.5, color: PdfColors.grey700),
          pw.SizedBox(height: 1.5),
          pw.SizedBox(
            height: 156,
            child: _buildTakaGrid(copy, takaBodyFontSize),
          ),
          pw.SizedBox(height: 1.5),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 1),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600, width: 0.5),
              color: PdfColors.grey100,
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Total Taka: ${challan.totalTaka}',
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'Total Metres: ${_formatHundredths(challan.totalMetresHundredths)}',
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 1),
          pw.SizedBox(
            height: 32,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _sectionLabel('REMARK'),
                      pw.SizedBox(height: 1.5),
                      if ((challan.remarks ?? '').trim().isNotEmpty)
                        pw.Expanded(
                          child: pw.FittedBox(
                            fit: pw.BoxFit.scaleDown,
                            alignment: pw.Alignment.topLeft,
                            child: pw.SizedBox(
                              width: 300,
                              child: pw.Text(
                                challan.remarks!.trim(),
                                maxLines: 3,
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            ),
                          ),
                        )
                      else
                        pw.Expanded(
                          child: pw.Container(
                            margin: const pw.EdgeInsets.only(right: 8),
                            decoration: const pw.BoxDecoration(
                              border: pw.Border(
                                bottom: pw.BorderSide(
                                  color: PdfColors.grey400,
                                  width: 0.35,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                pw.Container(width: 0.45, color: PdfColors.grey400),
                pw.Expanded(
                  flex: 2,
                  child: pw.Center(
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 6),
                      child: pw.Column(
                        children: [
                          _sectionLabel('DECLARATION'),
                          pw.SizedBox(height: 2),
                          pw.Expanded(
                            child: pw.FittedBox(
                              fit: pw.BoxFit.scaleDown,
                              child: pw.Text(
                                challan.declaration,
                                textAlign: pw.TextAlign.center,
                                style: pw.TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (balanceShortFooter) pw.SizedBox(height: 48),
          pw.Spacer(),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(child: _signature('Buyer\'s Sign')),
              pw.SizedBox(width: 16),
              pw.Expanded(child: _signature('Checked By')),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: _signature(
                  'Authorise Signatory\n${company.authorisedSignatoryName}',
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
        ],
      ),
    );
  }

  pw.Widget _buildTakaGrid(ChallanPdfCopyLayout copy, double bodyFontSize) {
    return pw.LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints!.maxWidth;
        final gap = copy.takaGrid.blockGapPoints.clamp(0, 4).toDouble();
        final approvedFourBlockGaps =
            gap * (ChallanTakaPdfLayoutPolicy.maximumBlocks - 1);
        final policyBlockWidth =
            (availableWidth - approvedFourBlockGaps) *
            copy.takaGrid.blockWidthFraction;
        final compactContentWidth =
            policyBlockWidth * copy.takaGrid.blockCount +
            gap * (copy.takaGrid.blockCount - 1);
        final preferredContentFraction = switch (copy.takaGrid.blockCount) {
          1 => 0.34,
          2 => 0.58,
          3 => 0.79,
          _ => 1.0,
        };
        final preferredContentWidth = availableWidth * preferredContentFraction;
        final contentWidth = preferredContentWidth > compactContentWidth
            ? preferredContentWidth
            : compactContentWidth;
        final blockWidth =
            (contentWidth - gap * (copy.takaGrid.blockCount - 1)) /
            copy.takaGrid.blockCount;
        final alignment = switch (copy.takaGrid.alignment) {
          ChallanTakaGridAlignment.center => pw.Alignment.bottomCenter,
        };
        return pw.Align(
          alignment: alignment,
          child: pw.SizedBox(
            width: contentWidth,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (
                  var blockIndex = 0;
                  blockIndex < copy.takaGrid.blockCount;
                  blockIndex++
                ) ...[
                  if (blockIndex > 0) pw.SizedBox(width: gap),
                  pw.SizedBox(
                    width: blockWidth,
                    child: _buildTakaBlock(
                      copy.takaBlocks[blockIndex],
                      copy.takaGrid.blocks[blockIndex],
                      bodyFontSize,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  pw.Widget _buildTakaBlock(
    List<ChallanTakaEntry> entries,
    ChallanTakaBlockRange range,
    double bodyFontSize,
  ) {
    final border = pw.TableBorder.all(color: PdfColors.grey600, width: 0.45);
    return pw.Table(
      border: border,
      columnWidths: const {
        0: pw.FlexColumnWidth(0.65),
        1: pw.FlexColumnWidth(1.55),
        2: pw.FlexColumnWidth(1.15),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _cell('Sr.', bold: true, fontSize: 9.25, height: 11.3),
            _cell('Taka No.', bold: true, fontSize: 9.25, height: 11.3),
            _cell('Metres', bold: true, fontSize: 9.25, height: 11.3),
          ],
        ),
        for (var offset = 0; offset < 12; offset++)
          _takaRow(entries, range.startIndex, offset, bodyFontSize),
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _cell('Subtotal', bold: true, fontSize: 7.5, height: 11.3),
            _cell(
              '${entries.length} taka',
              bold: true,
              fontSize: 7.5,
              height: 11.3,
            ),
            _cell(
              _formatHundredths(
                entries.fold(
                  0,
                  (total, entry) => total + entry.metres.hundredths,
                ),
              ),
              bold: true,
              alignRight: true,
              fontSize: 7.5,
              height: 11.3,
            ),
          ],
        ),
      ],
    );
  }

  pw.TableRow _takaRow(
    List<ChallanTakaEntry> entries,
    int startIndex,
    int offset,
    double bodyFontSize,
  ) {
    final entry = offset < entries.length ? entries[offset] : null;
    return pw.TableRow(
      children: [
        _cell(
          entry == null ? '' : '${startIndex + offset + 1}',
          fontSize: bodyFontSize,
        ),
        _cell(entry?.takaNumber ?? '', fontSize: bodyFontSize),
        _cell(
          entry?.metres.formatted ?? '',
          alignRight: true,
          fontSize: bodyFontSize,
        ),
      ],
    );
  }

  pw.Widget _cell(
    String text, {
    bool bold = false,
    bool alignRight = false,
    required double fontSize,
    double height = 10.9,
  }) {
    if (text.isEmpty) {
      return pw.SizedBox(height: height);
    }
    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 0.9),
      alignment: alignRight
          ? pw.Alignment.centerRight
          : pw.Alignment.centerLeft,
      child: pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        alignment: alignRight
            ? pw.Alignment.centerRight
            : pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    );
  }

  pw.Widget _fitText(
    String value, {
    required double fontSize,
    bool bold = false,
    pw.Alignment alignment = pw.Alignment.centerLeft,
  }) {
    if (value.isEmpty) {
      return pw.SizedBox(height: fontSize);
    }
    return pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: alignment,
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _sectionLabel(String value) => pw.Text(
    value,
    style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
  );

  pw.Widget _signature(String label) {
    return pw.Column(
      children: [
        pw.Container(height: 0.4, color: PdfColors.grey700),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          textAlign: pw.TextAlign.center,
          maxLines: 2,
          style: const pw.TextStyle(fontSize: 8.5),
        ),
      ],
    );
  }

  String _date(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  String _formatHundredths(int hundredths) {
    final negative = hundredths < 0;
    final absolute = hundredths.abs();
    final whole = absolute ~/ 100;
    final fraction = absolute % 100;
    final digits = whole.toString();
    final grouped = digits.length <= 3
        ? digits
        : '${digits.substring(0, digits.length - 3).replaceAllMapped(RegExp(r'(\d)(?=(\d{2})+(?!\d))'), (match) => '${match[1]},')},${digits.substring(digits.length - 3)}';
    final suffix = '.${fraction.toString().padLeft(2, '0')}';
    return '${negative ? '-' : ''}$grouped$suffix';
  }

  String _gst(int basisPoints) {
    final whole = basisPoints ~/ 100;
    final fraction = basisPoints % 100;
    if (fraction == 0) return '$whole%';
    return '$whole.${fraction.toString().padLeft(2, '0')}%';
  }
}

class PrintingChallanPrintService implements ChallanPrintService {
  @override
  Future<void> printPdf(Challan challan, String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const FileSystemException(
        'The saved Challan PDF could not be found. Regenerate it first.',
      );
    }
    final bytes = await file.readAsBytes();
    await Printing.layoutPdf(
      name: 'Challan ${challan.documentNumber} - ${challan.financialYear}',
      format: PdfPageFormat.a4,
      onLayout: (_) async => bytes,
    );
  }
}
