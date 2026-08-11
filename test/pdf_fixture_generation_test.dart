import 'dart:io';

import 'package:dreamt_billing/features/challans/data/local_challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';

void main() {
  test(
    'generate Phase 6.1 adaptive Challan PDF verification fixtures',
    () async {
      final output = Directory('output/pdf/adaptive');
      await output.create(recursive: true);
      final service = LocalChallanPdfService();

      final cancelled = await service.buildPdf(
        testChallan(
          takaCount: 12,
          status: ChallanStatus.cancelled,
          cancellationReason: 'Cancelled fixture',
          revision: 2,
        ),
      );
      await File(
        '${output.path}/challan_cancelled.pdf',
      ).writeAsBytes(cancelled, flush: true);

      for (final count in [1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, 48]) {
        final bytes = await service.buildPdf(testChallan(takaCount: count));
        await File(
          '${output.path}/challan_${count.toString().padLeft(2, '0')}_taka.pdf',
        ).writeAsBytes(bytes, flush: true);
      }

      final maximumRemark = List.filled(180, 'R').join();
      final longContentBytes = await service.buildPdf(
        testChallan(
          takaCount: 30,
          partyName:
              'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT',
          brokerName: 'MEHTA NATIONAL TEXTILE BROKERAGE SERVICES',
          qualityName:
              'MOSS MELO JEQARD BORDAR PREMIUM LONG QUALITY DESCRIPTION',
          remarks: maximumRemark,
          metresOverride: '999999999999.99',
        ),
      );
      final longContent = File(
        '${output.path}/challan_30_taka_long_content.pdf',
      );
      await longContent.writeAsBytes(longContentBytes, flush: true);
      expect(await longContent.length(), greaterThan(1000));

      final legacyReferenceBytes = await service.buildPdf(
        testChallan(
          takaCount: 48,
          partyName:
              'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT',
          brokerName: 'MEHTA NATIONAL TEXTILE BROKERAGE SERVICES',
          qualityName:
              'MOSS MELO JEQARD BORDAR PREMIUM LONG QUALITY DESCRIPTION',
          remarks: maximumRemark,
        ),
      );
      final legacyReference = File(
        '${output.path}/challan_48_taka_reference.pdf',
      );
      await legacyReference.writeAsBytes(legacyReferenceBytes, flush: true);
      expect(await legacyReference.length(), greaterThan(1000));
    },
  );
}
