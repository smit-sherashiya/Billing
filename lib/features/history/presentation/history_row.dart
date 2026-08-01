import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/document_number_badge.dart';
import '../../transactions/domain/document_transaction.dart';

enum HistoryDocumentType { challan, bill }

class HistoryRowData {
  const HistoryRowData({
    required this.partyName,
    required this.documentNumber,
    required this.documentDate,
    required this.type,
    required this.status,
    this.totalTaka,
    this.totalMetres,
  });

  final String partyName;
  final String documentNumber;
  final DateTime documentDate;
  final HistoryDocumentType type;
  final DocumentTransactionStatus status;
  final int? totalTaka;
  final String? totalMetres;
}

class HistoryRow extends StatelessWidget {
  const HistoryRow({required this.data, super.key, this.onTap, this.actions});

  final HistoryRowData data;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final prefix = data.type == HistoryDocumentType.bill ? 'BILL' : 'CH';
    final typeLabel = data.type == HistoryDocumentType.bill
        ? 'Bill'
        : 'Challan';
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 82),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: Color(0xFFE1E5EE))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.partyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    children: [
                      Text(
                        '$typeLabel - '
                        '${DateFormat('dd MMM yyyy').format(data.documentDate)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        data.status.label,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              data.status ==
                                      DocumentTransactionStatus.cancelled ||
                                  data.status ==
                                      DocumentTransactionStatus.billCancelled
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (data.totalTaka != null)
                        Text('${data.totalTaka} Taka'),
                      if (data.totalMetres != null)
                        Text('${data.totalMetres} MTR'),
                    ],
                  ),
                ],
              ),
            ),
            actions ?? const SizedBox.shrink(),
            const SizedBox(width: 12),
            DocumentNumberBadge(
              label: '$prefix ${data.documentNumber}',
              semanticLabel: '$typeLabel number ${data.documentNumber}',
            ),
          ],
        ),
      ),
    );
  }
}
