import 'dart:typed_data';

import 'challan.dart';
import 'challan_taka_pdf_layout_policy.dart';

class ChallanPdfCopyLayout {
  const ChallanPdfCopyLayout({
    required this.challan,
    required this.takaGrid,
    required this.takaBlocks,
  });

  final Challan challan;
  final ChallanTakaGridLayout takaGrid;
  final List<List<ChallanTakaEntry>> takaBlocks;
}

class ChallanPdfLayout {
  const ChallanPdfLayout({required this.copies});

  final List<ChallanPdfCopyLayout> copies;

  factory ChallanPdfLayout.fromChallan(
    Challan challan, {
    ChallanTakaPdfLayoutPolicy policy = const ChallanTakaPdfLayoutPolicy(),
  }) {
    final takaGrid = policy.layoutFor(challan.takaEntries.length);
    final blocks = takaGrid.blocks
        .map(
          (range) => List<ChallanTakaEntry>.unmodifiable(
            challan.takaEntries.sublist(
              range.startIndex,
              range.endIndexExclusive,
            ),
          ),
        )
        .toList(growable: false);
    return ChallanPdfLayout(
      copies: [
        ChallanPdfCopyLayout(
          challan: challan,
          takaGrid: takaGrid,
          takaBlocks: blocks,
        ),
        ChallanPdfCopyLayout(
          challan: challan,
          takaGrid: takaGrid,
          takaBlocks: blocks,
        ),
      ],
    );
  }
}

class GeneratedChallanPdf {
  const GeneratedChallanPdf({
    required this.filePath,
    required this.contentSha256,
    required this.bytes,
    this.latestFilePath,
  });

  final String filePath;
  final String contentSha256;
  final Uint8List bytes;
  final String? latestFilePath;

  String get userFacingFilePath => latestFilePath ?? filePath;
}

abstract interface class ChallanPdfService {
  Future<Uint8List> buildPdf(Challan challan);

  Future<GeneratedChallanPdf> generateAndSave(Challan challan);
}

abstract interface class ChallanPrintService {
  Future<void> printPdf(Challan challan, String filePath);
}
