import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/features/broker_master/presentation/broker_form.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_repository.dart';
import 'package:dreamt_billing/features/history/presentation/history_screen.dart';
import 'package:dreamt_billing/features/party_master/presentation/party_form.dart';
import 'package:dreamt_billing/features/transactions/presentation/transaction_row.dart';
import 'package:dreamt_billing/features/transactions/presentation/yearly_transactions_screen.dart';
import 'package:dreamt_billing/shared/presentation/desktop_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('authenticated default route opens Yearly Transactions', (
    tester,
  ) async {
    final coordinator = testCoordinator();
    final container = ProviderContainer(
      overrides: [
        appCoordinatorProvider.overrideWith((ref) => coordinator),
        challanRepositoryProvider.overrideWithValue(_EmptyChallanRepository()),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/transactions');
    expect(find.text('No current-year Challans'), findsOneWidget);
  });

  testWidgets('protected Party route redirects to login', (tester) async {
    final coordinator = testCoordinator(authenticated: false);
    final container = ProviderContainer(
      overrides: [appCoordinatorProvider.overrideWith((ref) => coordinator)],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)..go('/parties');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('sidebar order and developer branding are correct', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final coordinator = testCoordinator();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          challanRepositoryProvider.overrideWithValue(
            _EmptyChallanRepository(),
          ),
        ],
        child: const MaterialApp(home: YearlyTransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('SpeedyBill logo'), findsOneWidget);
    expect(find.text('JAY TEX'), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('Profile: owner'), findsOneWidget);
    for (final label in DesktopNavigation.labels) {
      expect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    final verticalPositions = DesktopNavigation.labels
        .map(
          (label) => tester
              .getTopLeft(
                find.descendant(
                  of: find.byType(NavigationRail),
                  matching: find.text(label),
                ),
              )
              .dy,
        )
        .toList();
    expect(verticalPositions, orderedEquals([...verticalPositions]..sort()));
  });

  testWidgets('Transactions and History show intentional empty states', (
    tester,
  ) async {
    final coordinator = testCoordinator();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          challanRepositoryProvider.overrideWithValue(
            _EmptyChallanRepository(),
          ),
        ],
        child: const MaterialApp(home: YearlyTransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No current-year Challans'), findsOneWidget);

    final historyCoordinator = testCoordinator();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => historyCoordinator),
          challanRepositoryProvider.overrideWithValue(
            _EmptyChallanRepository(),
          ),
        ],
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No document history yet'), findsOneWidget);
  });

  testWidgets('transaction row uses a fixed non-clipping bill badge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(620, 180);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionRow(
            data: TransactionRowData(
              partyName: 'Aarav Textiles',
              challanNumber: 'CH-2026-0042',
              billDate: DateTime(2026, 7, 30),
              billNumber: '2026-0000000042',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Aarav Textiles'), findsOneWidget);
    expect(find.text('Challan CH-2026-0042'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Bill number 2026-0000000042'),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(const Key('document-number-badge'))),
      const Size.square(68),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shell and master forms reflow at narrow desktop width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(760, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final coordinator = testCoordinator();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appCoordinatorProvider.overrideWith((ref) => coordinator),
          challanRepositoryProvider.overrideWithValue(
            _EmptyChallanRepository(),
          ),
        ],
        child: const MaterialApp(home: YearlyTransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final partyForm = PartyFormController();
    addTearDown(partyForm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PartyForm(controller: partyForm, errors: const {}),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    final brokerForm = BrokerFormController();
    addTearDown(brokerForm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BrokerForm(controller: brokerForm, errors: const {}),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}

class _EmptyChallanRepository implements ChallanRepository {
  @override
  Future<List<Challan>> listForFinancialYear(String financialYear) async =>
      const [];

  @override
  Future<List<Challan>> listHistory({
    String query = '',
    String? financialYear,
    ChallanStatus? status,
  }) async => const [];

  @override
  Future<List<String>> listFinancialYears() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
