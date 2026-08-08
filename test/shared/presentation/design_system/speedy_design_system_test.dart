import 'package:dreamt_billing/app/theme.dart';
import 'package:dreamt_billing/shared/presentation/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpeedyBill theme', () {
    test('publishes centralized typography and semantic status colors', () {
      final theme = SpeedyBillTheme.light;

      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        SpeedyTypography.fontFamily,
      );
      expect(
        theme.textTheme.headlineLarge?.fontSize,
        SpeedyTypography.pageTitleSize,
      );
      expect(
        theme.textTheme.titleLarge?.fontSize,
        SpeedyTypography.sectionTitleSize,
      );
      expect(theme.extension<SpeedyStatusColors>(), isA<SpeedyStatusColors>());
      expect(theme.colorScheme.primary, SpeedyColors.primary);
      expect(theme.scaffoldBackgroundColor, SpeedyColors.background);
    });

    testWidgets('keyboard focus has a visible two-pixel outline', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        _host(
          SpeedyButton.secondary(
            label: 'Focused action',
            focusNode: focusNode,
            onPressed: () {},
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
      final focusedSide = SpeedyBillTheme.light.outlinedButtonTheme.style!.side!
          .resolve({WidgetState.focused});
      expect(focusedSide?.width, SpeedyBorders.focus);
      expect(focusedSide?.color, SpeedyColors.primary);
    });

    testWidgets('disabled actions remain readable and non-interactive', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Host(
          child: SpeedyButton.primary(label: 'Unavailable', onPressed: null),
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      final style = SpeedyBillTheme.light.filledButtonTheme.style!;
      expect(
        style.backgroundColor?.resolve({WidgetState.disabled}),
        SpeedyColors.surfaceDisabled,
      );
      expect(
        style.foregroundColor?.resolve({WidgetState.disabled}),
        SpeedyColors.textDisabled,
      );
    });

    test('focused inputs use the shared focus border', () {
      final border = SpeedyBillTheme.light.inputDecorationTheme.focusedBorder;

      expect(border, isA<OutlineInputBorder>());
      final outline = border! as OutlineInputBorder;
      expect(outline.borderSide.width, SpeedyBorders.focus);
      expect(outline.borderSide.color, SpeedyColors.primary);
    });
  });

  group('shared components', () {
    testWidgets('status chips expose their semantic meaning', (tester) async {
      await tester.pumpWidget(
        const _Host(
          child: SpeedyStatusChip(
            label: 'Saved',
            kind: SpeedyStatusKind.success,
          ),
        ),
      );

      expect(find.bySemanticsLabel('Saved, success'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('search field renders validation and disabled states', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Host(
          child: Column(
            children: [
              SpeedySearchField(
                semanticLabel: 'Invalid search',
                errorText: 'Enter at least two characters.',
              ),
              SpeedySearchField(
                semanticLabel: 'Disabled search',
                enabled: false,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Enter at least two characters.'), findsOneWidget);
      expect(find.bySemanticsLabel('Invalid search'), findsOneWidget);
      final fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(fields.first.enabled, isTrue);
      expect(fields.last.enabled, isFalse);
    });

    testWidgets('error feedback is a live semantic region', (tester) async {
      await tester.pumpWidget(
        const _Host(
          child: SpeedyInlineFeedback(
            title: 'Check fields',
            message: 'Party name is required.',
            tone: SpeedyFeedbackTone.error,
          ),
        ),
      );

      final semantics = tester
          .getSemantics(find.byType(SpeedyInlineFeedback))
          .getSemanticsData();
      expect(semantics.label, contains('Check fields'));
      expect(semantics.label, contains('Party name is required.'));
      expect(semantics.flagsCollection.isLiveRegion, isTrue);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('empty and loading states render intentional messages', (
      tester,
    ) async {
      await tester.pumpWidget(
        const _Host(
          child: Column(
            children: [
              SpeedyLoadingState(message: 'Loading parties…'),
              SpeedyEmptyState(
                title: 'No parties found',
                message: 'Clear the filters and try again.',
              ),
            ],
          ),
        ),
      );

      expect(find.text('Loading parties…'), findsOneWidget);
      expect(find.text('No parties found'), findsOneWidget);
      expect(find.text('Clear the filters and try again.'), findsOneWidget);
    });
  });
}

Widget _host(Widget child) => MaterialApp(
  theme: SpeedyBillTheme.light,
  home: Scaffold(body: Center(child: child)),
);

class _Host extends StatelessWidget {
  const _Host({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _host(child);
}
