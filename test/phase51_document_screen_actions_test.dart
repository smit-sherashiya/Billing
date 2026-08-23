import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/services/document_pdf_storage_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/bills/domain/bill_pdf_service.dart';
import 'package:dreamt_billing/features/bills/domain/bill_repository.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_pdf_service.dart';
import 'package:dreamt_billing/features/challans/domain/challan_repository.dart';
import 'package:dreamt_billing/features/transactions/presentation/transaction_row.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets(
    'linked Challan and Bill replace each other without a route loop',
    (tester) async {
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);

      harness.router.go('/challans/${challan.id}');
      await harness.pump(tester);
      expect(find.text('Open Bill'), findsOneWidget);
      expect(find.textContaining('Challan ${challan.id}'), findsWidgets);
      await tester.tap(find.text('Open Bill'));
      await harness.pump(tester);
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/bills/${bill.id}',
      );

      await tester.tap(find.byKey(const Key('bill-view-challan-action')));
      await harness.pump(tester);
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/challans/${challan.id}',
      );
      expect(harness.router.canPop(), isFalse);
    },
  );

  testWidgets('unbilled Challan cancellation confirmation is explicit', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();

    harness.router.go('/challans/${challan.id}');
    await harness.pump(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(
      find.text('Cancel Challan ${challan.documentNumber}?'),
      findsOneWidget,
    );
    expect(find.textContaining('remain in History'), findsOneWidget);
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    expect(find.text('Keep Challan'), findsOneWidget);
    expect(find.text('Cancel Challan'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Cancel Challan'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'linked cancellation confirms the pair and shows persistent cancelled actions',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);

      harness.router.go('/challans/${challan.id}');
      await harness.pump(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(
        find.text('Cancel Challan ${challan.documentNumber}?'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Bill ${bill.documentNumber} is linked'),
        findsOneWidget,
      );
      expect(find.textContaining('Both the Challan and Bill'), findsOneWidget);
      expect(find.textContaining('cannot be undone'), findsOneWidget);
      expect(find.text('Keep Documents'), findsOneWidget);
      final cancelBoth = find.widgetWithText(FilledButton, 'Cancel Both');
      expect(tester.widget<FilledButton>(cancelBoth).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'Cancellation reason'),
        'Customer cancelled order',
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(cancelBoth).onPressed, isNotNull);
      await tester.tap(cancelBoth);
      await _pumpUntil(tester, find.text('CANCELLED'));

      expect(
        find.text(
          'CHALLAN ${challan.documentNumber} + BILL ${bill.documentNumber}',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Both linked documents have been cancelled.'),
        findsOneWidget,
      );
      expect(find.text('View History'), findsOneWidget);
      expect(find.text('Open PDFs'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Open Bill'), findsNothing);
      expect(
        (await harness.challans.getById(challan.id))!.status,
        ChallanStatus.cancelled,
      );
      expect(
        (await harness.bills.getById(bill.id))!.status,
        BillStatus.cancelled,
      );

      harness.router.go('/bills/${bill.id}');
      await harness.pump(tester);
      expect(find.text('CANCELLED'), findsOneWidget);
      expect(find.text('View History'), findsOneWidget);
      expect(find.text('Open PDF'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Edit Bill'), findsNothing);
      expect(find.text('Cancel Bill'), findsNothing);
    },
  );

  testWidgets(
    'new Challan validates Done, saves before PDF, prints and opens one Bill',
    (tester) async {
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      await harness.openNewChallan(tester);

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(_iconEnabled(tester), isFalse);
      expect(_trailingEnabled(tester), isFalse);

      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Required'), findsWidgets);

      await _completeChallanRow(tester);
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(find.text('Edit'), findsOneWidget);
      expect(_iconEnabled(tester), isFalse);

      await tester.tap(find.text('Save'));
      await _pumpUntil(tester, find.text('Saved'));
      final saved = (await harness.challans.listForFinancialYear(
        '2026-27',
      )).single;
      await tester.pump();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/challans/${saved.id}/edit',
      );
      expect(harness.challanPdf.persistedBeforeGenerate, isTrue);
      expect(find.text('Saved'), findsWidgets);
      expect(_iconEnabled(tester), isTrue);
      expect(_trailingEnabled(tester), isTrue);
      expect(find.text('Open Folder'), findsOneWidget);
      expect(
        File(
          '${harness.root.path}${Platform.pathSeparator}2026-27'
          '${Platform.pathSeparator}Challans'
          '${Platform.pathSeparator}Challan_${saved.documentNumber}.pdf',
        ).existsSync(),
        isTrue,
      );

      await tester.tap(find.byKey(const Key('document-print-action')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(harness.challanPrint.calls, 1);

      await tester.tap(find.text('Generate Bill'));
      await _pumpUntil(tester, find.text('Bill inputs'));
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/challans/${saved.id}/bill',
      );
      expect((await harness.bills.getByChallanId(saved.id)), isNotNull);

      harness.router.go('/challans/${saved.id}/edit');
      await _pumpUntil(tester, find.text('Open Bill'));
      expect(find.text('Open Bill'), findsOneWidget);
      await tester.tap(find.text('Open Bill'));
      await _pumpUntil(tester, find.text('Bill inputs'));
      expect(
        (await harness.database.select(harness.database.bills).get()),
        hasLength(1),
      );
    },
  );

  testWidgets('editing a saved Challan immediately disables document actions', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final saved = await harness.saveChallan();
    harness.router.go('/challans/${saved.id}/edit');
    await harness.pump(tester);

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Saved'), findsWidgets);
    expect(_iconEnabled(tester), isTrue);
    expect(_trailingEnabled(tester), isTrue);

    await tester.tap(find.text('Edit'));
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    expect(_iconEnabled(tester), isFalse);
    expect(_trailingEnabled(tester), isFalse);

    await _pressShortcut(tester, LogicalKeyboardKey.keyE);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(_iconEnabled(tester), isFalse);
  });

  testWidgets('Challan PDF failure keeps number and Retry PDF is idempotent', (
    tester,
  ) async {
    final harness = (await tester.runAsync(
      () => _Harness.create(failFirstChallanPdf: true),
    ))!;
    addTearDown(harness.dispose);
    await harness.openNewChallan(tester);
    await _completeChallanRow(tester);

    await tester.tap(find.text('Save'));
    await _pumpUntil(tester, find.text('Retry PDF'));
    final afterFailure = await harness.challans.listForFinancialYear('2026-27');
    expect(afterFailure, hasLength(1));
    expect(afterFailure.single.documentNumber, 1);
    expect(find.text('Retry PDF'), findsOneWidget);
    expect(_iconEnabled(tester), isFalse);
    expect(_trailingEnabled(tester), isFalse);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final retryAction = find.descendant(
      of: find.byKey(const Key('document-save-action')),
      matching: find.text('Retry PDF'),
    );
    ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('document-save-action'))),
    ).clearSnackBars();
    await tester.pumpAndSettle();
    await tester.ensureVisible(retryAction);
    await tester.pump();
    await tester.tap(retryAction);
    await _pumpUntil(tester, find.text('Saved'));
    final afterRetry = await harness.challans.listForFinancialYear('2026-27');
    expect(afterRetry, hasLength(1));
    expect(afterRetry.single.documentNumber, 1);
    expect(afterRetry.single.currentRevision, 1);
    expect(find.text('Saved'), findsWidgets);
    expect(_iconEnabled(tester), isTrue);
  });

  testWidgets(
    'newer Challan revision with failed PDF stays unavailable after Details reopen',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final previousFlutterErrorHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (details.exceptionAsString().contains(
          'A RenderFlex overflowed by 20 pixels on the right',
        )) {
          return;
        }
        previousFlutterErrorHandler?.call(details);
      };
      addTearDown(() => FlutterError.onError = previousFlutterErrorHandler);
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final saved = await harness.saveChallan();
      expect(
        (await harness.challans.getCurrentPdf(saved.id))!.revisionNumber,
        saved.currentRevision,
      );

      harness.challanPdf.failNext = true;
      final outcome = await harness.container
          .read(challanApplicationServiceProvider)
          .saveEdit(saved.id, _editedChallanDraft(saved));

      expect(outcome.pdfGenerated, isFalse);
      expect(outcome.challan.currentRevision, saved.currentRevision + 1);
      expect(await harness.challans.getCurrentPdf(saved.id), isNull);
      expect(
        (await harness.challans.getById(saved.id))!.currentPdfPath,
        isNull,
      );

      harness.router.go('/challans/${saved.id}');
      await harness.pump(tester);

      expect(
        find.text('PDF unavailable for the current revision.'),
        findsOneWidget,
      );
      expect(find.text('Regenerate'), findsOneWidget);
      expect(find.text('Print'), findsNothing);
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('challan-linked-bill-action')),
            )
            .onPressed,
        isNull,
      );
      expect(harness.challanPrint.calls, 0);

      harness.router.go('/challans/${saved.id}/edit');
      await _pumpUntil(tester, find.byKey(const Key('document-print-action')));
      final retryAction = find.descendant(
        of: find.byKey(const Key('document-save-action')),
        matching: find.text('Retry PDF'),
      );
      expect(retryAction, findsOneWidget);
      expect(_iconEnabled(tester), isFalse);
      expect(_trailingEnabled(tester), isFalse);

      await tester.tap(retryAction);
      await _pumpUntil(tester, find.text('Saved'));
      expect(harness.challanPdf.attemptedRevisions.last, 2);
      expect(
        (await harness.challans.getCurrentPdf(saved.id))!.revisionNumber,
        2,
      );
    },
  );

  testWidgets(
    'Create Bill finalises into Bill Details without jumping to Transactions',
    (tester) async {
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      harness.router.go('/challans/${challan.id}');
      await harness.pump(tester);

      await tester.tap(find.byKey(const Key('challan-linked-bill-action')));
      await _pumpUntil(
        tester,
        find.widgetWithText(TextField, 'Rate per metre'),
      );

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Finalise Bill'), findsOneWidget);
      expect(_iconEnabled(tester), isFalse);
      await tester.enterText(
        find.widgetWithText(TextField, 'Rate per metre'),
        '26.50',
      );
      await _pressShortcut(tester, LogicalKeyboardKey.keyE);
      expect(find.text('Edit'), findsOneWidget);

      await _pressShortcut(tester, LogicalKeyboardKey.keyS);
      await _pumpUntil(tester, find.text('Bill revision timeline'));
      final bill = await harness.bills.getByChallanId(challan.id);
      expect(bill!.status, BillStatus.finalised);
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/bills/${bill.id}',
      );
      expect(find.text('Bill ${bill.documentNumber}'), findsWidgets);
      expect(find.text('Open PDF'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(
        File(
          '${harness.root.path}${Platform.pathSeparator}2026-27'
          '${Platform.pathSeparator}Bills'
          '${Platform.pathSeparator}Bill_${bill.documentNumber}.pdf',
        ).existsSync(),
        isTrue,
      );

      await tester.tap(find.text('Print'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(harness.billPrint.calls, 1);
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/bills/${bill.id}',
      );
    },
  );

  testWidgets('editing a Bill saves back into Bill Details', (tester) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();
    final bill = await harness.saveBill(challan);
    harness.router.go('/bills/${bill.id}');
    await harness.pump(tester);

    await tester.tap(find.text('Edit Bill'));
    await _pumpUntil(tester, find.byKey(const Key('document-edit-action')));
    await tester.tap(find.byKey(const Key('document-edit-action')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('bill-remark-field')),
      'Navigation regression revision',
    );
    await tester.tap(find.byKey(const Key('document-done-action')));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('document-save-action')),
        matching: find.text('Save'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await _pumpUntil(tester, find.text('Bill revision timeline'));

    expect(
      harness.router.routeInformationProvider.value.uri.path,
      '/bills/${bill.id}',
    );
    final revised = (await harness.bills.getById(bill.id))!;
    expect(revised.currentRevision, bill.currentRevision + 1);
    expect(revised.remark, 'Navigation regression revision');
  });

  testWidgets('Bill PDF actions remain on Bill Details', (tester) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();
    final bill = await harness.saveBill(challan);
    final detailsPath = '/bills/${bill.id}';
    harness.router.go(detailsPath);
    await harness.pump(tester);

    await tester.tap(find.text('Open PDF'));
    await _pumpUntilCondition(
      tester,
      () => harness.pdfStorage.openedPdfPaths.isNotEmpty,
    );
    expect(harness.pdfStorage.openedPdfPaths, hasLength(1));
    expect(harness.router.routeInformationProvider.value.uri.path, detailsPath);

    await tester.tap(find.text('Print'));
    await tester.pump();
    expect(harness.billPrint.calls, 1);
    expect(harness.router.routeInformationProvider.value.uri.path, detailsPath);

    final pdfCalls = harness.billPdf.attemptedRevisions.length;
    await tester.tap(find.text('Regenerate PDF'));
    await _pumpUntil(tester, find.text('Bill PDF regenerated.'));
    expect(harness.billPdf.attemptedRevisions, hasLength(pdfCalls + 1));
    expect(harness.router.routeInformationProvider.value.uri.path, detailsPath);
    await _pumpUntil(tester, find.text('Bill revision timeline'));
  });

  testWidgets(
    'Billed transaction opens Bill Details and Back returns to Transactions',
    (tester) async {
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);
      harness.router.go('/transactions');
      await harness.pump(tester);

      await _pumpUntil(
        tester,
        find.byKey(ValueKey('transaction-${challan.id}')),
      );
      expect(find.text('Billed'), findsOneWidget);
      expect(find.text('BILL ${bill.documentNumber}'), findsOneWidget);
      tester
          .widget<TransactionRow>(
            find.byKey(ValueKey('transaction-${challan.id}')),
          )
          .onTap!();
      await _pumpUntil(tester, find.text('Bill revision timeline'));
      expect(find.text('Bill ${bill.documentNumber}'), findsWidgets);
      expect(harness.router.canPop(), isTrue);

      await tester.tap(find.byKey(const Key('workflow-back-action')));
      await tester.pumpAndSettle();
      expect(
        harness.router.routeInformationProvider.value.uri.path,
        '/transactions',
      );
      expect(find.byKey(ValueKey('transaction-${challan.id}')), findsOneWidget);
      expect(find.text('Bill revision timeline'), findsNothing);
    },
  );

  testWidgets(
    'newer Bill revision with failed PDF stays unavailable after Details reopen',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final saved = await harness.saveBill(challan);
      expect(
        (await harness.bills.getCurrentPdf(saved.id))!.revisionNumber,
        saved.currentRevision,
      );

      harness.billPdf.failNext = true;
      final outcome = await harness.container
          .read(billApplicationServiceProvider)
          .saveEdit(saved.id, _editedBillDraft());

      expect(outcome.pdfGenerated, isFalse);
      expect(outcome.bill.currentRevision, saved.currentRevision + 1);
      expect(await harness.bills.getCurrentPdf(saved.id), isNull);
      expect((await harness.bills.getById(saved.id))!.currentPdfPath, isNull);

      harness.router.go('/bills/${saved.id}');
      await harness.pump(tester);

      expect(
        find.text('PDF unavailable for the current revision.'),
        findsOneWidget,
      );
      expect(find.text('Regenerate'), findsOneWidget);
      expect(find.text('Print'), findsNothing);
      expect(harness.billPrint.calls, 0);

      harness.router.go('/bills/${saved.id}/edit');
      await _pumpUntil(tester, find.byKey(const Key('document-print-action')));
      final retryAction = find.descendant(
        of: find.byKey(const Key('document-save-action')),
        matching: find.text('Retry PDF'),
      );
      expect(retryAction, findsOneWidget);
      expect(_iconEnabled(tester), isFalse);

      await tester.tap(retryAction);
      await _pumpUntil(tester, find.text('Saved'));
      expect(
        harness.billPdf.attemptedRevisions.last,
        outcome.bill.currentRevision,
      );
      expect(
        (await harness.bills.getCurrentPdf(saved.id))!.revisionNumber,
        outcome.bill.currentRevision,
      );
    },
  );

  testWidgets(
    'missing current PDFs never fall back to legacy revision files and can recover',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);
      final billCanonical = File(
        '${harness.root.path}${Platform.pathSeparator}2026-27'
        '${Platform.pathSeparator}Bills${Platform.pathSeparator}'
        'Bill_${bill.documentNumber}.pdf',
      );
      final billLegacy = File(
        '${billCanonical.parent.path}${Platform.pathSeparator}'
        'Bill_${bill.documentNumber}_r001.pdf',
      )..writeAsBytesSync([55], flush: true);
      billCanonical.deleteSync();

      harness.router.go('/bills/${bill.id}');
      await harness.pump(tester);
      expect(
        find.text('PDF unavailable for the current revision.'),
        findsOneWidget,
      );
      expect(find.text('Open PDF'), findsNothing);
      expect(find.text('Print'), findsNothing);
      await tester.tap(find.text('Regenerate'));
      await _pumpUntil(tester, find.text('Regenerate PDF'));
      expect(billCanonical.existsSync(), isTrue);
      expect(billLegacy.readAsBytesSync(), [55]);

      final challanCanonical = File(
        '${harness.root.path}${Platform.pathSeparator}2026-27'
        '${Platform.pathSeparator}Challans${Platform.pathSeparator}'
        'Challan_${challan.documentNumber}.pdf',
      );
      final challanLegacy = File(
        '${challanCanonical.parent.path}${Platform.pathSeparator}'
        'Challan_${challan.documentNumber}_r001.pdf',
      )..writeAsBytesSync([55], flush: true);
      challanCanonical.deleteSync();

      harness.router.go('/challans/${challan.id}');
      await harness.pump(tester);
      expect(
        find.text('PDF unavailable for the current revision.'),
        findsOneWidget,
      );
      expect(find.text('Open PDF'), findsNothing);
      expect(find.text('Print'), findsNothing);
      await tester.tap(find.text('Regenerate'));
      await _pumpUntil(tester, find.text('Regenerate PDF'));
      expect(challanCanonical.existsSync(), isTrue);
      expect(challanLegacy.readAsBytesSync(), [55]);
    },
  );

  testWidgets('tampered current PDFs are disabled until regeneration', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();
    final bill = await harness.saveBill(challan);
    final billRecord = (await harness.bills.getCurrentPdf(bill.id))!;
    File(billRecord.filePath).writeAsBytesSync([99, 98, 97], flush: true);

    harness.router.go('/bills/${bill.id}');
    await harness.pump(tester);
    expect(
      find.text('PDF unavailable for the current revision.'),
      findsOneWidget,
    );
    expect(find.text('Open PDF'), findsNothing);
    expect(find.text('Print'), findsNothing);

    await tester.tap(find.text('Regenerate'));
    await _pumpUntil(tester, find.text('Regenerate PDF'));
    expect(find.text('Open PDF'), findsOneWidget);
    expect(find.text('Print'), findsOneWidget);
  });

  testWidgets('unsaved navigation offers Save, Discard and Stay choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    await harness.openNewChallan(tester);

    await tester.tap(find.byIcon(Icons.groups_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Discard Changes'), findsOneWidget);
    expect(find.text('Stay Here'), findsOneWidget);

    await tester.tap(find.text('Stay Here'));
    await tester.pumpAndSettle();
    expect(
      harness.router.routeInformationProvider.value.uri.path,
      '/parties/${harness.partyId}/challans/new',
    );

    await tester.tap(find.byIcon(Icons.groups_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard Changes'));
    await tester.pumpAndSettle();
    expect(harness.router.routeInformationProvider.value.uri.path, '/parties');
  });

  testWidgets(
    'Challan and Bill keep one fixed floating Edit or Done mode action',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);

      harness.router.go('/challans/${challan.id}/edit');
      await harness.pump(tester);
      await _expectFixedEditDoneControl(
        tester,
        pageTitle: 'Challan ${challan.documentNumber}',
      );

      harness.router.go('/bills/${bill.id}/edit');
      await harness.pump(tester);
      await _expectFixedEditDoneControl(
        tester,
        pageTitle: 'Bill ${bill.documentNumber}',
      );
    },
  );

  testWidgets('both document action bars remain visible on narrow desktops', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);

    await harness.openNewChallan(tester);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.byTooltip('Print'), findsOneWidget);
    expect(find.text('Generate Bill'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Done')).dy,
      lessThan(tester.getCenter(find.text('Save')).dy),
    );
    expect(tester.takeException(), isNull);

    final challan = await harness.saveChallan();
    harness.router.go('/challans/${challan.id}/bill');
    await harness.pump(tester);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Finalise Bill'), findsOneWidget);
    expect(find.byTooltip('Print'), findsOneWidget);
    expect(find.text('Generate Bill'), findsNothing);
    expect(
      tester.getCenter(find.text('Done')).dy,
      lessThan(tester.getCenter(find.text('Finalise Bill')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bill cancellation repository failure is safe and actionable', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();
    final bill = await harness.saveBill(challan);
    await harness.database.customStatement('''
      CREATE TRIGGER fail_ui_cancellation
      BEFORE UPDATE OF status ON challans
      WHEN NEW.status = 'cancelled'
      BEGIN
        SELECT RAISE(ABORT, 'synthetic internal cancellation failure');
      END;
    ''');

    harness.router.go('/bills/${bill.id}');
    await harness.pump(tester);
    await _cancelBillFromDetails(tester, reason: 'Should remain active');
    await _pumpUntil(tester, find.textContaining('Cancellation was not saved'));

    expect(
      (await harness.bills.getById(bill.id))!.status,
      BillStatus.finalised,
    );
    expect(
      (await harness.challans.getById(challan.id))!.status,
      ChallanStatus.billed,
    );
    expect(find.textContaining('synthetic internal'), findsNothing);
  });

  testWidgets(
    'Bill cancellation reports saved state when PDF retry is needed',
    (tester) async {
      final harness = (await tester.runAsync(_Harness.create))!;
      addTearDown(harness.dispose);
      final challan = await harness.saveChallan();
      final bill = await harness.saveBill(challan);
      harness.billPdf.failNext = true;

      harness.router.go('/bills/${bill.id}');
      await harness.pump(tester);
      await _cancelBillFromDetails(tester, reason: 'PDF failure distinction');
      await _pumpUntil(
        tester,
        find.text('Cancellation was saved, but a cancelled PDF needs retry.'),
      );
      await _pumpUntil(tester, find.text('CANCELLED'));

      expect(
        (await harness.bills.getById(bill.id))!.status,
        BillStatus.cancelled,
      );
      expect(
        (await harness.challans.getById(challan.id))!.status,
        ChallanStatus.cancelled,
      );
      expect(find.text('Retry PDF'), findsOneWidget);
    },
  );

  testWidgets('Bill cancellation success feedback and behavior are unchanged', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_Harness.create))!;
    addTearDown(harness.dispose);
    final challan = await harness.saveChallan();
    final bill = await harness.saveBill(challan);

    harness.router.go('/bills/${bill.id}');
    await harness.pump(tester);
    await _cancelBillFromDetails(tester, reason: 'Normal cancellation');
    await _pumpUntil(tester, find.text('Cancellation saved successfully.'));
    await _pumpUntil(tester, find.text('CANCELLED'));

    expect(
      (await harness.bills.getById(bill.id))!.status,
      BillStatus.cancelled,
    );
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Open PDF'), findsOneWidget);
  });
}

