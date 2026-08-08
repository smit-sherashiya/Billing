import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/challan.dart';

class ChallanSummary extends StatelessWidget {
  const ChallanSummary({required this.challan, super.key});

  final Challan challan;

  @override
  Widget build(BuildContext context) {
    final broker = challan.broker.brokerName ?? 'Direct / No Broker';
    final values = <({String label, String value})>[
      (label: 'Financial Year', value: challan.financialYear),
      (
        label: 'Challan Date',
        value: DateFormat('dd MMM yyyy').format(challan.challanDate.toLocal()),
      ),
      (label: 'Broker', value: broker),
      (label: 'Quality', value: challan.quality.qualityName),
      (label: 'Total Taka', value: '${challan.totalTaka}'),
      (label: 'Total Metres', value: challan.totalMetresFormatted),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Document overview',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: SpeedySpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth < 620
                      ? constraints.maxWidth
                      : (constraints.maxWidth - SpeedySpacing.md) / 2;
                  return Wrap(
                    spacing: SpeedySpacing.md,
                    runSpacing: SpeedySpacing.md,
                    children: [
                      for (final value in values)
                        SizedBox(
                          width: itemWidth,
                          child: _SummaryValue(
                            label: value.label,
                            value: value.value,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryValue(label: 'Declaration', value: challan.declaration),
              const SizedBox(height: SpeedySpacing.md),
              _SummaryValue(
                label: 'Challan Remark',
                value: challan.remarks?.trim().isNotEmpty == true
                    ? challan.remarks!
                    : '\u2014',
              ),
            ],
          ),
        ),
        if (challan.cancellationReason case final reason?) ...[
          const SizedBox(height: SpeedySpacing.md),
          SpeedyInlineFeedback(
            title: 'Cancellation reason',
            message: reason,
            tone: SpeedyFeedbackTone.error,
          ),
        ],
      ],
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: SpeedySpacing.xxs),
        SelectableText(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: SpeedyTypography.semiBold,
          ),
        ),
      ],
    );
  }
}
