import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/bills/presentation/bill_details_screen.dart';
import 'package:dreamt_billing/features/broker_master/presentation/broker_details_screen.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/challans/presentation/challan_details_screen.dart';
import 'package:dreamt_billing/features/party_master/presentation/party_details_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets(
    'Party, Broker, Challan, and Bill details reload after editor return',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 950);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final database = AppDatabase(NativeDatabase.memory());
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
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          appCoordinatorProvider.overrideWith((ref) => coordinator),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      final parties = container.read(partyRepositoryProvider);
      final brokers = container.read(brokerRepositoryProvider);
      final qualities = container.read(qualityRepositoryProvider);
      final challans = container.read(challanRepositoryProvider);
      final bills = container.read(billRepositoryProvider);
      final party = await parties.add(validParty(partyName: 'Party Before'));
      final broker = await brokers.add(
        validBroker(brokerName: 'Broker Before'),
      );
      await qualities.ensureDefaultSeeded();
      final quality = (await qualities.list()).single;
      final challan = await challans.create(
        _challanDraft(
          company: CompanySnapshot.fromProfile(coordinator.activeProfile!),
          partyId: party.id,
          party: PartySnapshot.fromParty(party),
          broker: BrokerSnapshot.fromBroker(broker),
          quality: QualitySnapshot.fromQuality(quality),
          remarks: 'Challan before',
        ),
        saveToken: 'detail-refresh',
      );
      final draftBill = await bills.getOrCreateDraft(challan);
      final bill = await bills.finalise(
        draftBill.id,
        _billDraft(remark: 'Bill before'),
      );

      late final GoRouter router;
      router = GoRouter(
        initialLocation: '/parties/${party.id}',
        routes: [
          GoRoute(
            path: '/parties/:id',
            builder: (_, state) => PartyDetailsScreen(
              partyId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/parties/:id/edit',
            builder: (context, state) => _MutationPage(
              label: 'Apply Party edit',
              mutate: () async {
                await parties.update(
                  int.parse(state.pathParameters['id']!),
                  validParty(partyName: 'Party After'),
                );
                if (context.mounted) context.pop();
              },
            ),
          ),
          GoRoute(
            path: '/brokers/:id',
            builder: (_, state) => BrokerDetailsScreen(
              brokerId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/brokers/:id/edit',
            builder: (context, state) => _MutationPage(
              label: 'Apply Broker edit',
              mutate: () async {
                await brokers.update(
                  int.parse(state.pathParameters['id']!),
                  validBroker(brokerName: 'Broker After'),
                );
                if (context.mounted) context.pop();
              },
            ),
          ),
          GoRoute(
            path: '/challans/:id',
            builder: (_, state) => ChallanDetailsScreen(
              challanId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/challans/:id/edit',
            builder: (context, state) => _MutationPage(
              label: 'Apply Challan edit',
              mutate: () async {
                final current = (await challans.getById(
                  int.parse(state.pathParameters['id']!),
                ))!;
                await challans.update(
                  current.id,
                  _challanDraft(
                    company: current.company,
                    partyId: current.partyId!,
                    party: current.party,
                    broker: current.broker,
                    quality: current.quality,
                    remarks: 'Challan after',
                  ),
                );
                if (context.mounted) context.pop();
              },
            ),
          ),
          GoRoute(
            path: '/bills/:id',
            builder: (_, state) => BillDetailsScreen(
              billId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/bills/:id/edit',
            builder: (context, state) => _MutationPage(
              label: 'Apply Bill edit',
              mutate: () async {
                await bills.update(
                  int.parse(state.pathParameters['id']!),
                  _billDraft(remark: 'Bill after'),
                );
                if (context.mounted) context.pop();
              },
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('edit-party-action')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Party edit'));
      await tester.pumpAndSettle();
      expect(find.text('Party After'), findsWidgets);

      router.go('/brokers/${broker.id}');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-broker-action')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Broker edit'));
      await tester.pumpAndSettle();
      expect(find.text('Broker After'), findsWidgets);

      router.go('/challans/${challan.id}');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Challan edit'));
      await tester.pumpAndSettle();
      expect(find.text('Challan after'), findsOneWidget);

      router.go('/bills/${bill.id}');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Bill'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Bill edit'));
      await tester.pumpAndSettle();
      expect(find.text('Bill after'), findsOneWidget);
    },
  );
}

ChallanDraft _challanDraft({
  required CompanySnapshot company,
  required int partyId,
  required PartySnapshot party,
  required BrokerSnapshot broker,
  required QualitySnapshot quality,
  required String remarks,
}) => ChallanDraft(
  financialYear: '2026-27',
  challanDate: DateTime.utc(2026, 8, 1),
  company: company,
  partyId: partyId,
  party: party,
  broker: broker,
  quality: quality,
  takaEntries: [
    ChallanTakaEntry(
      serialNumber: 1,
      takaNumber: '001',
      metres: Metres.parse('10'),
    ),
  ],
  remarks: remarks,
);

BillDraft _billDraft({required String remark}) => BillDraft(
  billDate: DateTime.utc(2026, 8, 2),
  supplyDate: DateTime.utc(2026, 8, 2),
  dueDays: 30,
  rate: ExactRate.parse('25'),
  placeOfSupplyState: 'Gujarat',
  placeOfSupplyStateCode: '24',
  remark: remark,
);

class _MutationPage extends StatelessWidget {
  const _MutationPage({required this.label, required this.mutate});

  final String label;
  final Future<void> Function() mutate;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(onPressed: mutate, child: Text(label)),
    ),
  );
}
