import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/detail_field.dart';
import '../../../shared/presentation/document_number_badge.dart';
import '../domain/challan.dart';

class ChallanSummary extends StatelessWidget {
  const ChallanSummary({required this.challan, super.key});

  final Challan challan;

  @override
  Widget build(BuildContext context) {
    final broker = challan.broker.brokerName ?? 'Direct / No Broker';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challan.party.partyName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'FY ${challan.financialYear}  |  '
                    '${DateFormat('dd MMM yyyy').format(challan.challanDate.toLocal())}',
                  ),
                ],
              ),
            ),
            Chip(
              label: Text(challan.status.label),
              backgroundColor: challan.status == ChallanStatus.cancelled
                  ? Theme.of(context).colorScheme.errorContainer
                  : null,
            ),
            const SizedBox(width: 12),
            DocumentNumberBadge(
              label: 'CH ${challan.documentNumber}',
              semanticLabel: 'Challan number ${challan.documentNumber}',
            ),
          ],
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 28,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 260,
              child: DetailField(label: 'Broker', value: broker),
            ),
            SizedBox(
              width: 260,
              child: DetailField(
                label: 'Quality',
                value: challan.quality.qualityName,
              ),
            ),
            SizedBox(
              width: 160,
              child: DetailField(
                label: 'Total Taka',
                value: '${challan.totalTaka}',
              ),
            ),
            SizedBox(
              width: 180,
              child: DetailField(
                label: 'Total Metres',
                value: challan.totalMetresFormatted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DetailField(label: 'Challan Remark', value: challan.remarks),
        if (challan.cancellationReason != null)
          DetailField(
            label: 'Cancellation reason',
            value: challan.cancellationReason,
          ),
      ],
    );
  }
}
