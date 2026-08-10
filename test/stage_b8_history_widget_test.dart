import 'package:dreamt_billing/app/preview/preview_bootstrap.dart';
import 'package:dreamt_billing/features/history/presentation/revision_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('malformed and non-object revision snapshots fail safely', () {
    expect(decodeRevisionSnapshot('{broken'), isNull);
    expect(decodeRevisionSnapshot('[]'), isNull);
  });

  testWidgets(
    'History keeps one logical row and supports search/status filters',
    (tester) async {
      await _pumpHistory(tester, '/history');

      for (var id = 1; id <= 5; id++) {
        expect(find.byKey(Key('history-row-$id')), findsOneWidget);
      }
      for (final label in ['DOCUMENT', 'PARTY', 'FY', 'DATE', 'DOCUMENTS']) {
        expect(find.text(label), findsOneWidget);
      }

      final searchField = find.descendant(
        of: find.byKey(const Key('history-search-field')),
        matching: find.byType(TextField),
      );
      await tester.enterText(searchField, 'No matching Party 99999');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('No matching history'), findsOneWidget);

      await tester.tap(find.text('Clear filters').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('history-row-1')), findsOneWidget);

      await tester.tap(find.byKey(const Key('history-status-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelled').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('history-row-3')), findsOneWidget);
      expect(find.byKey(const Key('history-row-1')), findsNothing);
      expect(find.text('Bill Cancelled'), findsNothing);
    },
  );

  testWidgets('History row opens CURRENT and OLD VERSION lists', (
    tester,
  ) async {
    await _pumpHistory(tester, '/history');

    await tester.tap(find.byKey(const Key('history-row-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Revision History · Document'), findsOneWidget);
    expect(find.byKey(const Key('challan-revision-2')), findsOneWidget);
    expect(find.byKey(const Key('challan-revision-1')), findsOneWidget);
    expect(find.byKey(const Key('bill-revision-2')), findsOneWidget);
    expect(find.byKey(const Key('bill-revision-1')), findsOneWidget);
    expect(find.text('CURRENT'), findsWidgets);
    expect(find.text('OLD VERSION'), findsWidgets);
  });

  testWidgets('old Challan snapshot is read-only and historical', (
    tester,
  ) async {
    await _pumpHistory(tester, '/history/challans/1/revisions/1');

    expect(find.text('You are viewing an old version.'), findsOneWidget);
    expect(find.text('OLD VERSION'), findsWidgets);
    expect(find.text('Historical Challan Party'), findsOneWidget);
    expect(find.text('Historical Challan Remark'), findsOneWidget);
    expect(find.text('HISTORICAL CHALLAN DECLARATION'), findsOneWidget);
    expect(find.text('Restore'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Save'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Read-only Challan revision 1' &&
            widget.properties.readOnly == true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('old Bill snapshot renders saved calculation and Remark', (
    tester,
  ) async {
    await _pumpHistory(tester, '/history/bills/1/revisions/1');

    expect(find.text('Historical Bill Party'), findsOneWidget);
    expect(find.text('Historical Bill Remark'), findsOneWidget);
    expect(find.text('Rs. 1000.00'), findsOneWidget);
    expect(find.text('Rs. 25.00'), findsNWidgets(2));
    expect(find.text('Rs. 1050.00'), findsOneWidget);
    expect(find.text('Pre-round Total'), findsNothing);
    expect(find.text('Round-off'), findsNothing);
    expect(find.text('Restore'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets(
    'current and cancelled history remain unambiguous at narrow width',
    (tester) async {
      await _pumpHistory(tester, '/history/challans/1/revisions/2');
      expect(find.text('CURRENT'), findsWidgets);
      expect(find.byKey(const Key('old-version-notice')), findsNothing);

      await _pumpHistory(tester, '/history/transactions/3');
      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('Bill Cancelled'), findsNothing);

      await _pumpHistory(
        tester,
        '/history/challans/1/revisions/1',
        size: const Size(820, 820),
      );
      expect(find.text('OLD VERSION'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('History preview exposes empty and no-results states', (
    tester,
  ) async {
    await _pumpHistory(tester, '/history-empty');
    expect(find.text('No document history yet'), findsOneWidget);

    await _pumpHistory(tester, '/history-no-results');
    expect(find.text('No matching history'), findsOneWidget);
    expect(find.text('Clear filters'), findsWidgets);
  });
}

Future<void> _pumpHistory(
  WidgetTester tester,
  String route, {
  Size size = const Size(1400, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    SpeedyBillPreview(key: ValueKey('$route-$size'), initialLocation: route),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}
