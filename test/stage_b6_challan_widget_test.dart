import 'package:dreamt_billing/app/preview/preview_bootstrap.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('new Challan starts with one keyboard entry row', (tester) async {
    await _setSize(tester, const Size(1200, 900));
    await tester.pumpWidget(
      const SpeedyBillPreview(initialLocation: '/parties/1/challans/new'),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 48 rows'), findsOneWidget);
    expect(find.byKey(const Key('challan-taka-0')), findsOneWidget);
    expect(find.byKey(const Key('challan-metres-0')), findsOneWidget);
    final declaration = tester.widget<TextField>(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Declaration',
      ),
    );
    final remark = tester.widget<TextField>(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Challan Remark (optional)',
      ),
    );
    expect(declaration.controller!.text, defaultChallanDeclaration);
    expect(remark.controller!.text, isEmpty);
    expect(find.text('Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('48-row Challan remains bounded on a narrow desktop', (
    tester,
  ) async {
    await _setSize(tester, const Size(820, 820));
    await tester.pumpWidget(
      const SpeedyBillPreview(initialLocation: '/challans/5/edit'),
    );
    await tester.pumpAndSettle();

    expect(find.text('48 / 48 rows'), findsOneWidget);
    expect(find.byKey(const Key('challan-taka-0')), findsOneWidget);
    expect(find.byKey(const Key('challan-taka-47')), findsOneWidget);
    final addRow = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Add Row'),
    );
    expect(addRow.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details gate Print and Bill when current PDF is unavailable', (
    tester,
  ) async {
    await _setSize(tester, const Size(1100, 850));
    await tester.pumpWidget(
      const SpeedyBillPreview(initialLocation: '/challans/2'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('PDF unavailable for the current revision.'),
      findsOneWidget,
    );
    expect(find.text('Retry PDF'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Print'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Create / Open Bill'),
          )
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
