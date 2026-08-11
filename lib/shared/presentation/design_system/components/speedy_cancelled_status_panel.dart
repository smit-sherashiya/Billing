import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';
import 'speedy_actions.dart';
import 'speedy_status_chip.dart';

/// Persistent document state shown after an irreversible cancellation.
class SpeedyCancelledStatusPanel extends StatelessWidget {
  const SpeedyCancelledStatusPanel({
    required this.title,
    required this.message,
    required this.cancelledOnLabel,
    required this.onViewHistory,
    super.key,
    this.onOpenPdf,
    this.onPrintPdf,
    this.onRetryPdf,
    this.openPdfLabel = 'Open PDF',
    this.retryPdfLabel = 'Retry PDF',
  });

  final String title;
  final String message;
  final String cancelledOnLabel;
  final VoidCallback? onViewHistory;
  final VoidCallback? onOpenPdf;
  final VoidCallback? onPrintPdf;
  final VoidCallback? onRetryPdf;
  final String openPdfLabel;
  final String retryPdfLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('cancelled-document-status'),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(SpeedyRadii.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SpeedySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.cancel_outlined, color: SpeedyColors.danger),
                const SizedBox(width: SpeedySpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: SpeedyTypography.semiBold),
                      ),
                      const SizedBox(height: SpeedySpacing.xxs),
                      Text(message),
                      const SizedBox(height: SpeedySpacing.xxs),
                      Text(
                        cancelledOnLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SpeedySpacing.sm),
                const SpeedyStatusChip(
                  label: 'CANCELLED',
                  kind: SpeedyStatusKind.error,
                ),
              ],
            ),
            const SizedBox(height: SpeedySpacing.sm),
            Wrap(
              spacing: SpeedySpacing.xs,
              runSpacing: SpeedySpacing.xs,
              children: [
                SpeedyButton.secondary(
                  label: 'View History',
                  icon: Icons.history,
                  onPressed: onViewHistory,
                ),
                if (onOpenPdf != null)
                  SpeedyButton.secondary(
                    label: openPdfLabel,
                    icon: Icons.picture_as_pdf_outlined,
                    onPressed: onOpenPdf,
                  ),
                if (onPrintPdf != null)
                  SpeedyButton.quiet(
                    label: 'Print',
                    icon: Icons.print_outlined,
                    onPressed: onPrintPdf,
                  ),
                if (onRetryPdf != null)
                  SpeedyButton.secondary(
                    label: retryPdfLabel,
                    icon: Icons.refresh,
                    onPressed: onRetryPdf,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
