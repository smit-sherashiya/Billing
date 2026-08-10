import 'package:flutter/material.dart';

import '../components/speedy_actions.dart';
import '../tokens/speedy_tokens.dart';

enum SpeedyFeedbackTone { info, success, warning, error }

void showSpeedySnackBar(
  BuildContext context,
  String message, {
  SpeedyFeedbackTone tone = SpeedyFeedbackTone.success,
}) {
  final scheme = Theme.of(context).colorScheme;
  final status = SpeedyStatusColors.of(context);
  final (background, foreground, icon) = switch (tone) {
    SpeedyFeedbackTone.success => (
      status.success,
      Colors.white,
      Icons.check_circle_outline,
    ),
    SpeedyFeedbackTone.error => (
      scheme.error,
      scheme.onError,
      Icons.error_outline,
    ),
    SpeedyFeedbackTone.warning => (
      status.warning,
      Colors.white,
      Icons.warning_amber_rounded,
    ),
    SpeedyFeedbackTone.info => (
      scheme.inverseSurface,
      scheme.onInverseSurface,
      Icons.info_outline,
    ),
  };
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        backgroundColor: background,
        content: Row(
          children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: SpeedySpacing.xs),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
      ),
    );
}

class SpeedyInlineFeedback extends StatelessWidget {
  const SpeedyInlineFeedback({
    required this.message,
    required this.tone,
    super.key,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final String message;
  final SpeedyFeedbackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = _palette(context);
    return Semantics(
      container: true,
      liveRegion:
          tone == SpeedyFeedbackTone.error ||
          tone == SpeedyFeedbackTone.success,
      label: [title, message].whereType<String>().join('. '),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
          border: Border.all(
            color: palette.border,
            width: SpeedyBorders.standard,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SpeedySpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(palette.icon, color: palette.iconColor, size: 20),
              const SizedBox(width: SpeedySpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?) ...[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.foreground,
                          fontWeight: SpeedyTypography.semiBold,
                        ),
                      ),
                      const SizedBox(height: SpeedySpacing.xxs),
                    ],
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                  ],
                ),
              ),
              if (actionLabel case final actionLabel?) ...[
                const SizedBox(width: SpeedySpacing.sm),
                SpeedyButton.quiet(label: actionLabel, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _FeedbackPalette _palette(BuildContext context) {
    final status = SpeedyStatusColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return switch (tone) {
      SpeedyFeedbackTone.info => _FeedbackPalette(
        surface: status.infoSurface,
        border: status.infoBorder,
        foreground: status.onInfo,
        iconColor: status.info,
        icon: Icons.info_outline,
      ),
      SpeedyFeedbackTone.success => _FeedbackPalette(
        surface: status.successSurface,
        border: status.successBorder,
        foreground: status.onSuccess,
        iconColor: status.success,
        icon: Icons.check_circle_outline,
      ),
      SpeedyFeedbackTone.warning => _FeedbackPalette(
        surface: status.warningSurface,
        border: status.warningBorder,
        foreground: status.onWarning,
        iconColor: status.warning,
        icon: Icons.warning_amber_rounded,
      ),
      SpeedyFeedbackTone.error => _FeedbackPalette(
        surface: scheme.errorContainer,
        border: scheme.error.withValues(alpha: 0.35),
        foreground: scheme.onErrorContainer,
        iconColor: scheme.error,
        icon: Icons.error_outline,
      ),
    };
  }
}

class SpeedyLoadingState extends StatelessWidget {
  const SpeedyLoadingState({super.key, this.message = 'Loading…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SpeedySpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: SpeedySpacing.sm),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }
}

class SpeedyEmptyState extends StatelessWidget {
  const SpeedyEmptyState({
    required this.title,
    required this.message,
    super.key,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _SpeedyFeedbackState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

class SpeedyErrorState extends StatelessWidget {
  const SpeedyErrorState({
    required this.title,
    required this.message,
    super.key,
    this.actionLabel = 'Try again',
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _SpeedyFeedbackState(
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      liveRegion: true,
    );
  }
}

class _SpeedyFeedbackState extends StatelessWidget {
  const _SpeedyFeedbackState({
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.liveRegion = false,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      label: '$title. $message',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SpeedyLayout.readableContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(SpeedySpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 36,
                  color: iconColor ?? scheme.onSurfaceVariant,
                ),
                const SizedBox(height: SpeedySpacing.sm),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: SpeedySpacing.xs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (actionLabel case final actionLabel?) ...[
                  const SizedBox(height: SpeedySpacing.md),
                  SpeedyButton.secondary(
                    label: actionLabel,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackPalette {
  const _FeedbackPalette({
    required this.surface,
    required this.border,
    required this.foreground,
    required this.iconColor,
    required this.icon,
  });

  final Color surface;
  final Color border;
  final Color foreground;
  final Color iconColor;
  final IconData icon;
}
