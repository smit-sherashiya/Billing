import 'package:dreamt_billing/app/preview/preview_app.dart';
import 'package:dreamt_billing/app/preview/preview_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Business Profile exposes grouped view, edit, and header previews',
    (tester) async {
      await _pumpPreview(tester, '/settings/business-profile');

      expect(find.text('Business identity'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
      expect(find.text('Contact and tax information'), findsOneWidget);
      expect(find.text('Bank and signatory details'), findsOneWidget);
      expect(find.text('Logo and document branding'), findsOneWidget);
      expect(
        find.byKey(const Key('business-header-current-preview')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('business-header-no-logo-preview')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('document-logo-placeholder')),
        findsOneWidget,
      );
      expect(find.text('LOGO'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('document-logo-placeholder')),
          matching: find.text('No logo selected'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('business-profile-view-legalBusinessName')),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.byKey(const Key('edit-business-profile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('business-profile-done')), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
      expect(
        find.byKey(const Key('business-profile-view-legalBusinessName')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('User Profile keeps profile editing and password separate', (
    tester,
  ) async {
    await _pumpPreview(tester, '/profile');

    expect(find.text('User Profile'), findsWidgets);
    expect(find.text('Nisha Shah'), findsWidgets);
    expect(find.text('@preview'), findsOneWidget);
    expect(find.text('Profile version history'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).decoration?.filled,
      true,
    );

    await tester.tap(find.byKey(const Key('edit-user-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('done-user-profile')), findsOneWidget);
    expect(find.byKey(const Key('save-user-profile')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings presents compact destinations and Bill copy labels', (
    tester,
  ) async {
    await _pumpPreview(tester, '/settings');

    for (final label in [
      'Business Profile',
      'Quality Master',
      'PDF Folder',
      'Bill Copy Labels',
      'Restore Data',
      'About SpeedyBill',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Change Folder'), findsOneWidget);
    expect(find.byKey(const Key('bill-copy-labels-toggle')), findsOneWidget);
    expect(
      tester
          .widget<Switch>(find.byKey(const Key('bill-copy-labels-toggle')))
          .value,
      isTrue,
    );
    await tester.tap(find.byKey(const Key('bill-copy-labels-toggle')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Switch>(find.byKey(const Key('bill-copy-labels-toggle')))
          .value,
      isFalse,
    );
    expect(find.text('Bill copy labels disabled.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Quality search, status filter, details, and editor work', (
    tester,
  ) async {
    await _pumpPreview(tester, '/settings/qualities');
    expect(find.text('Moss Melo Jacquard Border'), findsOneWidget);
    expect(find.text('Premium Satin Plain'), findsNothing);

    await tester.enterText(find.bySemanticsLabel('Search qualities'), 'Moss');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Moss Melo Jacquard Border'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quality-status-active')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inactive').last);
    await tester.pumpAndSettle();
    expect(find.text('Premium Satin Plain'), findsOneWidget);

    await _pumpPreview(tester, '/settings/qualities');
    await tester.tap(find.byKey(const Key('add-quality-action')));
    await tester.pumpAndSettle();
    expect(find.text('Add Quality'), findsWidgets);
    expect(find.text('GST is fixed at 5% in SpeedyBill v1.0.'), findsOneWidget);
    final gstField = find.descendant(
      of: find.byKey(const Key('quality-gst-field')),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(gstField).readOnly, true);
    expect(tester.widget<TextField>(gstField).canRequestFocus, false);

    await _pumpPreview(tester, '/settings/qualities');
    await tester.tap(find.byKey(const ValueKey('quality-row-1')));
    await tester.pumpAndSettle();
    expect(find.text('Quality information'), findsOneWidget);
    expect(find.byKey(const Key('edit-quality-action')), findsOneWidget);

    await _pumpPreview(tester, '/settings/qualities');
    await tester.tap(find.byKey(const ValueKey('quality-more-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate').last);
    await tester.pumpAndSettle();
    expect(find.text('Moss Melo Jacquard Border'), findsNothing);

    await _pumpPreview(tester, '/settings/qualities');
    await tester.tap(find.byKey(const ValueKey('quality-more-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    expect(find.text('Edit Quality'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Quality previews cover empty, no-results, details, add, and edit',
    (tester) async {
      for (final destination in <String, String>{
        '/settings/qualities-empty': 'No active qualities',
        '/settings/qualities-no-results': 'No matching qualities',
        '/settings/qualities/1': 'Quality information',
        '/settings/qualities/new': 'Add Quality',
        '/settings/qualities/1/edit': 'Edit Quality',
        '/settings/business-profile/edit': 'Document Header Preview',
        '/profile/edit': 'Profile details',
      }.entries) {
        await _pumpPreview(tester, destination.key);
        expect(find.text(destination.value), findsWidgets);
        expect(tester.takeException(), isNull, reason: destination.key);
      }
    },
  );

  testWidgets('B5 layouts avoid narrow desktop overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(760, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final route in [
      '/settings',
      '/settings/business-profile',
      '/profile',
      '/settings/qualities',
    ]) {
      await _pumpPreview(tester, route, setSize: false);
      expect(tester.takeException(), isNull, reason: route);
    }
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
    await tester.binding.setSurfaceSize(const Size(1440, 1000));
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
