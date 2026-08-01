import 'dart:typed_data';

import 'bill.dart';

class GeneratedBillPdf {
  const GeneratedBillPdf({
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

abstract interface class BillPdfService {
  Future<Uint8List> buildPdf(Bill bill);

  Future<GeneratedBillPdf> generateAndSave(Bill bill);
}

abstract interface class BillPrintService {
  Future<void> printPdf(Bill bill, String filePath);
}
