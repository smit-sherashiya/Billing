import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/broker_master/presentation/broker_list_screen.dart';
import 'package:dreamt_billing/features/party_master/presentation/party_list_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('Party list reloads after add and edit in the same container', (
    tester,
  ) async {
    final harness = _MasterHarness();
    addTearDown(harness.dispose);
    final repository = harness.container.read(partyRepositoryProvider);
    final router = GoRouter(
      initialLocation: '/parties',
      routes: [
        GoRoute(path: '/parties', builder: (_, _) => const PartyListScreen()),
        GoRoute(
          path: '/parties/new',
          builder: (context, _) => _MutationPage(
            label: 'Save test Party',
            mutate: () async {
              await repository.add(validParty(partyName: 'Added Party'));
              if (context.mounted) context.pop();
            },
          ),
        ),
        GoRoute(
          path: '/parties/:id/edit',
          builder: (context, state) => _MutationPage(
            label: 'Save edited Party',
            mutate: () async {
              await repository.update(
                int.parse(state.pathParameters['id']!),
                validParty(partyName: 'Edited Party'),
              );
              if (context.mounted) context.pop();
            },
          ),
        ),
        GoRoute(
          path: '/parties/:id',
          builder: (_, _) => const Scaffold(body: Text('Party details')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await harness.pump(tester, router);
    await tester.tap(find.byKey(const Key('add-party-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save test Party'));
    await tester.pumpAndSettle();
    expect(find.text('Added Party'), findsOneWidget);

    final party = (await repository.list()).single;
    await tester.tap(find.byKey(ValueKey('party-more-${party.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save edited Party'));
    await tester.pumpAndSettle();
    expect(find.text('Edited Party'), findsOneWidget);
    expect(find.text('Added Party'), findsNothing);
  });

  testWidgets('Broker list reloads after add and edit in the same container', (
    tester,
  ) async {
    final harness = _MasterHarness();
    addTearDown(harness.dispose);
    final repository = harness.container.read(brokerRepositoryProvider);
    final router = GoRouter(
      initialLocation: '/brokers',
      routes: [
        GoRoute(path: '/brokers', builder: (_, _) => const BrokerListScreen()),
        GoRoute(
          path: '/brokers/new',
          builder: (context, _) => _MutationPage(
            label: 'Save test Broker',
            mutate: () async {
              await repository.add(validBroker(brokerName: 'Added Broker'));
              if (context.mounted) context.pop();
            },
          ),
        ),
        GoRoute(
          path: '/brokers/:id/edit',
          builder: (context, state) => _MutationPage(
            label: 'Save edited Broker',
            mutate: () async {
              await repository.update(
                int.parse(state.pathParameters['id']!),
                validBroker(brokerName: 'Edited Broker'),
              );
              if (context.mounted) context.pop();
            },
          ),
        ),
        GoRoute(
          path: '/brokers/:id',
          builder: (_, _) => const Scaffold(body: Text('Broker details')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await harness.pump(tester, router);
    await tester.tap(find.byKey(const Key('add-broker-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save test Broker'));
    await tester.pumpAndSettle();
    expect(find.text('Added Broker'), findsOneWidget);

    final broker = (await repository.list()).single;
    await tester.tap(find.byKey(ValueKey('broker-more-${broker.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save edited Broker'));
    await tester.pumpAndSettle();
    expect(find.text('Edited Broker'), findsOneWidget);
    expect(find.text('Added Broker'), findsNothing);
  });
}

class _MasterHarness {
  _MasterHarness() {
    database = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appCoordinatorProvider.overrideWith((ref) => testCoordinator()),
      ],
    );
  }

  late final AppDatabase database;
  late final ProviderContainer container;

  Future<void> pump(WidgetTester tester, GoRouter router) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
  }
}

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
