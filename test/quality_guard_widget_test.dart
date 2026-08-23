import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/quality_master/presentation/quality_master_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('Quality UI explains why the final active record is retained', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        appCoordinatorProvider.overrideWith((ref) => testCoordinator()),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    final repository = container.read(qualityRepositoryProvider);
    await repository.ensureDefaultSeeded();
    final only = (await repository.list()).single;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: QualityMasterScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('quality-more-${only.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('At least one Quality must remain active'),
      findsOneWidget,
    );
    expect((await repository.getById(only.id))!.isActive, isTrue);
    expect(find.text('Active'), findsWidgets);
  });
}
