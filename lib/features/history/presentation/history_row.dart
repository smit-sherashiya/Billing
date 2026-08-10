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
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Open revision history for document ${data.documentNumber}',
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(
            horizontal: SpeedySpacing.md,
            vertical: SpeedySpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 900
                ? _WideHistoryRow(data: data)
                : _CompactHistoryRow(data: data),
          ),
        ),
      ),
    ),
  );
}

class _WideHistoryRow extends StatelessWidget {
  const _WideHistoryRow({required this.data});

  final HistoryRowData data;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 116,
        child: Text(
          'Document ${data.documentNumber}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: SpeedyTypography.semiBold,
          ),
        ),
      ),
      const SizedBox(width: SpeedySpacing.md),
      Expanded(
        child: Text(
          data.partyName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: SpeedyTypography.semiBold,
          ),
        ),
      ),
      const SizedBox(width: SpeedySpacing.md),
      SizedBox(width: 82, child: Text(data.financialYear)),
      SizedBox(
        width: 104,
        child: Text(DateFormat('dd MMM yyyy').format(data.documentDate)),
      ),
      SizedBox(
        width: 112,
        child: Text(data.hasBill ? 'Challan + Bill' : 'Challan'),
      ),
      SizedBox(
        width: 190,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SpeedyStatusChip(
            label: data.status.label,
            kind: _statusKind(data.status),
          ),
        ),
      ),
      const Icon(Icons.chevron_right, size: 20),
    ],
  );
}

class _CompactHistoryRow extends StatelessWidget {
  const _CompactHistoryRow({required this.data});

  final HistoryRowData data;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.partyName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: SpeedyTypography.semiBold,
              ),
            ),
            const SizedBox(height: SpeedySpacing.xxs),
            Wrap(
              spacing: SpeedySpacing.sm,
              runSpacing: SpeedySpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Document ${data.documentNumber}'),
                Text('FY ${data.financialYear}'),
                Text(DateFormat('dd MMM yyyy').format(data.documentDate)),
                Text(data.hasBill ? 'Challan + Bill' : 'Challan'),
                SpeedyStatusChip(
                  label: data.status.label,
                  kind: _statusKind(data.status),
                ),
              ],
            ),
          ],
        ),
      ),
      const Icon(Icons.chevron_right, size: 20),
    ],
  );
}

SpeedyStatusKind _statusKind(DocumentTransactionStatus status) =>
    switch (status) {
      DocumentTransactionStatus.billed => SpeedyStatusKind.success,
      DocumentTransactionStatus.cancelled => SpeedyStatusKind.error,
      DocumentTransactionStatus.billDraft => SpeedyStatusKind.info,
      DocumentTransactionStatus.billPending => SpeedyStatusKind.warning,
    };
