import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/app/preview/preview_fakes.dart';
import 'package:dreamt_billing/features/backup/application/backup_controller.dart';
import 'package:dreamt_billing/features/broker_master/presentation/broker_form.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/domain/challan_repository.dart';
import 'package:dreamt_billing/features/history/presentation/history_screen.dart';
import 'package:dreamt_billing/features/party_master/presentation/party_form.dart';
import 'package:dreamt_billing/features/transactions/presentation/transaction_row.dart';
import 'package:dreamt_billing/features/transactions/presentation/yearly_transactions_screen.dart';
import 'package:dreamt_billing/features/transactions/domain/document_transaction.dart';
import 'package:dreamt_billing/features/transactions/domain/document_transaction_repository.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_repository.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:dreamt_billing/shared/presentation/desktop_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('authenticated default route opens Transactions', (tester) async {
    final coordinator = testCoordinator();
    final container = ProviderContainer(
      overrides: [
        appCoordinatorProvider.overrideWith((ref) => coordinator),
        challanRepositoryProvider.overrideWithValue(_EmptyChallanRepository()),
        ..._shellOverrides,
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
    expect(find.textContaining('No transactions for'), findsOneWidget);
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

  testWidgets('authenticated History revision route remains protected', (
    tester,
  ) async {
    final coordinator = testCoordinator();
    final container = ProviderContainer(
      overrides: [
        appCoordinatorProvider.overrideWith((ref) => coordinator),
        challanRepositoryProvider.overrideWithValue(_EmptyChallanRepository()),
        ..._shellOverrides,
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider)
      ..go('/history/challans/1/revisions/1');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      '/history/challans/1/revisions/1',
    );
    expect(find.textContaining('Revision 1'), findsOneWidget);
    expect(find.byKey(const Key('workflow-back-action')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('sidebar-history')),
        matching: find.byKey(const Key('sidebar-selected-indicator')),
      ),
      findsOneWidget,
    );
    expect(find.text('Login'), findsNothing);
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
          ..._shellOverrides,
        ],
        child: const MaterialApp(home: YearlyTransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('SpeedyBill logo'), findsOneWidget);
    expect(find.text('JAY TEX'), findsNothing);
    expect(find.byKey(const Key('account-menu-action')), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('My Profile'), findsNothing);
    for (final label in DesktopNavigation.labels) {
      expect(find.text(label), findsWidgets);
    }
    final verticalPositions = DesktopNavigation.labels
        .map((label) => tester.getTopLeft(find.text(label).first).dy)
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
          ..._shellOverrides,
        ],
        child: const MaterialApp(home: YearlyTransactionsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No transactions for'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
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

  testWidgets('transaction row uses compact document identity and status', (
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
    expect(find.text('CH CH-2026-0042'), findsOneWidget);
    expect(find.text('BILL 2026-0000000042'), findsOneWidget);
    expect(find.text('Bill Pending'), findsOneWidget);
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
          ..._shellOverrides,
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

final List<Override> _shellOverrides = [
  documentTransactionRepositoryProvider.overrideWithValue(
    _EmptyDocumentTransactionRepository(),
  ),
  salesRegisterRepositoryProvider.overrideWithValue(
    _EmptySalesRegisterRepository(),
  ),
  backupControllerProvider.overrideWith(
    (ref) => BackupController(PreviewBlockedBackupService()),
  ),
];

class _EmptyDocumentTransactionRepository
    implements DocumentTransactionRepository {
  @override
  Future<List<DocumentTransaction>> listForFinancialYear(
    String financialYear, {
    DocumentTransactionStatus? status,
  }) async => const [];

  @override
  Future<List<String>> listFinancialYears() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptySalesRegisterRepository implements SalesRegisterRepository {
  @override
  Future<int> countEligibleBills(String financialYear) async => 0;

  @override
  Future<List<String>> listAvailableFinancialYears() async => const [];

  @override
  Future<List<SalesRegisterRow>> listEligibleBills(
    String financialYear,
  ) async => const [];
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
