import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/detail_field.dart';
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
            return const Center(child: CircularProgressIndicator());
          }
          final bill = snapshot.data;
          if (bill == null) return const Center(child: Text('Bill not found.'));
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
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bill ${bill.documentNumber}',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
                  Chip(label: Text(bill.status.label)),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Wrap(
                    spacing: 28,
                    runSpacing: 16,
                    children: [
                      DetailField(
                        label: 'Financial Year',
                        value: bill.financialYear,
                      ),
                      DetailField(
                        label: 'Challan No.',
                        value: '${bill.documentNumber}',
                      ),
                      DetailField(label: 'Party', value: bill.party.partyName),
                      DetailField(
                        label: 'Quality',
                        value: bill.quality.qualityName,
                      ),
                      DetailField(
                        label: 'Bill Date',
                        value: _date(bill.billDate),
                      ),
                      DetailField(
                        label: 'Supply Date',
                        value: _date(bill.supplyDate),
                      ),
                      DetailField(
                        label: 'Due',
                        value: '${bill.dueDays} days - ${_date(bill.dueDate)}',
                      ),
                      DetailField(
                        label: 'Place of Supply',
                        value:
                            '${bill.placeOfSupplyState} '
                            '(${bill.placeOfSupplyStateCode})',
                      ),
                      DetailField(
                        label: 'Rate',
                        value: bill.rate == null
                            ? 'Not entered'
                            : 'Rs. ${bill.rate!.formatted}',
                      ),
                      DetailField(
                        label: 'Total',
                        value:
                            '${bill.totalTaka} Taka / '
                            '${bill.totalMetresFormatted} MTR',
                      ),
                      if (calculation != null)
                        DetailField(
                          label: 'Final Bill Amount',
                          value:
                              'Rs. ${formatPaise(calculation.finalAmountPaise)}',
                        ),
                      DetailField(
                        label: 'Bill Remark',
                        value: bill.remark ?? '-',
                      ),
                    ],
                  ),
                ),
              ),
              if (!taxSupported) ...[
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: const Text('Unsupported tax data'),
                    subtitle: Text(taxErrors.values.join(' ')),
                  ),
                ),
              ] else if (calculation != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Wrap(
                      spacing: 28,
                      runSpacing: 12,
                      children: [
                        _amount('Taxable', calculation.taxableAmountPaise),
                        _amount('CGST 2.5%', calculation.cgstPaise),
                        _amount('SGST 2.5%', calculation.sgstPaise),
                        _amount('Round-Off', calculation.roundOffPaise),
                        Text(calculation.amountInWords),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              if (!bill.isDraft && !hasCurrentPdf) ...[
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.error_outline),
                    title: Text('PDF unavailable for the current revision.'),
                    subtitle: Text(
                      'Printing stays disabled until Retry PDF succeeds.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/challans/${bill.challanId}'),
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('View Challan'),
                  ),
                  if (bill.canEdit)
                    FilledButton.icon(
                      onPressed: () => context.go('/bills/${bill.id}/edit'),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(bill.isDraft ? 'Resume Draft' : 'Edit Bill'),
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
                      label: Text(
                        hasCurrentPdf ? 'Regenerate PDF' : 'Retry PDF',
                      ),
                    ),
                  if (bill.canCancel)
                    TextButton.icon(
                      onPressed: () => _cancel(bill),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancel Bill'),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Bill revision timeline',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<BillRevision>>(
                future: ref.read(billRepositoryProvider).listRevisions(bill.id),
                builder: (context, snapshot) {
                  final revisions = snapshot.data ?? const [];
                  return Card(
                    child: Column(
                      children: [
                        for (final revision in revisions)
                          ListTile(
                            leading: CircleAvatar(
                              child: Text('${revision.revisionNumber}'),
                            ),
                            title: Text(
                              revision.eventType.replaceAll('_', ' '),
                            ),
                            subtitle: Text(_dateTime(revision.createdAt)),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _amount(String label, int paise) =>
      Text('$label: Rs. ${formatPaise(paise)}');

  String _date(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  String _dateTime(DateTime date) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
}
