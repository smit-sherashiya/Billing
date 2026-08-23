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

    expect(find.text('Transactions'), findsWidgets);

    const labels = ['Transactions', 'Party Master', 'Broker Master', 'History'];
    final tops = <double>[];
    for (final label in labels) {
      final finder = find.text(label).first;
      expect(finder, findsOneWidget);
      tops.add(tester.getTopLeft(finder).dy);
    }
    expect(tops, orderedEquals([...tops]..sort()));
    expect(
      find.descendant(
        of: find.byKey(const Key('desktop-sidebar')),
        matching: find.text('Yearly Transactions'),
      ),
      findsNothing,
    );
    expect(find.text('Settings'), findsNothing);
    expect(find.text('My Profile'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('desktop-context-header')),
        matching: find.text('Aarav Fabrics'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('business-identity-name')), findsOneWidget);
    expect(find.byKey(const Key('operator-profile-avatar')), findsOneWidget);
    expect(find.byKey(const Key('header-status-cluster')), findsOneWidget);

    final sidebarGridLeft = tester
        .getTopLeft(find.byKey(const Key('sidebar-logo-slot')))
        .dx;
    expect(
      tester.getTopLeft(find.byKey(const Key('sidebar-party-master'))).dx,
      closeTo(sidebarGridLeft, 0.1),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('sidebar-account-card'))).dx,
      closeTo(sidebarGridLeft, 0.1),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('sidebar-brand-mark'))).dx,
      closeTo(sidebarGridLeft, 0.1),
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('sidebar-transactions')),
        matching: find.byKey(const Key('sidebar-selected-indicator')),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sidebar-selected-indicator')), findsOneWidget);

    final sidebarRect = tester.getRect(
      find.byKey(const Key('desktop-sidebar')),
    );
    final accountRect = tester.getRect(
      find.byKey(const Key('sidebar-account-card')),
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
    final flyoutItemRect = tester.getRect(
      find.byKey(const Key('account-my-profile')),
    );
    expect(flyoutItemRect.left, greaterThan(sidebarRect.right));
    expect(flyoutItemRect.right, lessThan(1440));
    expect(flyoutItemRect.overlaps(accountRect), isFalse);
    await tester.tap(find.byKey(const Key('account-my-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Change Password'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('account flyout dismisses with Escape and outside click', (
    tester,
  ) async {
    await _pumpPreview(tester);

    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-settings')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-settings')), findsNothing);

    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-settings')), findsOneWidget);

    await tester.tapAt(const Offset(720, 120));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('account-settings')), findsNothing);
  });

  testWidgets('search, status filter, Cancelled status, and row navigation', (
    tester,
  ) async {
    await _pumpPreview(tester);

    expect(find.text('Mehta Textile House'), findsNWidgets(3));
    expect(find.text('Kavya Creations'), findsNWidgets(2));
    expect(find.text('Cancelled'), findsOneWidget);

    await tester.enterText(
      find.bySemanticsLabel('Search transactions'),
      'Kavya',
    );
    await tester.pump();
    expect(find.text('Kavya Creations'), findsNWidgets(2));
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
    expect(find.text('Bill 44'), findsWidgets);
    expect(find.text('Bill revision timeline'), findsOneWidget);
    expect(find.byKey(const Key('workflow-back-action')), findsOneWidget);

    await tester.tap(find.byKey(const Key('workflow-back-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('transaction-3')), findsOneWidget);
  });

  testWidgets('shell element persists while primary modules change', (
    tester,
  ) async {
    await _pumpPreview(tester);
    final shell = tester.element(find.byKey(const Key('desktop-shell-host')));

    for (final destination in <Key, Key>{
      const Key('sidebar-party-master'): const Key('sidebar-party-master'),
      const Key('sidebar-broker-master'): const Key('sidebar-broker-master'),
      const Key('sidebar-history'): const Key('sidebar-history'),
      const Key('sidebar-transactions'): const Key('sidebar-transactions'),
    }.entries) {
      await tester.tap(find.byKey(destination.key));
      await tester.pumpAndSettle();
      expect(
        identical(
          tester.element(find.byKey(const Key('desktop-shell-host'))),
          shell,
        ),
        isTrue,
      );
      expect(
        find.descendant(
          of: find.byKey(destination.value),
          matching: find.byKey(const Key('sidebar-selected-indicator')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('desktop-sidebar')), findsOneWidget);
      expect(find.byKey(const Key('desktop-context-header')), findsOneWidget);
    }
  });

  testWidgets('primary module pages switch without a transition overlap', (
    tester,
  ) async {
    await _pumpPreview(tester);
    expect(find.byKey(const Key('transaction-search')), findsOneWidget);

    await tester.tap(find.byKey(const Key('sidebar-party-master')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-party-action')), findsOneWidget);
    expect(find.byKey(const Key('transaction-search')), findsNothing);
    expect(find.byType(SlideTransition), findsNothing);
  });

  testWidgets('workflow Back returns to the meaningful Transactions parent', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await tester.tap(find.byKey(const ValueKey('transaction-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('workflow-back-action')), findsOneWidget);

    await tester.tap(find.byKey(const Key('workflow-back-action')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('transaction-search')), findsOneWidget);
    expect(find.byKey(const Key('sidebar-selected-indicator')), findsOneWidget);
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

    expect(find.byKey(const Key('current-financial-year')), findsOneWidget);
    expect(find.text('2026-27'), findsWidgets);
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

  testWidgets('Transactions search state survives primary navigation', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await tester.enterText(
      find.bySemanticsLabel('Search transactions'),
      'Kavya',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('transaction-fy-2026-27')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2025-26').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transaction-status-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Billed').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sidebar-party-master')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sidebar-transactions')));
    await tester.pumpAndSettle();

    final search = tester.widget<TextField>(
      find.descendant(
        of: find.bySemanticsLabel('Search transactions'),
        matching: find.byType(TextField),
      ),
    );
    expect(search.controller?.text, 'Kavya');
    expect(
      find.byKey(const ValueKey('transaction-fy-2025-26')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('transaction-status-filter')),
        matching: find.text('Billed'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('History search state survives primary navigation', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await tester.tap(find.byKey(const Key('sidebar-history')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.bySemanticsLabel('Search document history'),
      'Kavya',
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('sidebar-transactions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sidebar-history')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.bySemanticsLabel('Search document history'),
              matching: find.byType(TextField),
            ),
          )
          .controller
          ?.text,
      'Kavya',
    );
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
    final sidebarRect = tester.getRect(
      find.byKey(const Key('desktop-sidebar')),
    );
    expect(sidebarRect.width, 76);
    expect(find.byKey(const Key('sidebar-selected-indicator')), findsOneWidget);

    await tester.tap(find.byKey(const Key('account-menu-action')));
    await tester.pumpAndSettle();
    final flyoutItemRect = tester.getRect(
      find.byKey(const Key('account-my-profile')),
    );
    expect(flyoutItemRect.left, greaterThan(sidebarRect.right));
    expect(flyoutItemRect.right, lessThanOrEqualTo(760));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Transactions remains usable at 1024 desktop width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpPreview(tester, setSize: false);

    expect(tester.getRect(find.byKey(const Key('desktop-sidebar'))).width, 224);
    expect(find.text('Transactions'), findsWidgets);
    expect(find.byType(TransactionRow), findsAtLeastNWidgets(2));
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
