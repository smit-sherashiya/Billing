import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/document_number_badge.dart';
import '../domain/document_transaction.dart';

class TransactionRowData {
  TransactionRowData({
    required this.partyName,
    required this.challanNumber,
    DateTime? date,
    DateTime? billDate,
    this.billNumber,
    this.status = DocumentTransactionStatus.billPending,
    this.totalTaka,
    this.totalMetres,
    this.rate,
    this.finalAmount,
  }) : date = date ?? billDate ?? DateTime.fromMillisecondsSinceEpoch(0);

  final String partyName;
  final String challanNumber;
  final DateTime date;
  final String? billNumber;
  final DocumentTransactionStatus status;
  final int? totalTaka;
  final String? totalMetres;
  final String? rate;
  final String? finalAmount;
}

class TransactionRow extends StatelessWidget {
  const TransactionRow({required this.data, super.key, this.onTap});

  final TransactionRowData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badgePrefix = data.billNumber == null ? 'CH' : 'BILL';
    final badgeNumber = data.billNumber ?? data.challanNumber;
    return Semantics(
      button: onTap != null,
      label: 'Open Challan ${data.challanNumber} for ${data.partyName}',
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
                      spacing: 12,
                      runSpacing: 3,
                      children: [
                        Text(
                          'Challan ${data.challanNumber}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          data.status.label,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color:
                                    data.status ==
                                            DocumentTransactionStatus
                                                .cancelled ||
                                        data.status ==
                                            DocumentTransactionStatus
                                                .billCancelled
                                    ? Theme.of(context).colorScheme.error
                                    : Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (data.totalTaka != null)
                          Text('${data.totalTaka} Taka'),
                        if (data.totalMetres != null)
                          Text('${data.totalMetres} MTR'),
                        if (data.rate != null) Text('Rate Rs. ${data.rate}'),
                        if (data.finalAmount != null)
                          Text(
                            'Amount Rs. ${data.finalAmount}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMM yyyy').format(data.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              DocumentNumberBadge(
                label: '$badgePrefix $badgeNumber',
                semanticLabel:
                    '${data.billNumber == null ? 'Challan' : 'Bill'} number '
                    '$badgeNumber',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