Future<void> _cancelBillFromDetails(
  WidgetTester tester, {
  required String reason,
}) async {
  await tester.tap(find.text('Cancel Bill'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, 'Cancellation reason'),
    reason,
  );
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, 'Cancel Both'));
}

Future<void> _expectFixedEditDoneControl(
  WidgetTester tester, {
  required String pageTitle,
}) async {
  final edit = find.byKey(const Key('document-edit-action'));
  expect(edit, findsOneWidget);
  expect(find.byKey(const Key('document-done-action')), findsNothing);
  final controlCenter = tester.getCenter(edit);
  final titleTop = tester.getTopLeft(find.text(pageTitle)).dy;

  await tester.drag(
    find.byType(SingleChildScrollView).last,
    const Offset(0, -400),
  );
  await tester.pumpAndSettle();

  expect(tester.getTopLeft(find.text(pageTitle)).dy, lessThan(titleTop));
  expect(tester.getCenter(edit), controlCenter);

  await tester.tap(edit);
  await tester.pump();
  expect(find.byKey(const Key('document-edit-action')), findsNothing);
  expect(find.byKey(const Key('document-done-action')), findsOneWidget);

  await tester.tap(find.byKey(const Key('document-done-action')));
  await tester.pump();
  expect(find.byKey(const Key('document-edit-action')), findsOneWidget);
  expect(find.byKey(const Key('document-done-action')), findsNothing);
}

