import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';

enum SpeedyStatusKind { success, warning, error, info, neutral }

class SpeedyStatusChip extends StatelessWidget {
  const SpeedyStatusChip({
    required this.label,
    required this.kind,
    super.key,
    this.icon,
  });

  final String label;
  final SpeedyStatusKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = _colors(context);
    final statusLabel = switch (kind) {
      SpeedyStatusKind.success => 'success',
      SpeedyStatusKind.warning => 'warning',
      SpeedyStatusKind.error => 'error',
      SpeedyStatusKind.info => 'information',
      SpeedyStatusKind.neutral => 'status',
    };
    return Semantics(
      container: true,
      label: '$label, $statusLabel',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(SpeedyRadii.chip),
            border: Border.all(
              color: colors.border,
              width: SpeedyBorders.standard,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SpeedySpacing.xs,
              vertical: SpeedySpacing.xxs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon ?? _defaultIcon, size: 14, color: colors.icon),
                const SizedBox(width: SpeedySpacing.xxs),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.foreground,
                    fontWeight: SpeedyTypography.semiBold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData get _defaultIcon => switch (kind) {
    SpeedyStatusKind.success => Icons.check_circle_outline,
    SpeedyStatusKind.warning => Icons.warning_amber_rounded,
    SpeedyStatusKind.error => Icons.error_outline,
    SpeedyStatusKind.info => Icons.info_outline,
    SpeedyStatusKind.neutral => Icons.circle_outlined,
  };

  _StatusPalette _colors(BuildContext context) {
    final status = SpeedyStatusColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return switch (kind) {
      SpeedyStatusKind.success => _StatusPalette(
        icon: status.success,
        foreground: status.onSuccess,
        surface: status.successSurface,
        border: status.successBorder,
      ),
      SpeedyStatusKind.warning => _StatusPalette(
        icon: status.warning,
        foreground: status.onWarning,
        surface: status.warningSurface,
        border: status.warningBorder,
      ),
      SpeedyStatusKind.error => _StatusPalette(
        icon: scheme.error,
        foreground: scheme.onErrorContainer,
        surface: scheme.errorContainer,
        border: scheme.error.withValues(alpha: 0.35),
      ),
      SpeedyStatusKind.info => _StatusPalette(
        icon: status.info,
        foreground: status.onInfo,
        surface: status.infoSurface,
        border: status.infoBorder,
      ),
      SpeedyStatusKind.neutral => _StatusPalette(
        icon: status.neutral,
        foreground: status.onNeutral,
        surface: status.neutralSurface,
        border: status.neutralBorder,
      ),
    };
  }
}

class _StatusPalette {
  const _StatusPalette({
    required this.icon,
    required this.foreground,
    required this.surface,
    required this.border,
  });

  final Color icon;
  final Color foreground;
  final Color surface;
  final Color border;
}
