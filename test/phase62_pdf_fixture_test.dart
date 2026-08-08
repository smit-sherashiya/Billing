import 'dart:convert';
import 'dart:io';

import 'package:dreamt_billing/features/bills/data/local_bill_pdf_service.dart';
import 'package:dreamt_billing/features/challans/data/local_challan_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/bill_test_data.dart';
import 'helpers/challan_test_data.dart';
import 'helpers/image_test_data.dart';

void main() {
  test('generate Phase 6.2 logo and fallback PDF fixtures', () async {
    final output = Directory('output/pdf/phase62');
    await output.create(recursive: true);
    final logo = transparentPngBytes(width: 180, height: 72);
    final challans = LocalChallanPdfService(
      assetLoader: (id) async =>
          id == 'document-logo' || id == 'historical-logo' ? logo : null,
    );
    final bills = LocalBillPdfService(
      assetLoader: (id) async =>
          id == 'document-logo' || id == 'historical-logo' ? logo : null,
    );
    final fixtures = <String, Future<List<int>>>{
      'challan_transparent_logo_48.pdf': challans.buildPdf(
        testChallan(takaCount: 48, logoAssetId: 'document-logo'),
      ),
      'challan_no_logo_48.pdf': challans.buildPdf(testChallan(takaCount: 48)),
      'challan_empty_remark_custom_declaration.pdf': challans.buildPdf(
        testChallan(
          takaCount: 12,
          remarks: null,
          declaration: 'CUSTOM SAVED DECLARATION',
        ),
      ),
      'challan_long_content_logo_30.pdf': challans.buildPdf(
        testChallan(
          takaCount: 30,
          logoAssetId: 'document-logo',
          partyName:
              'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT',
          brokerName: 'MEHTA NATIONAL TEXTILE BROKERAGE SERVICES',
          qualityName:
              'MOSS MELO JEQARD BORDAR PREMIUM LONG QUALITY DESCRIPTION',
          remarks: List.filled(180, 'R').join(),
        ),
      ),
      'bill_company_logo.pdf': bills.buildPdf(
        testBill(logoAssetId: 'document-logo'),
      ),
      'bill_long_content_logo.pdf': bills.buildPdf(
        testBill(longContent: true, logoAssetId: 'document-logo'),
      ),
      'bill_no_logo.pdf': bills.buildPdf(testBill()),
      'bill_empty_remark.pdf': bills.buildPdf(testBill(remark: null)),
      'bill_historical_logo_snapshot.pdf': bills.buildPdf(
        testBill(logoAssetId: 'historical-logo'),
      ),
    };
    for (final entry in fixtures.entries) {
      final bytes = await entry.value;
      await File(
        '${output.path}/${entry.key}',
      ).writeAsBytes(bytes, flush: true);
      expect(_pageCount(bytes), 1, reason: entry.key);
    }
  });
}

int _pageCount(List<int> bytes) => RegExp(
  r'/Type\s*/Page\b',
).allMatches(latin1.decode(bytes, allowInvalid: true)).length;