bool _iconEnabled(WidgetTester tester) =>
    tester
        .widget<IconButton>(find.byKey(const Key('document-print-action')))
        .onPressed !=
    null;

bool _trailingEnabled(WidgetTester tester) =>
    tester
        .widget<ButtonStyleButton>(
          find.byKey(const Key('document-trailing-action')),
        )
        .onPressed !=
    null;

Future<void> _completeChallanRow(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextField, 'Taka No.').first,
    '001',
  );
  await tester.enterText(
    find.widgetWithText(TextField, 'Metres').first,
    '12.50',
  );
  await tester.pump();
}

Future<void> _pressShortcut(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

ChallanDraft _editedChallanDraft(Challan challan) => ChallanDraft(
  financialYear: challan.financialYear,
  challanDate: challan.challanDate,
  company: challan.company,
  partyId: challan.partyId!,
  party: challan.party,
  broker: challan.broker,
  quality: challan.quality,
  takaEntries: challan.takaEntries,
  remarks: 'Revision ${challan.currentRevision + 1}',
);

BillDraft _editedBillDraft() => BillDraft(
  billDate: DateTime.utc(2026, 8, 2),
  supplyDate: DateTime.utc(2026, 8, 3),
  dueDays: 30,
  rate: ExactRate.parse('27.00'),
  placeOfSupplyState: 'Gujarat',
  placeOfSupplyStateCode: '24',
  remark: 'Current Bill revision',
);

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int attempts = 80,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for the expected widget.');
}

