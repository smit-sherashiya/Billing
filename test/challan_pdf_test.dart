import 'dart:convert';
import 'dart:io';

import 'package:dreamt_billing/features/challans/data/local_challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';

void main() {
  test('PDF uses the saved declaration independently from Remark', () async {
    final bytes = await LocalChallanPdfService().buildPdf(
      testChallan(
        takaCount: 1,
        declaration: 'CUSTOM SAVED DECLARATION',
        remarks: 'Independent saved remark',
      ),
    );
    final source = latin1.decode(bytes, allowInvalid: true);

    expect(source, contains('[(CUSTOM)]'));
    expect(source, contains('[(SAVED)]'));
    expect(source, contains('[(DECLARATION)]'));
    expect(source, contains('[(Independent)]'));
    expect(source, contains('[(remark)]'));
    expect(source, isNot(contains('[(DYEING)]')));
  });

  test('adaptive fixtures remain exactly one A4 page', () async {
    final service = LocalChallanPdfService();
    for (final count in [1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, 48]) {
      final bytes = await service.buildPdf(testChallan(takaCount: count));
      final source = latin1.decode(bytes, allowInvalid: true);
      expect(
        RegExp(r'/Type\s*/Page\b').allMatches(source),
        hasLength(1),
        reason: '$count Taka fixture must have one page',
      );
      expect(
        RegExp(
          r'/MediaBox\s*\[0 0 595\.2755[0-9]* 841\.8897[0-9]*\]',
        ).hasMatch(source),
        isTrue,
        reason: '$count Taka fixture must use A4 dimensions',
      );
    }
  });

  test('adaptive copies retain exact totals and leading-zero taka', () {
    for (final count in [1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, 48]) {
      final challan = testChallan(takaCount: count);
      final layout = ChallanPdfLayout.fromChallan(challan);
      final expectedBlocks = (count + 11) ~/ 12;

      for (final copy in layout.copies) {
        expect(copy.takaGrid.blockCount, expectedBlocks);
        expect(copy.takaBlocks, hasLength(expectedBlocks));
        expect(copy.takaBlocks.expand((block) => block), hasLength(count));
        expect(copy.challan.totalTaka, count);
        expect(
          copy.challan.totalMetresHundredths,
          challan.totalMetresHundredths,
        );
        expect(copy.takaBlocks.first.first.takaNumber, '0001');
      }
    }
  });

  test(
    '48-Taka PDF has two copies, four blocks and exact repeated data',
    () async {
      final service = LocalChallanPdfService();
      final challan = testChallan(
        takaCount: 48,
        partyName:
            'AARAV INTERNATIONAL TEXTILES AND FABRICS PRIVATE LIMITED SURAT',
        brokerName: 'MEHTA NATIONAL TEXTILE BROKERAGE SERVICES',
        qualityName: 'MOSS MELO JEQARD BORDAR PREMIUM LONG QUALITY DESCRIPTION',
        remarks: List.filled(180, 'R').join(),
      );
      final layout = ChallanPdfLayout.fromChallan(challan);
      final bytes = await service.buildPdf(challan);
      final source = latin1.decode(bytes, allowInvalid: true);

      expect(layout.copies, hasLength(2));
      expect(
        layout.copies.first.challan.toSnapshotJson(),
        layout.copies.last.challan.toSnapshotJson(),
      );
      for (final copy in layout.copies) {
        expect(copy.takaBlocks, hasLength(4));
        expect(copy.takaBlocks.every((block) => block.length == 12), isTrue);
        expect(
          copy.takaBlocks.expand((block) => block).whereType(),
          hasLength(48),
        );
        expect(copy.challan.totalTaka, 48);
        expect(copy.challan.totalMetresHundredths, 120012);
        expect(copy.challan.company.displayName, 'JAY TEX');
        expect(copy.challan.remarks, hasLength(180));
      }
      expect(RegExp(r'/Type\s*/Page\b').allMatches(source), hasLength(1));
      expect(source, isNot(contains('SpeedyBill')));
    },
  );

  test(
    'generated filename is stable and includes FY, number and revision',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'dreamt_billing_pdf_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final service = LocalChallanPdfService(
        supportDirectory: () async => directory,
      );
      final generated = await service.generateAndSave(
        testChallan(takaCount: 1),
      );

      expect(
        generated.filePath,
        endsWith(
          '2026-27${Platform.pathSeparator}Challans'
          '${Platform.pathSeparator}Challan_42_r001.pdf',
        ),
      );
      expect(await File(generated.filePath).exists(), isTrue);
      expect(
        generated.latestFilePath,
        endsWith(
          '2026-27${Platform.pathSeparator}Challans'
          '${Platform.pathSeparator}Challan_42.pdf',
        ),
      );
      expect(await File(generated.latestFilePath!).exists(), isTrue);
      expect(generated.contentSha256, hasLength(64));
    },
  );
}
