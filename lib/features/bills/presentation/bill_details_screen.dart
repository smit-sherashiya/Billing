import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/bill_validation_service.dart';

class BillDetailsScreen extends ConsumerStatefulWidget {
  const BillDetailsScreen({required this.billId, super.key});

  final int billId;

  @override
  ConsumerState<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDetailsScreenState extends ConsumerState<BillDetailsScreen> {
  late Future<Bill?> _bill;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _bill = ref.read(billRepositoryProvider).getById(widget.billId);
  }

  Future<void> _regenerate() async {
    final outcome = await ref
        .read(billApplicationServiceProvider)
        .regeneratePdf(widget.billId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outcome.pdfGenerated
              ? 'Bill PDF regenerated.'
              : 'Bill remains saved, but PDF generation failed: '
                    '${outcome.pdfError}',
        ),
      ),
    );
    setState(_reload);
  }

  Future<void> _print(Bill bill) async {
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    if (taxErrors.isNotEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(taxErrors.values.join(' '))));
      return;
    }
    final path = bill.currentPdfPath;
    if (path == null || !await File(path).exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Regenerate the Bill PDF before printing.'),
        ),
      );
      return;
    }
    await ref.read(billPrintServiceProvider).printPdf(bill, path);
  }

  Future<void> _cancel(Bill bill) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Bill?'),
        content: TextField(
          controller: reason,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Cancellation reason (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Bill'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Bill'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(billApplicationServiceProvider)
          .cancel(bill.id, reason: reason.text);
      if (mounted) setState(_reload);
    }
    reason.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 1,
      title: 'Bill Details',
      child: FutureBuilder<Bill?>(
        future: _bill,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading Bill details\u2026',
            );
          }
          final bill = snapshot.data;
          if (bill == null) {
            return const SpeedyErrorState(
              title: 'Bill unavailable',
              message: 'The requested Bill could not be found.',
              actionLabel: null,
            );
          }
          return _content(context, bill);
        },
      ),
    );
  }

  Widget _content(BuildContext context, Bill bill) {
    final calculation = bill.calculation;
    final hasCurrentPdf = bill.currentPdfPath != null;
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    final taxSupported = taxErrors.isEmpty;
    return SingleChildScrollView(
      child: SpeedyResponsiveContainer(
        maxWidth: SpeedyLayout.contentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpeedyPageHeader(
              title: 'Bill ${bill.documentNumber}',
              subtitle:
                  'FY ${bill.financialYear} \u00b7 ${bill.party.partyName}',
              actions: [_statusChip(bill)],
            ),
            const SizedBox(height: SpeedySpacing.md),
            _actions(context, bill, hasCurrentPdf, taxSupported),
            if (!bill.isDraft && !hasCurrentPdf) ...[
              const SizedBox(height: SpeedySpacing.md),
              const SpeedyInlineFeedback(
                title: 'PDF unavailable for the current revision.',
                message: 'Printing stays disabled until Retry PDF succeeds.',
                tone: SpeedyFeedbackTone.error,
              ),
            ],
            if (!taxSupported) ...[
              const SizedBox(height: SpeedySpacing.md),
              SpeedyInlineFeedback(
                title: 'Unsupported tax data',
                message: taxErrors.values.join(' '),
                tone: SpeedyFeedbackTone.error,
              ),
            ],
            const SizedBox(height: SpeedySpacing.lg),
            _overview(context, bill),
            const SizedBox(height: SpeedySpacing.md),
            SurfacePanel(
              child: _BillValue(
                label: 'Bill Remark',
                value: bill.remark?.trim().isNotEmpty == true
                    ? bill.remark!
                    : '\u2014',
              ),
            ),
            if (bill.cancellationReason case final reason?) ...[
              const SizedBox(height: SpeedySpacing.md),
              SpeedyInlineFeedback(
                title: 'Cancellation reason',
                message: reason,
                tone: SpeedyFeedbackTone.error,
              ),
            ],
            const SizedBox(height: SpeedySpacing.lg),
            if (taxSupported && calculation != null)
              _calculationSummary(context, bill, calculation)
            else if (bill.isDraft)
              const SpeedyInlineFeedback(
                title: 'Calculation pending',
                message: 'Enter a Rate and finalise the Bill to save totals.',
                tone: SpeedyFeedbackTone.info,
              ),
            const SizedBox(height: SpeedySpacing.lg),
            _revisionTimeline(bill),
          ],
        ),
      ),
    );
  }

  Widget _actions(
    BuildContext context,
    Bill bill,
    bool hasCurrentPdf,
    bool taxSupported,
  ) {
    return Wrap(
      spacing: SpeedySpacing.xs,
      runSpacing: SpeedySpacing.xs,
      children: [
        if (bill.canEdit)
          FilledButton.icon(
            onPressed: () => context.go('/bills/${bill.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
            label: Text(bill.isDraft ? 'Resume Draft' : 'Edit Bill'),
          ),
        OutlinedButton.icon(
          onPressed: () => context.go('/challans/${bill.challanId}'),
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('View Challan'),
        ),
        if (!bill.isDraft)
          OutlinedButton.icon(
            onPressed: !hasCurrentPdf || !taxSupported
                ? null
                : () => _print(bill),
            icon: const Icon(Icons.print_outlined),
            label: const Text('Print'),
          ),
        if (!bill.isDraft)
          OutlinedButton.icon(
            onPressed: taxSupported ? _regenerate : null,
            icon: const Icon(Icons.refresh_outlined),
            label: Text(hasCurrentPdf ? 'Regenerate PDF' : 'Retry PDF'),
          ),
        if (bill.canCancel)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _cancel(bill),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Cancel Bill'),
          ),
      ],
    );
  }

  Widget _overview(BuildContext context, Bill bill) {
    final values = <({String label, String value})>[
      (label: 'Party', value: bill.party.partyName),
      (label: 'Broker', value: bill.broker.brokerName ?? 'Direct / No Broker'),
      (label: 'Quality', value: bill.quality.qualityName),
      (label: 'Bill Date', value: _date(bill.billDate)),
      (label: 'Supply Date', value: _date(bill.supplyDate)),
      (label: 'Due Days', value: '${bill.dueDays} days'),
      (label: 'Due Date \u00b7 Calculated', value: _date(bill.dueDate)),
      (
        label: 'Place of Supply',
        value: '${bill.placeOfSupplyState} (${bill.placeOfSupplyStateCode})',
      ),
      (
        label: 'Rate',
        value: bill.rate == null ? '\u2014' : 'Rs. ${bill.rate!.formatted}',
      ),
    ];
    return SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill overview', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: SpeedySpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth < SpeedyLayout.compactBreakpoint
                  ? constraints.maxWidth
                  : (constraints.maxWidth - SpeedySpacing.md) / 2;
              return Wrap(
                spacing: SpeedySpacing.md,
                runSpacing: SpeedySpacing.md,
                children: [
                  for (final value in values)
                    SizedBox(
                      width: width,
                      child: _BillValue(label: value.label, value: value.value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _calculationSummary(
    BuildContext context,
    Bill bill,
    BillCalculation calculation,
  ) {
    final values = <({String label, String value, bool strong})>[
      (label: 'Total Taka', value: '${bill.totalTaka}', strong: false),
      (label: 'Total Metres', value: bill.totalMetresFormatted, strong: false),
      (label: 'Rate', value: 'Rs. ${bill.rate!.formatted}', strong: false),
      (
        label: 'Taxable Amount',
        value: 'Rs. ${formatPaise(calculation.taxableAmountPaise)}',
        strong: false,
      ),
      (
        label: 'CGST 2.5%',
        value: 'Rs. ${formatPaise(calculation.cgstPaise)}',
        strong: false,
      ),
      (
        label: 'SGST 2.5%',
        value: 'Rs. ${formatPaise(calculation.sgstPaise)}',
        strong: false,
      ),
      (
        label: 'Pre-round Total',
        value: 'Rs. ${formatPaise(calculation.preRoundTotalPaise)}',
        strong: false,
      ),
      (
        label: 'Round-off',
        value: 'Rs. ${formatPaise(calculation.roundOffPaise)}',
        strong: false,
      ),
      (
        label: 'Final Bill Amount',
        value: 'Rs. ${formatPaise(calculation.finalAmountPaise)}',
        strong: true,
      ),
    ];
    return SpeedySection(
      title: 'Calculation Summary',
      subtitle: 'GST is fixed at CGST 2.5% + SGST 2.5%.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < SpeedyLayout.compactBreakpoint
              ? constraints.maxWidth
              : (constraints.maxWidth - SpeedySpacing.md) / 2;
          return Wrap(
            spacing: SpeedySpacing.md,
            runSpacing: SpeedySpacing.sm,
            children: [
              for (final value in values)
                SizedBox(
                  width: width,
                  child: _CalculationValue(
                    label: value.label,
                    value: value.value,
                    strong: value.strong,
                  ),
                ),
              SizedBox(
                width: constraints.maxWidth,
                child: Text(
                  calculation.amountInWords,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _revisionTimeline(Bill bill) {
    return SpeedySection(
      title: 'Bill revision timeline',
      subtitle: 'Saved current-document events. Full history follows in B8.',
      child: FutureBuilder<List<BillRevision>>(
        future: ref.read(billRepositoryProvider).listRevisions(bill.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading revision history\u2026',
            );
          }
          final revisions = snapshot.data ?? const [];
          if (revisions.isEmpty) {
            return const Text('No revision history is available.');
          }
          return Column(
            children: [
              for (var index = 0; index < revisions.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: Text(
                    'Revision ${revisions[index].revisionNumber} \u00b7 '
                    '${revisions[index].eventType.replaceAll('_', ' ')}',
                  ),
                  subtitle: Text(_dateTime(revisions[index].createdAt)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _statusChip(Bill bill) => switch (bill.status) {
    BillStatus.draft => const SpeedyStatusChip(
      label: 'Draft',
      kind: SpeedyStatusKind.info,
    ),
    BillStatus.finalised => const SpeedyStatusChip(
      label: 'Finalised',
      kind: SpeedyStatusKind.success,
    ),
    BillStatus.cancelled => const SpeedyStatusChip(
      label: 'Cancelled',
      kind: SpeedyStatusKind.error,
    ),
  };

  String _date(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  String _dateTime(DateTime date) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
}

class _BillValue extends StatelessWidget {
  const _BillValue({required this.label, required this.value});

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

class _CalculationValue extends StatelessWidget {
  const _CalculationValue({
    required this.label,
    required this.value,
    required this.strong,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: strong
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SpeedySpacing.sm),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: SpeedySpacing.sm,
          children: [
            Text(label),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: strong
                    ? SpeedyTypography.bold
                    : SpeedyTypography.semiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