Future<void> _pumpUntilCondition(
  WidgetTester tester,
  bool Function() condition, {
  int attempts = 80,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (condition()) return;
  }
  fail('Timed out waiting for the expected condition.');
}

class _Harness {
  _Harness._({
    required this.database,
    required this.root,
    required this.partyId,
    required this.qualityId,
    required this.container,
    required this.router,
    required this.challanPdf,
    required this.billPdf,
    required this.challanPrint,
    required this.billPrint,
    required this.pdfStorage,
  });

  final AppDatabase database;
  final Directory root;
  final int partyId;
  final int qualityId;
  final ProviderContainer container;
  final GoRouter router;
  final _ObservedChallanPdfService challanPdf;
  final _ObservedBillPdfService billPdf;
  final _RecordingChallanPrintService challanPrint;
  final _RecordingBillPrintService billPrint;
  final _RecordingDocumentPdfStorageService pdfStorage;

  ChallanRepository get challans => container.read(challanRepositoryProvider);
  BillRepository get bills => container.read(billRepositoryProvider);

  static Future<_Harness> create({bool failFirstChallanPdf = false}) async {
    final database = AppDatabase(NativeDatabase.memory());
    final root = await Directory.systemTemp.createTemp(
      'dreamt_billing_phase51_',
    );
    final coordinator = testCoordinator();
    final now = DateTime.utc(2026, 8, 1);
    coordinator.activeProfile = BusinessProfileVersion(
      id: 1,
      versionNumber: 1,
      effectiveFrom: now,
      createdAt: now,
      updatedAt: now,
      isActive: true,
      isDraft: false,
      data: validBusinessProfile(),
    );
    final printChallan = _RecordingChallanPrintService();
    final printBill = _RecordingBillPrintService();
    late final ProviderContainer container;
    final observedPdf = _ObservedChallanPdfService(
      root: root,
      repositoryLookup: () => container.read(challanRepositoryProvider),
      failFirst: failFirstChallanPdf,
    );
    final billPdf = _ObservedBillPdfService(root);
    final pdfFolder = FixedPdfFolderRepository(root.path);
    final pdfStorage = _RecordingDocumentPdfStorageService(pdfFolder);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appCoordinatorProvider.overrideWith((ref) => coordinator),
        pdfFolderRepositoryProvider.overrideWithValue(pdfFolder),
        documentPdfStorageServiceProvider.overrideWithValue(pdfStorage),
        challanPdfServiceProvider.overrideWithValue(observedPdf),
        billPdfServiceProvider.overrideWithValue(billPdf),
        challanPrintServiceProvider.overrideWithValue(printChallan),
        billPrintServiceProvider.overrideWithValue(printBill),
      ],
    );
    final party = await container
        .read(partyRepositoryProvider)
        .add(validParty());
    final quality =
        (await container.read(qualityRepositoryProvider).list()).single;
    final router = container.read(routerProvider);
    return _Harness._(
      database: database,
      root: root,
      partyId: party.id,
      qualityId: quality.id,
      container: container,
      router: router,
      challanPdf: observedPdf,
      billPdf: billPdf,
      challanPrint: printChallan,
      billPrint: printBill,
      pdfStorage: pdfStorage,
    );
  }

  Future<Challan> saveChallan() async {
    final draft = ChallanDraft(
      financialYear: '2026-27',
      challanDate: DateTime(2026, 8, 1),
      company: CompanySnapshot.fromProfile(
        container.read(appCoordinatorProvider).activeProfile!,
      ),
      partyId: partyId,
      party: PartySnapshot.fromParty(
        (await container.read(partyRepositoryProvider).getById(partyId))!,
      ),
      broker: BrokerSnapshot.direct(),
      quality: QualitySnapshot.fromQuality(
        (await container.read(qualityRepositoryProvider).getById(qualityId))!,
      ),
      takaEntries: [
        ChallanTakaEntry(
          serialNumber: 1,
          takaNumber: '001',
          metres: Metres.parse('12.50'),
        ),
      ],
    );
    return (await container
            .read(challanApplicationServiceProvider)
            .saveNew(
              draft,
              saveToken: 'phase51-${DateTime.now().microsecondsSinceEpoch}',
            ))
        .challan;
  }

  Future<Bill> saveBill(Challan challan) async {
    final service = container.read(billApplicationServiceProvider);
    final draft = await service.openOrCreateDraft(challan);
    return (await service.finalise(draft.id, _editedBillDraft())).bill;
  }

  Future<void> openNewChallan(WidgetTester tester) async {
    router.go('/parties/$partyId/challans/new');
    await pump(tester);
  }

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    container.dispose();
    await database.close();
    if (await root.exists()) await root.delete(recursive: true);
  }
}

