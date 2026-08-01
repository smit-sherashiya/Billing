import 'package:dreamt_billing/shared/presentation/document_action_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Challan actions keep the required wide-screen order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 220);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(
        DocumentActionBar(
          editing: true,
          saveState: DocumentSaveState.unsaved,
          printSemanticLabel: 'Print Challan',
          onEditDone: () {},
          onSave: () {},
          onPrint: null,
          trailingActionLabel: 'Generate Bill',
          trailingActionEnabled: false,
          onTrailingAction: () {},
        ),
      ),
    );

    final edit = tester.getCenter(find.text('Done'));
    final save = tester.getCenter(find.text('Save'));
    final print = tester.getCenter(
      find.byKey(const Key('document-print-action')),
    );
    final generate = tester.getCenter(find.text('Generate Bill'));
    expect(edit.dx, lessThan(save.dx));
    expect(save.dx, lessThan(print.dx));
    expect(print.dx, lessThan(generate.dx));
    expect((edit.dy - save.dy).abs(), lessThan(2));
    expect(find.bySemanticsLabel('Print Challan'), findsOneWidget);
  });

  testWidgets('Bill bar omits trailing action and exposes accessible Print', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        DocumentActionBar(
          editing: false,
          saveState: DocumentSaveState.saved,
          printSemanticLabel: 'Print Bill',
          onEditDone: () {},
          onSave: null,
          onPrint: () {},
        ),
      ),
    );

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Generate Bill'), findsNothing);
    expect(find.byTooltip('Print'), findsOneWidget);
    expect(find.bySemanticsLabel('Print Bill'), findsOneWidget);
    final edit = tester.getCenter(find.text('Edit'));
    final save = tester.getCenter(find.text('Saved'));
    final print = tester.getCenter(
      find.byKey(const Key('document-print-action')),
    );
    expect(edit.dx, lessThan(save.dx));
    expect(save.dx, lessThan(print.dx));
    expect(
      tester.getSize(find.byKey(const Key('document-print-action'))),
      const Size.square(44),
    );
  });

  testWidgets('narrow bar uses two rows without hiding any action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(560, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(
        DocumentActionBar(
          editing: false,
          saveState: DocumentSaveState.pdfFailed,
          printSemanticLabel: 'Print Challan',
          onEditDone: () {},
          onSave: () {},
          onPrint: null,
          trailingActionLabel: 'Open Bill',
          trailingActionEnabled: false,
          onTrailingAction: () {},
        ),
      ),
    );

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Retry PDF'), findsOneWidget);
    expect(find.byTooltip('Print'), findsOneWidget);
    expect(find.text('Open Bill'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Edit')).dy,
      lessThan(tester.getCenter(find.text('Retry PDF')).dy),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(
    body: Align(alignment: Alignment.bottomCenter, child: child),
  ),
);
