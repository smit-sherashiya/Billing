import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/design_system/design_system.dart';
import '../../transactions/domain/document_transaction.dart';

class HistoryRowData {
  const HistoryRowData({
    required this.sourceId,
    required this.partyName,
    required this.documentNumber,
    required this.financialYear,
    required this.documentDate,
    required this.status,
    required this.totalTaka,
    required this.totalMetres,
    required this.hasBill,
  });

  final int sourceId;
  final String partyName;
  final int documentNumber;
  final String financialYear;
  final DateTime documentDate;
  final DocumentTransactionStatus status;
  final int totalTaka;
  final String totalMetres;
  final bool hasBill;
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({required this.data, required this.onTap, super.key});

  final HistoryRowData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpeedyCard(
      onTap: onTap,
      semanticLabel:
          'Open revision history for document ${data.documentNumber}',
      padding: const EdgeInsets.symmetric(
        horizontal: SpeedySpacing.md,
        vertical: SpeedySpacing.sm,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final identity = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.partyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: SpeedyTypography.semiBold,
                ),
              ),
              const SizedBox(height: SpeedySpacing.xxs),
              Text(
                'Document ${data.documentNumber} · FY ${data.financialYear} '
                '· ${DateFormat('dd MMM yyyy').format(data.documentDate)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
          final metadata = Wrap(
            spacing: SpeedySpacing.sm,
            runSpacing: SpeedySpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SpeedyStatusChip(
                label: data.status.label,
                kind: _statusKind(data.status),
              ),
              Text('${data.totalTaka} Taka'),
              Text('${data.totalMetres} MTR'),
              Text(data.hasBill ? 'Challan + Bill' : 'Challan'),
              const Icon(Icons.chevron_right, size: 20),
            ],
          );
          if (constraints.maxWidth < SpeedyLayout.compactBreakpoint) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identity,
                const SizedBox(height: SpeedySpacing.sm),
                metadata,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: SpeedySpacing.lg),
              metadata,
            ],
          );
        },
      ),
    );
  }

  SpeedyStatusKind _statusKind(DocumentTransactionStatus status) =>
      switch (status) {
        DocumentTransactionStatus.billed => SpeedyStatusKind.success,
        DocumentTransactionStatus.cancelled => SpeedyStatusKind.error,
        DocumentTransactionStatus.billDraft => SpeedyStatusKind.info,
        DocumentTransactionStatus.billPending => SpeedyStatusKind.warning,
      };
}