class _ObservedChallanPdfService implements ChallanPdfService {
  _ObservedChallanPdfService({
    required this.root,
    required this.repositoryLookup,
    required this.failFirst,
  });

  final Directory root;
  final ChallanRepository Function() repositoryLookup;
  final bool failFirst;
  int calls = 0;
  bool persistedBeforeGenerate = false;
  bool failNext = false;
  final List<int> attemptedRevisions = [];

  @override
  Future<Uint8List> buildPdf(Challan challan) async =>
      Uint8List.fromList([challan.documentNumber, challan.currentRevision]);

  @override
  Future<GeneratedChallanPdf> generateAndSave(Challan challan) async {
    persistedBeforeGenerate =
        await repositoryLookup().getById(challan.id) != null;
    calls++;
    attemptedRevisions.add(challan.currentRevision);
    if ((failFirst && calls == 1) || failNext) {
      failNext = false;
      throw const FileSystemException('Synthetic Phase 5.1 PDF failure');
    }
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}${challan.financialYear}'
      '${Platform.pathSeparator}Challans',
    )..createSync(recursive: true);
    final latest = File(
      '${directory.path}${Platform.pathSeparator}'
      'Challan_${challan.documentNumber}.pdf',
    );
    final bytes = await buildPdf(challan);
    latest.writeAsBytesSync(bytes, flush: true);
    return GeneratedChallanPdf(
      filePath: latest.path,
      latestFilePath: latest.path,
      contentSha256: sha256.convert(bytes).toString(),
      bytes: bytes,
    );
  }
}

