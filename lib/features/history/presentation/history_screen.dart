import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/intentional_empty_state.dart';
import '../../bills/domain/bill.dart';
import '../../bills/domain/bill_validation_service.dart';
import '../../challans/domain/challan.dart';
import '../../transactions/domain/document_transaction.dart';
import 'history_row.dart';

enum _HistoryAction {
  viewChallan,
  viewBill,
  createBill,
  edit,
  print,
  regeneratePdf,
  cancel,
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String? _financialYear;
  DocumentTransactionStatus? _status;
  late Future<List<DocumentTransaction>> _records;
  late Future<List<String>> _years;

  @override
  void initState() {
    super.initState();
    _years = ref
        .read(documentTransactionRepositoryProvider)
        .listFinancialYears();
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _reload() {
    _records = ref
        .read(documentTransactionRepositoryProvider)
        .listHistory(
          query: _search.text,
          financialYear: _financialYear,
          status: _status,
        );
  }

  void _scheduleReload() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(_reload);
    });
  }

  Future<void> _action(
    DocumentTransaction transaction,
    _HistoryAction action,
  ) async {
    final challan = transaction.challan;
    final bill = transaction.bill;
    switch (action) {
      case _HistoryAction.viewChallan:
        context.go('/challans/${challan.id}');
        return;
      case _HistoryAction.viewBill:
        context.go('/bills/${bill!.id}');
        return;
      case _HistoryAction.createBill:
        context.go('/challans/${challan.id}/bill');
        return;
      case _HistoryAction.edit:
        context.go(
          bill == null
              ? '/challans/${challan.id}/edit'
              : '/bills/${bill.id}/edit',
        );
        return;
      case _HistoryAction.print:
        await _print(transaction);
        return;
      case _HistoryAction.regeneratePdf:
        await _regenerate(transaction);
        return;
      case _HistoryAction.cancel:
        await _cancel(transaction);
        return;
    }
  }

  Future<void> _print(DocumentTransaction transaction) async {
    final bill = transaction.bill;
    if (bill != null && bill.status != BillStatus.draft) {
      final taxErrors = const BillValidationService()
          .validatePersistedTaxPolicy(bill);
      if (taxErrors.isNotEmpty) {
        _message(taxErrors.values.join(' '));
        return;
      }
      var current = bill;
      if (current.currentPdfPath == null ||
          !await File(current.currentPdfPath!).exists()) {
        final outcome = await ref
            .read(billApplicationServiceProvider)
            .regeneratePdf(current.id);
        if (!outcome.pdfGenerated) {
          _message('Bill PDF regeneration failed.');
          return;
        }
        current = outcome.bill;
      }
      await ref
          .read(billPrintServiceProvider)
          .printPdf(current, current.currentPdfPath!);
      return;
    }
    var challan = transaction.challan;
    if (challan.currentPdfPath == null ||
        !await File(challan.currentPdfPath!).exists()) {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .regeneratePdf(challan.id);
      if (!outcome.pdfGenerated) {
        _message('Challan PDF regeneration failed.');
        return;
      }
      challan = outcome.challan;
    }
    await ref
        .read(challanPrintServiceProvider)
        .printPdf(challan, challan.currentPdfPath!);
  }

  Future<void> _regenerate(DocumentTransaction transaction) async {
    final bill = transaction.bill;
    if (bill != null && bill.status != BillStatus.draft) {
      final taxErrors = const BillValidationService()
          .validatePersistedTaxPolicy(bill);
      if (taxErrors.isNotEmpty) {
        _message(taxErrors.values.join(' '));
        return;
      }
      final outcome = await ref
          .read(billApplicationServiceProvider)
          .regeneratePdf(bill.id);
      _message(
        outcome.pdfGenerated
            ? 'Bill PDF regenerated.'
            : 'Bill remains saved, but PDF generation failed.',
      );
    } else {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .regeneratePdf(transaction.challan.id);
      _message(
        outcome.pdfGenerated
            ? 'Challan PDF regenerated.'
            : 'Challan remains saved, but PDF generation failed.',
      );
    }
    if (mounted) setState(_reload);
  }

  Future<void> _cancel(DocumentTransaction transaction) async {
    final bill = transaction.bill;
    final controller = TextEditingController();
    final target = bill == null ? 'Challan' : 'Bill';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel $target ${transaction.documentNumber}?'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Cancellation reason (optional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep $target'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cancel $target'),
          ),
        ],
      ),
    );
    final reason = controller.text;
    controller.dispose();
    if (confirmed != true) return;
    if (bill == null) {
      await ref
          .read(challanApplicationServiceProvider)
          .cancel(transaction.challan.id, reason: reason);
    } else {
      await ref
          .read(billApplicationServiceProvider)
          .cancel(bill.id, reason: reason);
    }
    if (mounted) setState(_reload);
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 3,
      title: 'History',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Document History',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 780;
                    final controls = [
                      TextField(
                        controller: _search,
                        onChanged: (_) => _scheduleReload(),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search Party, Challan No. or Bill No.',
                        ),
                      ),
                      FutureBuilder<List<String>>(
                        future: _years,
                        builder: (context, snapshot) =>
                            DropdownButtonFormField<String?>(
                              initialValue: _financialYear,
                              decoration: const InputDecoration(
                                labelText: 'Financial year',
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('All years'),
                                ),
                                for (final year in snapshot.data ?? const [])
                                  DropdownMenuItem(
                                    value: year,
                                    child: Text(year),
                                  ),
                              ],
                              onChanged: (value) => setState(() {
                                _financialYear = value;
                                _reload();
                              }),
                            ),
                      ),
                      DropdownButtonFormField<DocumentTransactionStatus?>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('All statuses'),
                          ),
                          for (final status in DocumentTransactionStatus.values)
                            DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                        ],
                        onChanged: (value) => setState(() {
                          _status = value;
                          _reload();
                        }),
                      ),
                    ];
                    if (narrow) {
                      return Column(
                        children: [
                          for (final control in controls) ...[
                            control,
                            const SizedBox(height: 10),
                          ],
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(flex: 2, child: controls[0]),
                        const SizedBox(width: 12),
                        Expanded(child: controls[1]),
                        const SizedBox(width: 12),
                        Expanded(child: controls[2]),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<DocumentTransaction>>(
              future: _records,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return IntentionalEmptyState(
                    icon: Icons.error_outline,
                    title: 'History could not be loaded',
                    message: '${snapshot.error}',
                  );
                }
                final records = snapshot.data ?? const [];
                if (records.isEmpty) {
                  return const IntentionalEmptyState(
                    icon: Icons.history_outlined,
                    title: 'No document history yet',
                    message:
                        'Saved Challans and linked Bills will appear here '
                        'across all financial years.',
                  );
                }
                return ListView.builder(
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final transaction = records[index];
                    final bill = transaction.bill;
                    return HistoryRow(
                      data: HistoryRowData(
                        partyName: transaction.partyName,
                        documentNumber: '${transaction.documentNumber}',
                        documentDate: transaction.displayDate.toLocal(),
                        type: transaction.badgePrefix == 'BILL'
                            ? HistoryDocumentType.bill
                            : HistoryDocumentType.challan,
                        status: transaction.status,
                        totalTaka: transaction.totalTaka,
                        totalMetres: transaction.totalMetres,
                      ),
                      onTap: () =>
                          context.go('/transactions/${transaction.sourceId}'),
                      actions: PopupMenuButton<_HistoryAction>(
                        tooltip: 'Document actions',
                        onSelected: (action) => _action(transaction, action),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: _HistoryAction.viewChallan,
                            child: Text('View Challan'),
                          ),
                          if (bill == null &&
                              transaction.challan.status !=
                                  ChallanStatus.cancelled)
                            const PopupMenuItem(
                              value: _HistoryAction.createBill,
                              child: Text('Create Bill Draft'),
                            ),
                          if (bill != null)
                            const PopupMenuItem(
                              value: _HistoryAction.viewBill,
                              child: Text('View Bill'),
                            ),
                          PopupMenuItem(
                            value: _HistoryAction.edit,
                            enabled:
                                bill?.canEdit ?? transaction.challan.canEdit,
                            child: const Text('Edit'),
                          ),
                          PopupMenuItem(
                            value: _HistoryAction.print,
                            enabled: bill?.status != BillStatus.draft,
                            child: const Text('Print'),
                          ),
                          PopupMenuItem(
                            value: _HistoryAction.regeneratePdf,
                            enabled: bill?.status != BillStatus.draft,
                            child: const Text('Regenerate PDF'),
                          ),
                          PopupMenuItem(
                            value: _HistoryAction.cancel,
                            enabled:
                                bill?.canCancel ??
                                (transaction.challan.status ==
                                    ChallanStatus.billPending),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
