import 'package:dreamt_billing/app/preview/preview_bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('draft Bill starts with an independent empty Remark', (
    tester,
  ) async {
    await _pumpBill(tester, '/bills/2/edit');

    final remark = tester.widget<TextField>(
      find.byKey(const Key('bill-remark-field')),
    );
    expect(remark.controller!.text, isEmpty);
    expect(find.text('Finalise Bill'), findsOneWidget);
    expect(find.byKey(const Key('bill-derived-due-date')), findsOneWidget);
    final dueDateSemantics = tester.widget<Semantics>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label ==
                'Due Date, calculated from Bill Date and Due Days',
      ),
    );
    expect(dueDateSemantics.properties.readOnly, isTrue);
    expect(find.text('Pre-round Total'), findsNothing);
    expect(find.text('Round-off'), findsNothing);
  });

  testWidgets('Bill calculations show fixed intrastate GST without IGST', (
    tester,
  ) async {
    await _pumpBill(tester, '/bills/1');

    expect(find.text('Calculation Summary'), findsOneWidget);
    expect(find.text('CGST 2.5%'), findsOneWidget);
    expect(find.text('SGST 2.5%'), findsOneWidget);
    expect(find.text('Pre-round Total'), findsNothing);
    expect(find.text('Round-off'), findsNothing);
    expect(find.text('Final Bill Amount'), findsOneWidget);
    expect(find.textContaining('IGST'), findsNothing);
    expect(find.text('Payment due within 30 days.'), findsOneWidget);
  });

  testWidgets('current-revision PDF failure disables Print and offers Retry', (
    tester,
  ) async {
    await _pumpBill(tester, '/bills/4');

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
  });

  testWidgets('cancelled Bill and narrow editor render without overflow', (
    tester,
  ) async {
    await _pumpBill(tester, '/bills/3');
    expect(find.text('Cancelled'), findsOneWidget);
    expect(
      find.text('Linked transaction cancelled for preview.'),
      findsOneWidget,
    );

    await _pumpBill(tester, '/bills/2/edit', size: const Size(820, 820));
    expect(find.text('Bill inputs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpBill(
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
