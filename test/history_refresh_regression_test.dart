import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/history/presentation/history_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/master_test_data.dart';
import 'helpers/test_app_coordinator.dart';
import 'helpers/test_data.dart';

void main() {
  testWidgets(
    'History remount reloads create, edit, and cancellation in one container',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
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
      final party = await parties.add(validParty(partyName: 'Original Party'));
      final qualities = container.read(qualityRepositoryProvider);
      await qualities.ensureDefaultSeeded();
      final quality = (await qualities.list()).single;
      final challans = container.read(challanRepositoryProvider);
      final first = await challans.create(
        _draft(
          company: CompanySnapshot.fromProfile(coordinator.activeProfile!),
          partyId: party.id,
          party: PartySnapshot.fromParty(party),
          quality: QualitySnapshot.fromQuality(quality),
        ),
        saveToken: 'history-refresh-first',
      );

      await _pumpHistory(tester, container);
      expect(find.byKey(Key('history-row-${first.id}')), findsOneWidget);
      final search = find.descendant(
        of: find.byKey(const Key('history-search-field')),
        matching: find.byType(TextField),
      );
      await tester.enterText(search, 'Party');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      final second = await challans.create(
        _draft(
          company: CompanySnapshot.fromProfile(coordinator.activeProfile!),
          partyId: party.id,
          party: PartySnapshot.fromParty(party),
          quality: QualitySnapshot.fromQuality(quality),
        ),
        saveToken: 'history-refresh-second',
      );
      await _remountHistory(tester, container);
      expect(find.byKey(Key('history-row-${second.id}')), findsOneWidget);
      expect(tester.widget<TextField>(search).controller!.text, 'Party');

      final updatedParty = await parties.update(
        party.id,
        validParty(partyName: 'Updated Party'),
      );
      await challans.update(
        first.id,
        _draft(
          company: first.company,
          partyId: updatedParty.id,
          party: PartySnapshot.fromParty(updatedParty),
          quality: first.quality,
        ),
      );
      await _remountHistory(tester, container);
      expect(find.text('Updated Party'), findsOneWidget);
      expect(tester.widget<TextField>(search).controller!.text, 'Party');

      await challans.cancel(first.id, reason: 'Refresh regression');
      await _remountHistory(tester, container);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.byKey(Key('history-row-${first.id}')), findsOneWidget);
    },
  );
}

ChallanDraft _draft({
  required CompanySnapshot company,
  required int partyId,
  required PartySnapshot party,
  required QualitySnapshot quality,
}) => ChallanDraft(
  financialYear: '2026-27',
  challanDate: DateTime.utc(2026, 8, 1),
  company: company,
  partyId: partyId,
  party: party,
  broker: BrokerSnapshot.direct(),
  quality: quality,
  takaEntries: [
    ChallanTakaEntry(
      serialNumber: 1,
      takaNumber: '001',
      metres: Metres.parse('10'),
    ),
  ],
);

Future<void> _pumpHistory(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: HistoryScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _remountHistory(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: SizedBox()),
    ),
  );
  await tester.pump();
  await _pumpHistory(tester, container);
}
