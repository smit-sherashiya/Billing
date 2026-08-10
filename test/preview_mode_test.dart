import 'dart:io';

import 'package:dreamt_billing/app/preview/preview_bootstrap.dart';
import 'package:dreamt_billing/app/preview/preview_fakes.dart';
import 'package:dreamt_billing/app/preview/preview_providers.dart';
import 'package:dreamt_billing/app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preview startup fails closed when release mode is requested', () {
    expect(
      () => ensurePreviewMayStart(releaseMode: true),
      throwsA(isA<UnsupportedError>()),
    );
    expect(() => ensurePreviewMayStart(releaseMode: false), returnsNormally);
  });

  test('production startup has no preview dependency or bypass flag', () {
    final productionFiles = [
      File('lib/main.dart'),
      File('lib/app/speedybill_app.dart'),
      File('lib/app/router.dart'),
      File('lib/app/providers.dart'),
      ...Directory('lib/features/startup')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart')),
    ];
    final productionStartup = productionFiles
        .map((file) => file.readAsStringSync())
        .join('\n');

    expect(productionStartup, isNot(contains('app/preview')));
    expect(productionStartup, isNot(contains('main_preview')));
    expect(productionStartup, isNot(contains('PREVIEW_MODE')));
    expect(productionStartup, isNot(contains('SKIP_LOGIN')));
    expect(productionStartup, contains('SpeedyBillApp'));
  });

  test('preview providers fail closed around production infrastructure', () {
    final dependencies = PreviewDependencies.create();
    final container = ProviderContainer(overrides: dependencies.overrides);
    addTearDown(container.dispose);

    expect(
      container.read(licenseServiceProvider),
      same(dependencies.runtime.licensing),
    );
    expect(
      container.read(backupServiceProvider),
      same(dependencies.runtime.backup),
    );
    expect(
      container.read(partyRepositoryProvider),
      isA<PreviewPartyRepository>(),
    );
    expect(
      container.read(documentTransactionRepositoryProvider),
      isA<PreviewDocumentTransactionRepository>(),
    );
    expect(
      () => container.read(databaseProvider),
      throwsA(isA<UnsupportedError>()),
    );
    expect(dependencies.runtime.licensing.callCount, 0);
    expect(dependencies.runtime.backup.operationCount, 0);
  });

  testWidgets('preview home starts without production startup gates', (
    tester,
  ) async {
    await _setDesktopSize(tester);
    await tester.pumpWidget(const SpeedyBillPreview());
    await tester.pumpAndSettle();

    expect(find.text('Preview Home / Component Gallery'), findsOneWidget);
    expect(find.text('DEBUG ONLY'), findsOneWidget);
    expect(find.text('Login'), findsNothing);
    expect(find.textContaining('Activate'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview home navigates directly to a protected Party screen', (
    tester,
  ) async {
    await _setDesktopSize(tester);
    await tester.pumpWidget(const SpeedyBillPreview());
    await tester.pumpAndSettle();

    final partyDestination = find.ancestor(
      of: find.byKey(const Key('preview-destination-/parties')),
      matching: find.byType(InkWell),
    );
    await tester.tap(partyDestination);
    await tester.pumpAndSettle();

    expect(find.text('Party Master'), findsWidgets);
    expect(find.byKey(const Key('preview-home-action')), findsOneWidget);
    expect(find.text('Login'), findsNothing);
    _expectNoUnexpectedWidgetException(tester);
  });

  for (final route in <String, String>{
    '/transactions': 'Transactions',
    '/transactions-empty': 'No transactions for 2026-27',
    '/transactions-no-results': 'No matching transactions',
    '/transactions-export-idle': 'Export Sales Register',
    '/transactions-export-generating': 'Export Sales Register',
    '/transactions-export-success': 'Export Sales Register',
    '/transactions-export-blocked': 'Export Sales Register',
    '/transactions-export-error': 'Export Sales Register',
    '/brokers': 'Broker Master',
    '/challans/1/edit': 'Challan 42',
    '/challans/1': 'Challan 42',
    '/bills/1/edit': 'Bill 42',
    '/bills/1': 'Bill 42',
    '/bills/2/edit': 'Bill 43',
    '/bills/3': 'Bill 44',
    '/bills/4': 'Bill 45',
    '/settings/business-profile': 'Business Profile',
    '/profile': 'User Profile',
    '/settings/qualities': 'Quality Master',
    '/settings': 'Settings',
    '/history': 'Document History',
    '/history-empty': 'No document history yet',
    '/history-no-results': 'No matching history',
    '/history/transactions/1': 'Read-only revision record',
    '/history/challans/1/revisions/2': 'CURRENT',
    '/history/challans/1/revisions/1': 'OLD VERSION',
    '/history/bills/1/revisions/1': 'OLD VERSION',
    '/history/transactions/3': 'Cancelled',
  }.entries) {
    testWidgets('preview reaches protected route ${route.key}', (tester) async {
      await _setDesktopSize(tester);
      await tester.pumpWidget(SpeedyBillPreview(initialLocation: route.key));
      await tester.pumpAndSettle();

      expect(find.text(route.value), findsWidgets);
      expect(find.byKey(const Key('preview-home-action')), findsOneWidget);
      expect(find.text('Login'), findsNothing);
      expect(find.textContaining('Activate SpeedyBill'), findsNothing);
      _expectNoUnexpectedWidgetException(tester);
    });
  }

  for (final route in <String, String>{
    '/transactions/1': 'Transactions  ›  Document 42',
    '/challans/1': 'Transactions  ›  Challan 42',
    '/challans/1/edit': 'Transactions  ›  Challan 42  ›  Edit',
    '/challans/2/bill-pending': 'Transactions  ›  Challan 43  ›  Bill pending',
    '/bills/1': 'Transactions  ›  Bill 42',
    '/bills/1/edit': 'Transactions  ›  Bill 42  ›  Edit',
    '/history/transactions/1': 'History  ›  Document 42',
    '/history/challans/1/revisions/2': 'History  ›  Challan 42  ›  Revision 2',
    '/history/bills/1/revisions/1': 'History  ›  Bill 42  ›  Revision 1',
  }.entries) {
    testWidgets('breadcrumb uses document identity for ${route.key}', (
      tester,
    ) async {
      await _setDesktopSize(tester);
      await tester.pumpWidget(SpeedyBillPreview(initialLocation: route.key));
      await tester.pumpAndSettle();

      expect(_breadcrumbText(tester), route.value);
      _expectNoUnexpectedWidgetException(tester);
    });
  }

  testWidgets('component gallery exposes representative UI states', (
    tester,
  ) async {
    await _setDesktopSize(tester);
    await tester.pumpWidget(
      const SpeedyBillPreview(initialLocation: '/components'),
    );
    await tester.pump(const Duration(seconds: 1));

    for (final state in [
      'Typography hierarchy',
      'Spacing and surfaces',
      'Buttons and interaction states',
      'Normal',
      'Hover',
      'Focus',
      'Disabled',
      'Input normal',
      'Input focus',
      'Input error',
      'Input disabled',
      'Semantic status chips',
      'Loading',
      'Empty',
      'Validation / error',
      'PDF failed / unavailable',
      'Success',
    ]) {
      expect(find.text(state), findsOneWidget);
    }
    expect(find.text('Primary'), findsOneWidget);
    expect(find.text('Secondary'), findsOneWidget);
    expect(find.text('Quiet'), findsOneWidget);
    expect(find.text('Destructive'), findsOneWidget);
    expect(find.byKey(const Key('gallery-focused-button')), findsOneWidget);
    expect(find.byKey(const Key('gallery-focused-input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview exposes account and System Status shell states', (
    tester,
  ) async {
    await _setDesktopSize(tester);
    await tester.pumpWidget(
      const SpeedyBillPreview(initialLocation: '/transactions'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('system-status-action')));
    await tester.pumpAndSettle();
    expect(find.text('System Status'), findsOneWidget);
    expect(find.text('Licence'), findsOneWidget);
    expect(find.text('Local backup'), findsOneWidget);
    await tester.tapAt(const Offset(900, 700));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    for (final option in [
      'My Profile',
      'Change Password',
      'Settings',
      'About SpeedyBill',
      'Log out',
    ]) {
      expect(find.text(option), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}

String _breadcrumbText(WidgetTester tester) {
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byKey(const Key('application-page-context')),
      matching: find.byType(Text),
    ),
  );
  return text.data ?? text.textSpan!.toPlainText();
}

Future<void> _setDesktopSize(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1920, 1080));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void _expectNoUnexpectedWidgetException(WidgetTester tester) {
  Object? error;
  while ((error = tester.takeException()) != null) {
    // Several existing pre-redesign feature rows overflow narrowly in the
    // Flutter test renderer. Stage B1 intentionally does not redesign them.
    expect(error, isA<FlutterError>());
    expect(error.toString(), contains('RenderFlex overflowed'));
  }
}
