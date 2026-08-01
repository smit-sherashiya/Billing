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
        margin: const pw.EdgeInsets.all(12),
        build: (context) => pw.Column(
          children: [
            pw.Expanded(child: _buildCopy(layout.copies.first, logo)),
            pw.Container(
              height: 8,
              alignment: pw.Alignment.center,
              child: pw.Container(height: 0.7, color: PdfColors.grey700),
            ),
            pw.Expanded(child: _buildCopy(layout.copies.last, logo)),
          ],
        ),
      ),
    );
    return document.save();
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
      filePath: files.revisionFilePath,
      latestFilePath: files.latestFilePath,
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
        border: pw.Border.all(color: PdfColors.grey800, width: 0.7),
      ),
      padding: const pw.EdgeInsets.all(5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.SizedBox(
            height: 42,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 58,
                  child: logo == null
                      ? pw.Center(
                          child: _fitText(
                            company.displayName,
                            fontSize: 8,
                            bold: true,
                          ),
                        )
                      : pw.Image(logo, fit: pw.BoxFit.contain),
                ),
                pw.SizedBox(width: 5),
                pw.Expanded(
                  flex: 3,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _fitText(
                        company.legalBusinessName,
                        fontSize: 10,
                        bold: true,
                      ),
                      _fitText(companyAddress, fontSize: 5.4),
                      _fitText(
                        'Mobile: ${company.mobileNumber}'
                        '${company.email == null ? '' : ' | ${company.email}'}',
                        fontSize: 5.2,
                      ),
                      _fitText(
                        'GSTIN: ${company.gstin} | PAN: ${company.pan} | State: ${company.stateCode}',
                        fontSize: 5.2,
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 5),
                pw.SizedBox(
                  width: 125,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _fitText('DELIVERY CHALLAN', fontSize: 9, bold: true),
                      _fitText(
                        'Challan No: ${challan.documentNumber}',
                        fontSize: 6.2,
                        bold: true,
                      ),
                      _fitText(
                        'Date: ${_date(challan.challanDate)}',
                        fontSize: 5.8,
                      ),
                      _fitText('FY: ${challan.financialYear}', fontSize: 5.4),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.Container(height: 0.5, color: PdfColors.grey700),
          pw.SizedBox(
            height: 36,
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3, right: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _fitText(
                          'Party: ${party.partyName}',
                          fontSize: 6.4,
                          bold: true,
                        ),
                        _fitText(partyAddress, fontSize: 5.2),
                        _fitText(
                          'GSTIN: ${party.gstin ?? '-'} | State: ${party.billingStateCode ?? '-'}',
                          fontSize: 5.1,
                        ),
                      ],
                    ),
                  ),
                ),
                pw.Container(width: 0.5, color: PdfColors.grey500),
                pw.Expanded(
                  flex: 2,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3, left: 4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _fitText(
                          'Quality: ${challan.quality.qualityName}',
                          fontSize: 5.8,
                          bold: true,
                        ),
                        _fitText(
                          'HSN: ${challan.quality.hsnSac} | Unit: ${challan.quality.unit} | GST: ${_gst(challan.quality.gstRateBasisPoints)}',
                          fontSize: 5.1,
                        ),
                        _fitText('Broker: $broker', fontSize: 5.4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.Container(height: 0.5, color: PdfColors.grey700),
          pw.SizedBox(height: 3),
          pw.Expanded(child: _buildTakaGrid(copy)),
          pw.SizedBox(height: 3),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600, width: 0.5),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Total Taka: ${challan.totalTaka}',
                    style: pw.TextStyle(
                      fontSize: 6.2,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'Total Metres: ${challan.totalMetresFormatted}',
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                      fontSize: 6.2,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 2),
          pw.SizedBox(
            height: 23,
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    'Remark: ${challan.remarks ?? '-'}',
                    maxLines: 3,
                    style: const pw.TextStyle(fontSize: 5),
                  ),
                ),
                pw.SizedBox(width: 5),
                pw.Expanded(
                  child: pw.Center(
                    child: pw.Text(
                      'NO DYEING GUARANTEE',
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 5.4,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.Spacer(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              _signature('Buyer\'s Sign'),
              _signature('Checked By'),
              _signature(
                'Authorised Signatory\n${company.authorisedSignatoryName}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTakaGrid(ChallanPdfCopyLayout copy) {
    return pw.LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints!.maxWidth;
        final gap = copy.takaGrid.blockGapPoints;
        final approvedFourBlockGaps =
            gap * (ChallanTakaPdfLayoutPolicy.maximumBlocks - 1);
        final blockWidth =
            (availableWidth - approvedFourBlockGaps) *
            copy.takaGrid.blockWidthFraction;
        final contentWidth =
            blockWidth * copy.takaGrid.blockCount +
            gap * (copy.takaGrid.blockCount - 1);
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
  ) {
    final border = pw.TableBorder.all(color: PdfColors.grey600, width: 0.35);
    return pw.Table(
      border: border,
      columnWidths: const {
        0: pw.FlexColumnWidth(0.65),
        1: pw.FlexColumnWidth(1.55),
        2: pw.FlexColumnWidth(1.15),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _cell('Sr.', bold: true),
            _cell('Taka No.', bold: true),
            _cell('Meters', bold: true),
          ],
        ),
        for (var offset = 0; offset < 12; offset++)
          _takaRow(entries, range.startIndex, offset),
      ],
    );
  }

  pw.TableRow _takaRow(
    List<ChallanTakaEntry> entries,
    int startIndex,
    int offset,
  ) {
    final entry = offset < entries.length ? entries[offset] : null;
    return pw.TableRow(
      children: [
        _cell(entry == null ? '' : '${startIndex + offset + 1}'),
        _cell(entry?.takaNumber ?? ''),
        _cell(entry?.metres.formatted ?? '', alignRight: true),
      ],
    );
  }

  pw.Widget _cell(String text, {bool bold = false, bool alignRight = false}) {
    if (text.isEmpty) {
      return pw.SizedBox(height: 8.4);
    }
    return pw.Container(
      height: 8.4,
      padding: const pw.EdgeInsets.symmetric(horizontal: 1.2, vertical: 0.6),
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
            fontSize: 4.3,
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
  }) {
    if (value.isEmpty) {
      return pw.SizedBox(height: fontSize);
    }
    return pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.centerLeft,
      child: pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _signature(String label) {
    return pw.SizedBox(
      width: 120,
      child: pw.Column(
        children: [
          pw.Container(height: 0.4, color: PdfColors.grey700),
          pw.SizedBox(height: 2),
          pw.Text(
            label,
            textAlign: pw.TextAlign.center,
            maxLines: 2,
            style: const pw.TextStyle(fontSize: 5),
          ),
        ],
      ),
    );
  }

  String _date(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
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