class _ObservedBillPdfService implements BillPdfService {
  _ObservedBillPdfService(this.root);

  final Directory root;
  bool failNext = false;
  final List<int> attemptedRevisions = [];

  @override
  Future<Uint8List> buildPdf(Bill bill) async =>
      Uint8List.fromList([bill.documentNumber, bill.currentRevision]);

  @override
  Future<GeneratedBillPdf> generateAndSave(Bill bill) async {
    attemptedRevisions.add(bill.currentRevision);
    if (failNext) {
      failNext = false;
      throw const FileSystemException('Synthetic Phase 5.1 Bill PDF failure');
    }
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}${bill.financialYear}'
      '${Platform.pathSeparator}Bills',
    )..createSync(recursive: true);
    final latest = File(
      '${directory.path}${Platform.pathSeparator}Bill_${bill.documentNumber}.pdf',
    );
    final bytes = await buildPdf(bill);
    latest.writeAsBytesSync(bytes, flush: true);
    return GeneratedBillPdf(
      filePath: latest.path,
      latestFilePath: latest.path,
      contentSha256: sha256.convert(bytes).toString(),
      bytes: bytes,
    );
  }
}

class _RecordingDocumentPdfStorageService extends DocumentPdfStorageService {
  _RecordingDocumentPdfStorageService(super.folderRepository);

  final List<String> openedPdfPaths = [];

  @override
  Future<void> openPdf(String filePath) async {
    openedPdfPaths.add(filePath);
  }
}

class _RecordingChallanPrintService implements ChallanPrintService {
  int calls = 0;

  @override
  Future<void> printPdf(Challan challan, String filePath) async {
    expect(File(filePath).existsSync(), isTrue);
    expect(filePath, isNot(contains(RegExp(r'_r\d{3}'))));
    expect(filePath, endsWith('Challan_${challan.documentNumber}.pdf'));
    calls++;
  }
}

class _RecordingBillPrintService implements BillPrintService {
  int calls = 0;

  @override
  Future<void> printPdf(Bill bill, String filePath) async {
    expect(File(filePath).existsSync(), isTrue);
    expect(filePath, isNot(contains(RegExp(r'_r\d{3}'))));
    expect(filePath, endsWith('Bill_${bill.documentNumber}.pdf'));
    calls++;
  }
}
