import 'package:flutter/material.dart';

import '../shared/presentation/design_system/design_system.dart';

class SpeedyBillTheme {
  const SpeedyBillTheme._();

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: SpeedyColors.primary,
          brightness: Brightness.light,
          primary: SpeedyColors.primary,
          secondary: SpeedyColors.primary,
          surface: SpeedyColors.surface,
          error: SpeedyColors.danger,
        ).copyWith(
          onSurface: SpeedyColors.textPrimary,
          onSurfaceVariant: SpeedyColors.textSecondary,
          outline: SpeedyColors.borderStrong,
          outlineVariant: SpeedyColors.border,
          surfaceContainerLowest: SpeedyColors.surface,
          surfaceContainerLow: SpeedyColors.surface,
          surfaceContainer: SpeedyColors.surfaceAlt,
          surfaceContainerHigh: SpeedyColors.surfaceAlt,
          surfaceContainerHighest: SpeedyColors.surfaceDisabled,
        );

    final textTheme = _textTheme.apply(
      bodyColor: SpeedyColors.textPrimary,
      displayColor: SpeedyColors.textPrimary,
    );
    final baseButtonStyle = _baseButtonStyle(textTheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: const [SpeedyStatusColors.light()],
      scaffoldBackgroundColor: SpeedyColors.background,
      canvasColor: SpeedyColors.background,
      disabledColor: SpeedyColors.textDisabled,
      fontFamily: SpeedyTypography.fontFamily,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      focusColor: SpeedyColors.primary.withValues(alpha: 0.16),
      hoverColor: SpeedyColors.primary.withValues(alpha: 0.08),
      splashFactory: InkRipple.splashFactory,
      dividerTheme: const DividerThemeData(
        color: SpeedyColors.border,
        thickness: SpeedyBorders.standard,
        space: SpeedyBorders.standard,
      ),
      cardTheme: CardThemeData(
        elevation: SpeedyElevation.surface,
        margin: EdgeInsets.zero,
        color: SpeedyColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpeedyRadii.card),
          side: const BorderSide(
            color: SpeedyColors.border,
            width: SpeedyBorders.standard,
          ),
        ),
      ),
      inputDecorationTheme: _inputDecorationTheme(scheme),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: SpeedyColors.primary,
        selectionColor: SpeedyColors.primary.withValues(alpha: 0.22),
        selectionHandleColor: SpeedyColors.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: baseButtonStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return SpeedyColors.surfaceDisabled;
            }
            if (states.contains(WidgetState.pressed)) {
              return SpeedyColors.primaryPressed;
            }
            if (states.contains(WidgetState.hovered)) {
              return SpeedyColors.primaryHover;
            }
            return SpeedyColors.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SpeedyColors.textDisabled
                : Colors.white,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(
                    color: Colors.white,
                    width: SpeedyBorders.focus,
                  )
                : BorderSide.none,
          ),
          overlayColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: 0.10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: baseButtonStyle.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered)
                ? SpeedyColors.primaryTint
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SpeedyColors.textDisabled
                : SpeedyColors.primary,
          ),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(
                color: SpeedyColors.primary,
                width: SpeedyBorders.focus,
              );
            }
            return BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? SpeedyColors.border
                  : SpeedyColors.borderStrong,
              width: SpeedyBorders.standard,
            );
          }),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: baseButtonStyle.copyWith(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SpeedyColors.textDisabled
                : SpeedyColors.primary,
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return SpeedyColors.primaryTint;
            }
            if (states.contains(WidgetState.hovered)) {
              return SpeedyColors.primary.withValues(alpha: 0.07);
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(
                    color: SpeedyColors.primary,
                    width: SpeedyBorders.focus,
                  )
                : BorderSide.none,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(SpeedyLayout.controlHeight),
          ),
          iconSize: const WidgetStatePropertyAll(20),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? SpeedyColors.textDisabled
                : SpeedyColors.textSecondary,
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return SpeedyColors.primaryTint;
            }
            if (states.contains(WidgetState.hovered)) {
              return SpeedyColors.surfaceAlt;
            }
            return Colors.transparent;
          }),
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? const BorderSide(
                    color: SpeedyColors.primary,
                    width: SpeedyBorders.focus,
                  )
                : BorderSide.none,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SpeedyRadii.control),
            ),
          ),
          mouseCursor: WidgetStateProperty.resolveWith(_buttonCursor),
          animationDuration: SpeedyMotion.quick,
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: _inputDecorationTheme(scheme),
        menuStyle: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(SpeedyColors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(SpeedyElevation.floating),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SpeedyRadii.control),
              side: const BorderSide(color: SpeedyColors.border),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: SpeedySpacing.xxs),
          ),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(SpeedyColors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(SpeedyElevation.floating),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SpeedyRadii.control),
              side: const BorderSide(color: SpeedyColors.border),
            ),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: SpeedyElevation.floating,
        backgroundColor: SpeedyColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: SpeedyElevation.floatingShadow.first.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpeedyRadii.dialog),
          side: const BorderSide(color: SpeedyColors.border),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        showDuration: const Duration(seconds: 4),
        decoration: BoxDecoration(
          color: SpeedyColors.textPrimary,
          borderRadius: BorderRadius.circular(SpeedyRadii.chip),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
        padding: const EdgeInsets.symmetric(
          horizontal: SpeedySpacing.xs,
          vertical: SpeedySpacing.xxs,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SpeedyColors.surfaceAlt,
        disabledColor: SpeedyColors.surfaceDisabled,
        selectedColor: SpeedyColors.primaryTint,
        secondarySelectedColor: SpeedyColors.primaryTint,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium,
        side: const BorderSide(color: SpeedyColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpeedyRadii.chip),
        ),
        padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.xs),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpeedyColors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
        ),
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontSize: SpeedyTypography.pageTitleSize,
      fontWeight: SpeedyTypography.bold,
      height: SpeedyTypography.titleLineHeight,
    ),
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: SpeedyTypography.bold,
      height: SpeedyTypography.titleLineHeight,
    ),
    headlineSmall: TextStyle(
      fontSize: SpeedyTypography.dialogTitleSize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    titleLarge: TextStyle(
      fontSize: SpeedyTypography.sectionTitleSize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    titleMedium: TextStyle(
      fontSize: SpeedyTypography.bodySize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    titleSmall: TextStyle(
      fontSize: SpeedyTypography.helperSize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    bodyLarge: TextStyle(
      fontSize: SpeedyTypography.bodySize,
      fontWeight: SpeedyTypography.regular,
      height: SpeedyTypography.bodyLineHeight,
    ),
    bodyMedium: TextStyle(
      fontSize: SpeedyTypography.bodySize,
      fontWeight: SpeedyTypography.regular,
      height: SpeedyTypography.bodyLineHeight,
    ),
    bodySmall: TextStyle(
      fontSize: SpeedyTypography.helperSize,
      fontWeight: SpeedyTypography.regular,
      height: SpeedyTypography.helperLineHeight,
    ),
    labelLarge: TextStyle(
      fontSize: SpeedyTypography.bodySize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    labelMedium: TextStyle(
      fontSize: SpeedyTypography.helperSize,
      fontWeight: SpeedyTypography.semiBold,
      height: SpeedyTypography.titleLineHeight,
    ),
    labelSmall: TextStyle(
      fontSize: SpeedyTypography.helperSize,
      fontWeight: SpeedyTypography.medium,
      height: SpeedyTypography.helperLineHeight,
    ),
  );

  static ButtonStyle _baseButtonStyle(TextTheme textTheme) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(0, SpeedyLayout.controlHeight),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: SpeedySpacing.md,
        vertical: SpeedySpacing.xs,
      ),
    ),
    textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
      ),
    ),
    mouseCursor: WidgetStateProperty.resolveWith(_buttonCursor),
    animationDuration: SpeedyMotion.quick,
  );

  static MouseCursor _buttonCursor(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? SystemMouseCursors.basic
      : SystemMouseCursors.click;

  static InputDecorationTheme _inputDecorationTheme(ColorScheme scheme) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationTheme(
      filled: true,
      fillColor: SpeedyColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: SpeedySpacing.sm,
        vertical: SpeedySpacing.xs,
      ),
      constraints: const BoxConstraints(minHeight: SpeedyLayout.controlHeight),
      hintStyle: const TextStyle(color: SpeedyColors.textSecondary),
      labelStyle: const TextStyle(color: SpeedyColors.textSecondary),
      helperStyle: const TextStyle(
        color: SpeedyColors.textSecondary,
        fontSize: SpeedyTypography.helperSize,
      ),
      errorStyle: TextStyle(
        color: scheme.error,
        fontSize: SpeedyTypography.helperSize,
      ),
      iconColor: SpeedyColors.textSecondary,
      prefixIconColor: SpeedyColors.textSecondary,
      suffixIconColor: SpeedyColors.textSecondary,
      border: border(SpeedyColors.borderStrong),
      enabledBorder: border(SpeedyColors.borderStrong),
      focusedBorder: border(SpeedyColors.primary, SpeedyBorders.focus),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, SpeedyBorders.focus),
      disabledBorder: border(SpeedyColors.border),
    );
  }
}
