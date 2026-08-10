import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/presentation/design_system/design_system.dart';
import '../../bills/domain/bill_calculator.dart';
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
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label:
        'Open Challan ${data.challanNumber} for ${data.partyName}, '
        '${data.status.label}',
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        mouseCursor: onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        hoverColor: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.28),
        focusColor: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.45),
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
                ? _WideTransactionRow(data: data)
                : _CompactTransactionRow(data: data),
          ),
        ),
      ),
    ),
  );
}

class _WideTransactionRow extends StatelessWidget {
  const _WideTransactionRow({required this.data});

  final TransactionRowData data;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 116, child: _DocumentIdentity(data: data)),
      const SizedBox(width: SpeedySpacing.md),
      Expanded(
        flex: 3,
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
      SizedBox(
        width: 100,
        child: Text(DateFormat('dd MMM yyyy').format(data.date)),
      ),
      _NumericTransactionCell(
        width: 64,
        value: data.totalTaka == null ? '—' : '${data.totalTaka}',
      ),
      _NumericTransactionCell(width: 80, value: data.totalMetres ?? '—'),
      _NumericTransactionCell(
        width: 84,
        value: data.rate == null ? '—' : '₹${_formatMoneyText(data.rate!)}',
      ),
      _NumericTransactionCell(
        width: 108,
        value: data.finalAmount == null
            ? '—'
            : '₹${_formatMoneyText(data.finalAmount!)}',
        strong: data.finalAmount != null,
      ),
      const SizedBox(width: SpeedySpacing.sm),
      SizedBox(
        width: 184,
        child: Align(
          alignment: Alignment.centerLeft,
          child: _TransactionStatus(status: data.status),
        ),
      ),
      const Icon(Icons.chevron_right, size: 20),
    ],
  );
}

class _NumericTransactionCell extends StatelessWidget {
  const _NumericTransactionCell({
    required this.width,
    required this.value,
    this.strong = false,
  });

  final double width;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: value == '—' ? SpeedyColors.textDisabled : null,
        fontWeight: strong ? SpeedyTypography.semiBold : null,
      ),
    ),
  );
}

class _CompactTransactionRow extends StatelessWidget {
  const _CompactTransactionRow({required this.data});

  final TransactionRowData data;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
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
                const SizedBox(width: SpeedySpacing.xs),
                _TransactionStatus(status: data.status),
              ],
            ),
            const SizedBox(height: SpeedySpacing.xxs),
            Wrap(
              spacing: SpeedySpacing.sm,
              runSpacing: SpeedySpacing.xxs,
              children: [
                Text('CH ${data.challanNumber}'),
                if (data.billNumber != null) Text('BILL ${data.billNumber}'),
                Text(DateFormat('dd MMM yyyy').format(data.date)),
                ..._metrics(context, data),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(width: SpeedySpacing.xs),
      const Padding(
        padding: EdgeInsets.only(top: SpeedySpacing.xs),
        child: Icon(Icons.chevron_right, size: 20),
      ),
    ],
  );
}

class _DocumentIdentity extends StatelessWidget {
  const _DocumentIdentity({required this.data});

  final TransactionRowData data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'CH ${data.challanNumber}',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: SpeedyTypography.semiBold),
      ),
      if (data.billNumber != null)
        Text(
          'BILL ${data.billNumber}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
    ],
  );
}

class _TransactionStatus extends StatelessWidget {
  const _TransactionStatus({required this.status});

  final DocumentTransactionStatus status;

  @override
  Widget build(BuildContext context) => SpeedyStatusChip(
    label: status.label,
    kind: switch (status) {
      DocumentTransactionStatus.billed => SpeedyStatusKind.success,
      DocumentTransactionStatus.billDraft => SpeedyStatusKind.info,
      DocumentTransactionStatus.billPending => SpeedyStatusKind.warning,
      DocumentTransactionStatus.cancelled => SpeedyStatusKind.error,
    },
  );
}

List<Widget> _metrics(BuildContext context, TransactionRowData data) => [
  if (data.totalTaka != null) Text('${data.totalTaka} Taka'),
  if (data.totalMetres != null) Text('${data.totalMetres} MTR'),
  if (data.rate != null) Text('Rate ₹${_formatMoneyText(data.rate!)}'),
  if (data.finalAmount != null)
    Text(
      '₹${_formatMoneyText(data.finalAmount!)}',
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(fontWeight: SpeedyTypography.semiBold),
    ),
];

String _formatMoneyText(String value) {
  final normalized = value.replaceAll(',', '').trim();
  final match = RegExp(r'^(-?)(\d+)(?:\.(\d{1,2}))?$').firstMatch(normalized);
  if (match == null) return value;
  final fraction = (match.group(3) ?? '').padRight(2, '0');
  final paise = int.parse(match.group(2)!) * 100 + int.parse(fraction);
  return formatIndianPaise(match.group(1) == '-' ? -paise : paise);
}
