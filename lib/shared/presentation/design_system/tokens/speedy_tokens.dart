import 'package:flutter/material.dart';

/// SpeedyBill's shared 4 px spacing scale.
abstract final class SpeedySpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Desktop layout constraints shared by page-level presentation widgets.
abstract final class SpeedyLayout {
  static const double compactBreakpoint = 720;
  static const double wideBreakpoint = 1200;

  static const double compactPageGutter = SpeedySpacing.md;
  static const double pageGutter = SpeedySpacing.lg;
  static const double widePageGutter = SpeedySpacing.xl;

  static const double readableContentWidth = 720;
  static const double formContentWidth = 880;
  static const double contentWidth = 1200;
  static const double wideContentWidth = 1440;

  static const double controlHeight = 40;
  static const double compactControlHeight = 36;
  static const double recordRowHeight = 40;

  static double pageGutterFor(double width) {
    if (width >= wideBreakpoint) return widePageGutter;
    if (width >= compactBreakpoint) return pageGutter;
    return compactPageGutter;
  }
}

abstract final class SpeedyRadii {
  static const double control = 8;
  static const double card = 8;
  static const double chip = 6;
  static const double dialog = 12;
}

abstract final class SpeedyBorders {
  static const double standard = 1;
  static const double focus = 2;
}

/// Elevation is intentionally reserved for floating desktop layers.
abstract final class SpeedyElevation {
  static const double surface = 0;
  static const double floating = 8;

  static const List<BoxShadow> floatingShadow = [
    BoxShadow(color: Color(0x240F172A), blurRadius: 18, offset: Offset(0, 6)),
  ];
}

abstract final class SpeedyMotion {
  static const Duration instant = Duration(milliseconds: 80);
  static const Duration quick = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 150);
  static const Duration page = Duration(milliseconds: 200);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
}

abstract final class SpeedyTypography {
  static const String fontFamily = 'Inter';

  static const double pageTitleSize = 22;
  static const double dialogTitleSize = 18;
  static const double sectionTitleSize = 16;
  static const double bodySize = 14;
  static const double helperSize = 12;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const double titleLineHeight = 1.25;
  static const double bodyLineHeight = 1.4;
  static const double helperLineHeight = 1.35;
}

/// Static brand and semantic colors. Feature widgets should consume these via
/// [ColorScheme] or [SpeedyStatusColors] rather than referring to raw values.
abstract final class SpeedyColors {
  // Retains SpeedyBill's existing indigo identity as the single action color.
  static const Color primary = Color(0xFF233876);
  static const Color primaryHover = Color(0xFF1B2C5E);
  static const Color primaryPressed = Color(0xFF142144);
  static const Color primaryTint = Color(0xFFE9ECF7);

  // Reserved for the existing brand mark, not a competing control accent.
  static const Color brandTeal = Color(0xFF087E8B);

  static const Color background = Color(0xFFF5F6F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF0F1F3);
  static const Color surfaceDisabled = Color(0xFFE8EAEE);
  static const Color border = Color(0xFFE1E3E7);
  static const Color borderStrong = Color(0xFFC5CAD3);

  static const Color textPrimary = Color(0xFF1A1D21);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF777D87);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerHover = Color(0xFFB91C1C);
  static const Color info = Color(0xFF2563EB);
}

@immutable
class SpeedyStatusColors extends ThemeExtension<SpeedyStatusColors> {
  const SpeedyStatusColors({
    required this.success,
    required this.onSuccess,
    required this.successSurface,
    required this.successBorder,
    required this.warning,
    required this.onWarning,
    required this.warningSurface,
    required this.warningBorder,
    required this.info,
    required this.onInfo,
    required this.infoSurface,
    required this.infoBorder,
    required this.neutral,
    required this.onNeutral,
    required this.neutralSurface,
    required this.neutralBorder,
  });

  const SpeedyStatusColors.light()
    : success = SpeedyColors.success,
      onSuccess = const Color(0xFF166534),
      successSurface = const Color(0xFFF0FDF4),
      successBorder = const Color(0xFFBBF7D0),
      warning = SpeedyColors.warning,
      onWarning = const Color(0xFF92400E),
      warningSurface = const Color(0xFFFFFBEB),
      warningBorder = const Color(0xFFFDE68A),
      info = SpeedyColors.info,
      onInfo = const Color(0xFF1E40AF),
      infoSurface = const Color(0xFFEFF6FF),
      infoBorder = const Color(0xFFBFDBFE),
      neutral = SpeedyColors.textSecondary,
      onNeutral = const Color(0xFF4B5563),
      neutralSurface = SpeedyColors.surfaceAlt,
      neutralBorder = SpeedyColors.borderStrong;

  final Color success;
  final Color onSuccess;
  final Color successSurface;
  final Color successBorder;
  final Color warning;
  final Color onWarning;
  final Color warningSurface;
  final Color warningBorder;
  final Color info;
  final Color onInfo;
  final Color infoSurface;
  final Color infoBorder;
  final Color neutral;
  final Color onNeutral;
  final Color neutralSurface;
  final Color neutralBorder;

  static SpeedyStatusColors of(BuildContext context) =>
      Theme.of(context).extension<SpeedyStatusColors>() ??
      const SpeedyStatusColors.light();

  @override
  SpeedyStatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successSurface,
    Color? successBorder,
    Color? warning,
    Color? onWarning,
    Color? warningSurface,
    Color? warningBorder,
    Color? info,
    Color? onInfo,
    Color? infoSurface,
    Color? infoBorder,
    Color? neutral,
    Color? onNeutral,
    Color? neutralSurface,
    Color? neutralBorder,
  }) {
    return SpeedyStatusColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successSurface: successSurface ?? this.successSurface,
      successBorder: successBorder ?? this.successBorder,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningSurface: warningSurface ?? this.warningSurface,
      warningBorder: warningBorder ?? this.warningBorder,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoSurface: infoSurface ?? this.infoSurface,
      infoBorder: infoBorder ?? this.infoBorder,
      neutral: neutral ?? this.neutral,
      onNeutral: onNeutral ?? this.onNeutral,
      neutralSurface: neutralSurface ?? this.neutralSurface,
      neutralBorder: neutralBorder ?? this.neutralBorder,
    );
  }

  @override
  SpeedyStatusColors lerp(covariant SpeedyStatusColors? other, double t) {
    if (other == null) return this;
    return SpeedyStatusColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoSurface: Color.lerp(infoSurface, other.infoSurface, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      onNeutral: Color.lerp(onNeutral, other.onNeutral, t)!,
      neutralSurface: Color.lerp(neutralSurface, other.neutralSurface, t)!,
      neutralBorder: Color.lerp(neutralBorder, other.neutralBorder, t)!,
    );
  }
}
