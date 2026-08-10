import 'package:dreamt_billing/app/preview/preview_app.dart';
import 'package:dreamt_billing/app/preview/preview_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Preview Home opens Broker Master without a route search seed', (
    tester,
  ) async {
    await _pumpPreview(tester, '/preview');

    final brokerDestinationKey = find.byKey(
      const Key('preview-destination-/brokers'),
    );
    await tester.scrollUntilVisible(
      brokerDestinationKey,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(
      find.ancestor(of: brokerDestinationKey, matching: find.byType(InkWell)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Broker Master'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('B4 preview destinations build without exceptions', (
    tester,
  ) async {
    for (final destination in <String, String>{
      '/brokers': 'Broker Master',
      '/brokers-empty': 'No active brokers',
      '/brokers-no-results': 'No matching brokers',
      '/brokers/1': 'Shah Textile Brokerage',
      '/brokers/new': 'Add Broker',
      '/brokers/1/edit': 'Edit Broker',
      '/parties': 'Party Master',
    }.entries) {
      await _pumpPreview(tester, destination.key);
      expect(find.text(destination.value), findsWidgets);
      expect(tester.takeException(), isNull, reason: destination.key);
    }
  });

  testWidgets('Party search and active filters update the record list', (
    tester,
  ) async {
    await _pumpPreview(tester, '/parties');
    expect(find.text('Mehta Textile House'), findsOneWidget);
    expect(find.text('Kavya Creations'), findsOneWidget);
    expect(find.text('Legacy Fashion Depot'), findsNothing);

    await tester.enterText(find.bySemanticsLabel('Search parties'), 'Kavya');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Kavya Creations'), findsOneWidget);
    expect(find.text('Mehta Textile House'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('party-status-active')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inactive').last);
    await tester.pumpAndSettle();
    expect(find.text('Legacy Fashion Depot'), findsOneWidget);
    expect(find.text('Kavya Creations'), findsNothing);
  });

  testWidgets(
    'Party add, details, edit, and deactivate paths remain available',
    (tester) async {
      await _pumpPreview(tester, '/parties');
      await tester.tap(find.byKey(const Key('add-party-action')));
      await tester.pumpAndSettle();
      expect(find.text('Add Party'), findsWidgets);

      await _pumpPreview(tester, '/parties');
      await tester.tap(find.byKey(const ValueKey('party-row-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-party-action')), findsOneWidget);
      expect(find.byKey(const Key('create-challan-action')), findsOneWidget);

      await _pumpPreview(tester, '/parties');
      await tester.tap(find.byKey(const ValueKey('party-more-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit').last);
      await tester.pumpAndSettle();
      expect(find.text('Edit Party'), findsWidgets);

      await _pumpPreview(tester, '/parties');
      await tester.tap(find.byKey(const ValueKey('party-more-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deactivate').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deactivate').last);
      await tester.pumpAndSettle();
      expect(find.text('Mehta Textile House'), findsNothing);
    },
  );

  testWidgets('Broker search, filters, navigation, and active action work', (
    tester,
  ) async {
    await _pumpPreview(tester, '/brokers');
    expect(find.text('Shah Textile Brokerage'), findsOneWidget);
    expect(find.text('Direct / No Broker Reference'), findsNothing);

    await tester.enterText(find.bySemanticsLabel('Search brokers'), 'Shah');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Shah Textile Brokerage'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('broker-status-active')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inactive').last);
    await tester.pumpAndSettle();
    expect(find.text('Direct / No Broker Reference'), findsOneWidget);

    await _pumpPreview(tester, '/brokers');
    await tester.tap(find.byKey(const Key('add-broker-action')));
    await tester.pumpAndSettle();
    expect(find.text('Add Broker'), findsWidgets);
    expect(find.text('Mobile number *'), findsOneWidget);

    await _pumpPreview(tester, '/brokers');
    await tester.tap(find.byKey(const ValueKey('broker-row-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-broker-action')), findsOneWidget);

    await _pumpPreview(tester, '/brokers');
    await tester.tap(find.byKey(const ValueKey('broker-more-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    expect(find.text('Edit Broker'), findsWidgets);

    await _pumpPreview(tester, '/brokers');
    await tester.tap(find.byKey(const ValueKey('broker-more-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();
    expect(find.text('Shah Textile Brokerage'), findsNothing);
  });

  testWidgets('Party and Broker empty/no-result previews use shared feedback', (
    tester,
  ) async {
    await _pumpPreview(tester, '/parties-empty');
    expect(find.text('No active parties'), findsOneWidget);
    await _pumpPreview(tester, '/parties-no-results');
    expect(find.text('No matching parties'), findsOneWidget);

    await _pumpPreview(tester, '/brokers-empty');
    expect(find.text('No active brokers'), findsOneWidget);
    await _pumpPreview(tester, '/brokers-no-results');
    expect(find.text('No matching brokers'), findsOneWidget);
  });

  testWidgets('Party and Broker layouts avoid narrow desktop overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(760, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpPreview(tester, '/parties', setSize: false);
    expect(tester.takeException(), isNull);
    await _pumpPreview(tester, '/brokers', setSize: false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide master rows expose aligned real-field columns', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpPreview(tester, '/parties', setSize: false);
    for (final label in ['MOBILE', 'CITY', 'GSTIN']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    await _pumpPreview(tester, '/brokers', setSize: false);
    for (final label in ['CONTACT', 'MOBILE', 'CITY']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('master rows remain usable at 1024 desktop width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpPreview(tester, '/parties', setSize: false);
    expect(find.byKey(const ValueKey('party-row-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _pumpPreview(tester, '/brokers', setSize: false);
    expect(find.byKey(const ValueKey('broker-row-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Party and Broker searches survive primary navigation', (
    tester,
  ) async {
    await _pumpPreview(tester, '/parties');
    await tester.enterText(find.bySemanticsLabel('Search parties'), 'Mehta');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('sidebar-broker-master')));
    await tester.pumpAndSettle();
    await tester.enterText(find.bySemanticsLabel('Search brokers'), 'Shah');
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('sidebar-party-master')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.bySemanticsLabel('Search parties'),
              matching: find.byType(TextField),
            ),
          )
          .controller
          ?.text,
      'Mehta',
    );

    await tester.tap(find.byKey(const Key('sidebar-broker-master')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.bySemanticsLabel('Search brokers'),
              matching: find.byType(TextField),
            ),
          )
          .controller
          ?.text,
      'Shah',
    );
  });
}

Future<void> _pumpPreview(
  WidgetTester tester,
  String initialLocation, {
  bool setSize = true,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  if (setSize) {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  final dependencies = PreviewDependencies.create();
  await tester.pumpWidget(
    ProviderScope(
      overrides: dependencies.overrides,
      child: PreviewApp(
        key: ValueKey(initialLocation),
        initialLocation: initialLocation,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
