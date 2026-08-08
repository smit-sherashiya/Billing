import 'dart:ui' show Tristate;

import 'package:dreamt_billing/app/preview/preview_app.dart';
import 'package:dreamt_billing/app/preview/preview_providers.dart';
import 'package:dreamt_billing/features/transactions/presentation/transaction_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sidebar order, active state, and account-only actions', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpPreview(tester);

    const labels = [
      'Party Master',
      'Yearly Transactions',
      'Broker Master',
      'History',
    ];
    final tops = <double>[];
    for (final label in labels) {
      final finder = find.text(label).first;
      expect(finder, findsOneWidget);
      tops.add(tester.getTopLeft(finder).dy);
    }
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('Settings'), findsNothing);
    expect(find.text('My Profile'), findsNothing);
    expect(
      tester
          .getSemantics(find.byKey(const Key('sidebar-yearly-transactions')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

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
    await tester.tap(find.byKey(const Key('account-my-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Change login password'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('search, status filter, Cancelled status, and row navigation', (
    tester,
  ) async {
    await _pumpPreview(tester);

    expect(find.text('Mehta Textile House'), findsNWidgets(2));
    expect(find.text('Kavya Creations'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);

    await tester.enterText(
      find.bySemanticsLabel('Search transactions'),
      'Kavya',
    );
    await tester.pump();
    expect(find.text('Kavya Creations'), findsOneWidget);
    expect(find.text('Mehta Textile House'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('transaction-status-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelled').last);
    await tester.pumpAndSettle();
    expect(find.text('Mehta Textile House'), findsOneWidget);
    expect(find.text('Kavya Creations'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('transaction-3')));
    await tester.pumpAndSettle();
    expect(find.text('Transaction Details'), findsWidgets);
  });

  testWidgets('viewing FY is local and drives Sales Register export', (
    tester,
  ) async {
    final dependencies = PreviewDependencies.create();
    await _pumpPreview(tester, dependencies: dependencies);

    expect(
      dependencies.coordinator.activeProfile!.data.defaultFinancialYear,
      '2026-27',
    );
    await tester.tap(find.byKey(const ValueKey('transaction-fy-2026-27')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2025-26').last);
    await tester.pumpAndSettle();

    expect(find.text('Current FY 2026-27'), findsOneWidget);
    expect(
      dependencies.coordinator.activeProfile!.data.defaultFinancialYear,
      '2026-27',
    );
    expect(
      dependencies.runtime.salesRegister.lastCountFinancialYear,
      '2025-26',
    );

    await tester.tap(find.byKey(const Key('export-sales-register')));
    await tester.pumpAndSettle();
    expect(dependencies.runtime.salesRegister.lastListFinancialYear, '2025-26');
  });

  testWidgets('New Challan uses Party selection and no-results is distinct', (
    tester,
  ) async {
    await _pumpPreview(tester);
    expect(find.text('+ New Challan'), findsNothing);
    expect(find.text('New Challan'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('new-challan-action')),
        matching: find.byIcon(Icons.add),
      ),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.byKey(const Key('transaction-search'))).dy,
      closeTo(
        tester.getCenter(find.byKey(const Key('refresh-transactions'))).dy,
        12,
      ),
    );
    await tester.tap(find.byKey(const Key('new-challan-action')));
    await tester.pumpAndSettle();
    expect(find.text('Add Party'), findsOneWidget);

    await _pumpPreview(tester, initialLocation: '/transactions-no-results');
    expect(find.text('No matching transactions'), findsOneWidget);
  });

  testWidgets('transaction row has keyboard focus and no narrow overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(760, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpPreview(tester, setSize: false);

    expect(find.byType(TransactionRow), findsAtLeastNWidgets(2));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpPreview(
  WidgetTester tester, {
  PreviewDependencies? dependencies,
  String initialLocation = '/transactions',
  bool setSize = true,
}) async {
  if (setSize) {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  final preview = dependencies ?? PreviewDependencies.create();
  await tester.pumpWidget(
    ProviderScope(
      overrides: preview.overrides,
      child: PreviewApp(
        key: ValueKey(initialLocation),
        initialLocation: initialLocation,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
