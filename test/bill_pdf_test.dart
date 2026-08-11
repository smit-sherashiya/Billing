import 'dart:convert';
import 'dart:io';

import 'package:dreamt_billing/features/bills/data/local_bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_validation_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/bill_test_data.dart';
import 'helpers/challan_test_data.dart';
import 'helpers/image_test_data.dart';

void main() {
  test(
    'cancelled Bill is visibly marked without changing A4 geometry',
    () async {
      final bytes = await LocalBillPdfService().buildPdf(
        testBill(
          status: BillStatus.cancelled,
          cancellationReason: 'Customer cancelled order',
          revision: 3,
        ),
      );
      final source = latin1.decode(bytes, allowInvalid: true);

      expect('[(CANCELLED)]'.allMatches(source), hasLength(1));
      expect(RegExp(r'/Type\s*/Page\b').allMatches(source), hasLength(1));
      expect(
        RegExp(
          r'/MediaBox\s*\[0 0 595\.2755[0-9]* 841\.8897[0-9]*\]',
        ).hasMatch(source),
        isTrue,
      );
    },
  );

  test('same-state Bill is exactly one A4 page without IGST', () async {
    final service = LocalBillPdfService();
    final bytes = await service.buildPdf(testBill());
    final source = latin1.decode(bytes, allowInvalid: true);
    expect(RegExp(r'/Type\s*/Page\b').allMatches(source), hasLength(1));
    expect(
      RegExp(
        r'/MediaBox\s*\[0 0 595\.2755[0-9]* 841\.8897[0-9]*\]',
      ).hasMatch(source),
      isTrue,
    );
    expect(source, isNot(contains('SpeedyBill')));
    expect(source, isNot(contains('IGST')));
  });

  test(
    'Bill keeps substantial reserved table space and exactly one Total row',
    () async {
      final source = latin1.decode(
        await LocalBillPdfService().buildPdf(testBill()),
        allowInvalid: true,
      );

      expect(
        LocalBillPdfService.reservedGoodsTableHeight,
        greaterThanOrEqualTo(90),
      );
      expect('[(TOTAL)]'.allMatches(source), hasLength(1));
      expect(source, isNot(contains('[(Subtotal)]')));
    },
  );

  test('Bill copy labels default on and can be disabled', () async {
    final enabled = latin1.decode(
      await LocalBillPdfService().buildPdf(testBill()),
      allowInvalid: true,
    );
    final disabled = latin1.decode(
      await LocalBillPdfService(
        copyLabelsEnabledLoader: () async => false,
      ).buildPdf(testBill()),
      allowInvalid: true,
    );

    for (final token in ['Original', 'Duplicate', 'Triplicate']) {
      expect(enabled, contains('[($token)]'));
      expect(disabled, isNot(contains('[($token)]')));
    }
  });

  test(
    'Bill header uses business snapshot email and keeps profile content',
    () async {
      final source = latin1.decode(
        await LocalBillPdfService().buildPdf(testBill()),
        allowInvalid: true,
      );

      expect(source, contains('[(accounts@jaytex.example)]'));
      expect(source, contains('[(Bank)]'));
      expect(source, contains('[(Terms)]'));
      expect(source, contains('[(Conditions)]'));
      expect(source, contains('[(BILL)]'));
      expect(source, contains('[(NO.)]'));
      expect(source, isNot(contains('[(Pre-Round)]')));
      expect(source, isNot(contains('[(Round-Off)]')));
    },
  );

  test(
    'empty Bill Remark keeps writing space without printing a dash',
    () async {
      final source = latin1.decode(
        await LocalBillPdfService().buildPdf(testBill(remark: null)),
        allowInvalid: true,
      );
      final remarkArea = _betweenLast(source, '[(Bill)]', '[(Calculation)]');

      expect(remarkArea, isNot(contains('[(-)]')));
      expect(remarkArea, isNot(contains(r'[(\055)]')));
    },
  );

  test(
    'PDF loads the historical logo snapshot and has a true no-logo layout',
    () async {
      final requestedAssetIds = <String?>[];
      final service = LocalBillPdfService(
        assetLoader: (assetId) async {
          if (assetId != null) requestedAssetIds.add(assetId);
          return assetId == 'historical-logo'
              ? transparentPngBytes(width: 180, height: 72)
              : null;
        },
      );

      final withLogo = latin1.decode(
        await service.buildPdf(testBill(logoAssetId: 'historical-logo')),
        allowInvalid: true,
      );
      final withoutLogo = latin1.decode(
        await LocalBillPdfService().buildPdf(testBill()),
        allowInvalid: true,
      );

      expect(requestedAssetIds, ['historical-logo']);
      expect(withLogo, contains('/Subtype/Image'));
      expect(withoutLogo, isNot(contains('/Subtype/Image')));
    },
  );

  test('legacy interstate Bill cannot generate a v1.0 PDF', () async {
    await expectLater(
      LocalBillPdfService().buildPdf(testBill(interstate: true)),
      throwsA(isA<BillValidationException>()),
    );
  });

  test('an existing legacy IGST PDF cannot be printed', () async {
    await expectLater(
      PrintingBillPrintService().printPdf(
        testBill(interstate: true),
        'legacy-igst.pdf',
      ),
      throwsA(isA<BillValidationException>()),
    );
  });

  test(
    'reference Bill PDF uses persisted exact calculation and snapshots',
    () async {
      final bill = testBill(longContent: true);
      final calculation = bill.calculation!;
      expect(calculation.taxableAmountPaise, 7871825);
      expect(calculation.cgstPaise, 196796);
      expect(calculation.sgstPaise, 196796);
      expect(calculation.preRoundTotalPaise, 8265417);
      expect(calculation.roundOffPaise, -17);
      expect(calculation.finalAmountPaise, 8265400);
      expect(bill.company.displayName, 'JAY TEX');
      expect(bill.company.bankName, isNotEmpty);
      expect(bill.company.invoiceTerms, isNotEmpty);

      final bytes = await LocalBillPdfService().buildPdf(bill);
      final source = latin1.decode(bytes, allowInvalid: true);
      expect(source, contains('[(Taxable)]'));
      expect(source, contains('[(CGST)]'));
      expect(source, contains('[(SGST)]'));
      expect(source, contains('[(FINAL)]'));
      expect(source, contains('[(Sale)]'));
      expect(source, contains('[(78,718.25)]'));
      expect(source, contains('[(82,654.00)]'));
      expect(source, isNot(contains('[(Pre-Round)]')));
      expect(source, isNot(contains('[(Round-Off)]')));
    },
  );

  test(
    'generated current filename is canonical without revision clutter',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'dreamt_billing_bill_pdf_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final service = LocalBillPdfService(
        supportDirectory: () async => directory,
      );
      final generated = await service.generateAndSave(testBill(revision: 3));

      expect(
        generated.filePath,
        endsWith(
          '2026-27${Platform.pathSeparator}Bills'
          '${Platform.pathSeparator}Bill_42.pdf',
        ),
      );
      expect(await File(generated.filePath).exists(), isTrue);
      expect(
        generated.latestFilePath,
        endsWith(
          '2026-27${Platform.pathSeparator}Bills'
          '${Platform.pathSeparator}Bill_42.pdf',
        ),
      );
      expect(await File(generated.latestFilePath!).exists(), isTrue);
      expect(generated.filePath, generated.latestFilePath);
      expect(
        await File(
          generated.filePath,
        ).parent.list().where((entry) => entry is File).length,
        1,
      );
      expect(generated.contentSha256, hasLength(64));
    },
  );

  test(
    'current Bill uses rate 65 while historical rendering keeps rate 55 and the original snapshot',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'speedybill_current_bill_pdf_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final originalCompany = testCompanySnapshot(
        legalBusinessName: 'Demo Textile Traders',
        displayName: 'Demo Textile Traders',
        logoAssetId: 'original-logo',
      );
      final service = LocalBillPdfService(
        supportDirectory: () async => directory,
        assetLoader: (_) async => null,
      );
      final historical = testBill(
        revision: 1,
        rate: '55.00',
        companySnapshot: originalCompany,
      );
      final current = testBill(
        revision: 2,
        rate: '65.00',
        companySnapshot: originalCompany,
      );

      final historicalSource = latin1.decode(
        await service.buildPdf(historical),
        allowInvalid: true,
      );
      final generated = await service.generateAndSave(current);
      final currentSource = latin1.decode(
        await File(generated.filePath).readAsBytes(),
        allowInvalid: true,
      );

      expect(historicalSource, contains('[(55.00)]'));
      expect(currentSource, contains('[(65.00)]'));
      expect(currentSource, isNot(contains('[(55.00)]')));
      expect(currentSource, contains('[(Demo)]'));
      expect(currentSource, contains('[(Textile)]'));
      expect(currentSource, contains('[(Traders)]'));
      expect(currentSource, isNot(contains('[(Tex)]')));
      expect(generated.filePath, endsWith('Bill_42.pdf'));
    },
  );

  test(
    'deleted Bill PDF and Bills directory are recreated on demand',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'speedybill_missing_bill_pdf_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final service = LocalBillPdfService(
        supportDirectory: () async => directory,
      );
      final bill = testBill(revision: 2, rate: '65.00');
      final first = await service.generateAndSave(bill);
      final billsFolder = File(first.filePath).parent;
      await billsFolder.delete(recursive: true);

      final recovered = await service.generateAndSave(bill);

      expect(recovered.filePath, first.filePath);
      expect(await File(recovered.filePath).exists(), isTrue);
      final source = latin1.decode(
        await File(recovered.filePath).readAsBytes(),
        allowInvalid: true,
      );
      expect(source, contains('[(65.00)]'));
    },
  );
}

String _betweenLast(String source, String start, String end) {
  final startIndex = source.lastIndexOf(start);
  final endIndex = source.indexOf(end, startIndex + start.length);
  expect(startIndex, greaterThanOrEqualTo(0));
  expect(endIndex, greaterThan(startIndex));
  return source.substring(startIndex, endIndex);
}
