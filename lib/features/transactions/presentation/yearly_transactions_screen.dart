import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/intentional_empty_state.dart';
import '../../bills/domain/bill_calculator.dart';
import '../../backup/presentation/local_backup_status_bar.dart';
import '../../sales_register/application/sales_register_export_service.dart';
import '../domain/document_transaction.dart';
import 'transaction_row.dart';

class YearlyTransactionsScreen extends ConsumerStatefulWidget {
  const YearlyTransactionsScreen({super.key});

  @override
  ConsumerState<YearlyTransactionsScreen> createState() =>
      _YearlyTransactionsScreenState();
}

class _YearlyTransactionsScreenState
    extends ConsumerState<YearlyTransactionsScreen> {
  late Future<List<DocumentTransaction>> _transactions;
  late String _financialYear;
  DocumentTransactionStatus? _status;

  @override
  void initState() {
    super.initState();
    _financialYear =
        ref
            .read(appCoordinatorProvider)
            .activeProfile
            ?.data
            .defaultFinancialYear ??
        '';
    _reload();
    Future<void>.microtask(() async {
      await ref
          .read(salesRegisterExportControllerProvider)
          .initialize(_financialYear);
    });
  }

  void _reload() {
    _transactions = ref
        .read(documentTransactionRepositoryProvider)
        .listForFinancialYear(_financialYear, status: _status);
  }

  Future<void> _selectFinancialYear(String value) async {
    _financialYear = value;
    await ref
        .read(salesRegisterExportControllerProvider)
        .selectFinancialYear(value);
    if (mounted) {
      setState(_reload);
    }
  }

  Future<void> _exportSalesRegister() async {
    final controller = ref.read(salesRegisterExportControllerProvider);
    try {
      final result = await controller.export(
        confirmOverwrite: _confirmOverwrite,
      );
      if (!mounted) return;
      switch (result.outcome) {
        case SalesRegisterExportOutcome.saved:
          _message('Sales Register saved to ${result.savedPath}.');
          return;
        case SalesRegisterExportOutcome.empty:
          _message(
            'No finalised or cancelled Bills exist for $_financialYear. '
            'No workbook was created.',
          );
          return;
        case SalesRegisterExportOutcome.cancelled:
          _message('Export cancelled. No workbook was changed.');
          return;
        case SalesRegisterExportOutcome.incompatibleTax:
          await _showTaxCompatibilityError(result);
          return;
      }
    } catch (error) {
      if (mounted) {
        _message('Sales Register export failed: $error');
      }
    }
  }

  Future<bool> _confirmOverwrite(String path) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace existing workbook?'),
        content: Text(
          'A file already exists at:\n\n$path\n\n'
          'Replace only this exported workbook?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Existing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace Workbook'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _showTaxCompatibilityError(SalesRegisterExportResult result) {
    final issues = result.validation!.issues;
    final details = issues
        .map((issue) => 'Bill ${issue.billNumber}: ${issue.reasons.join(', ')}')
        .join('\n');
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sales Register export blocked'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            child: Text(
              'The approved Sales Register has columns only for CGST 2.5% '
              'and SGST 2.5%. It has no IGST or alternative GST columns.\n\n'
              'Affected Bills:\n$details\n\n'
              'No workbook was created.',
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final export = ref.watch(salesRegisterExportControllerProvider);
    final years = <String>{
      if (_financialYear.isNotEmpty) _financialYear,
      ...export.financialYears,
    }.toList()..sort((a, b) => b.compareTo(a));
    return DesktopShell(
      selectedIndex: 1,
      title: 'Yearly Transactions',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 18,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const _ClientCompanyIdentity(),
                    Text(
                      'Yearly Transactions',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Saved Challans and linked Bills for financial year '
                  '$_financialYear',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 170,
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('transaction-fy-$_financialYear'),
                        initialValue: _financialYear.isEmpty
                            ? null
                            : _financialYear,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Financial year',
                        ),
                        items: [
                          for (final year in years)
                            DropdownMenuItem(value: year, child: Text(year)),
                        ],
                        onChanged: export.loading
                            ? null
                            : (value) {
                                if (value != null) {
                                  _selectFinancialYear(value);
                                }
                              },
                      ),
                    ),
                    SizedBox(
                      width: 190,
                      child:
                          DropdownButtonFormField<DocumentTransactionStatus?>(
                            initialValue: _status,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Transaction status',
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('All'),
                              ),
                              for (final status
                                  in DocumentTransactionStatus.values)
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
                    ),
                    Semantics(
                      label:
                          '${export.eligibleCount} eligible Bills for Excel export',
                      child: Chip(
                        avatar: const Icon(
                          Icons.receipt_long_outlined,
                          size: 18,
                        ),
                        label: Text(
                          export.loading
                              ? 'Checking Bills…'
                              : '${export.eligibleCount} eligible Bills',
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      key: const Key('export-sales-register'),
                      onPressed:
                          export.loading ||
                              export.exporting ||
                              export.eligibleCount == 0
                          ? null
                          : _exportSalesRegister,
                      icon: export.exporting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.table_view_outlined),
                      label: Text(
                        export.exporting ? 'Exporting…' : 'Export Excel',
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh Transactions',
                      onPressed: () async {
                        setState(_reload);
                        await ref
                            .read(salesRegisterExportControllerProvider)
                            .selectFinancialYear(_financialYear);
                      },
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                if (!export.loading && export.eligibleCount == 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    'No finalised or cancelled Bills are available for this '
                    'financial year. An empty workbook will not be created.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (export.savedPath != null) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.secondaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 20),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Saved: ${export.savedPath}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              try {
                                await export.openFolder();
                              } catch (error) {
                                _message('Could not open the folder: $error');
                              }
                            },
                            icon: const Icon(Icons.folder_open_outlined),
                            label: const Text('Open Folder'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<DocumentTransaction>>(
              future: _transactions,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return IntentionalEmptyState(
                    icon: Icons.error_outline,
                    title: 'Transactions could not be loaded',
                    message: '${snapshot.error}',
                  );
                }
                final transactions = snapshot.data ?? const [];
                if (transactions.isEmpty) {
                  return IntentionalEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No current-year Challans',
                    message:
                        'Create a Challan from Party Details. It will appear '
                        'here immediately after it is saved.',
                  );
                }
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    final bill = transaction.bill;
                    final calculation = bill?.calculation;
                    return TransactionRow(
                      data: TransactionRowData(
                        partyName: transaction.partyName,
                        challanNumber: '${transaction.documentNumber}',
                        billNumber: transaction.badgePrefix == 'BILL'
                            ? '${transaction.documentNumber}'
                            : null,
                        date: transaction.displayDate.toLocal(),
                        status: transaction.status,
                        totalTaka: transaction.totalTaka,
                        totalMetres: transaction.totalMetres,
                        rate: bill?.rate?.formatted,
                        finalAmount: calculation == null
                            ? null
                            : formatPaise(calculation.finalAmountPaise),
                      ),
                      onTap: () =>
                          context.go('/transactions/${transaction.sourceId}'),
                    );
                  },
                );
              },
            ),
          ),
          const LocalBackupStatusBar(),
        ],
      ),
    );
  }
}

class _ClientCompanyIdentity extends ConsumerWidget {
  const _ClientCompanyIdentity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(appCoordinatorProvider).activeProfile?.data;
    final name = profile?.displayName ?? 'Client Company';
    return Semantics(
      label: 'Client company identity: $name',
      child: Container(
        key: const Key('dashboard-company-identity'),
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: FutureBuilder(
          future: ref
              .read(managedAssetRepositoryProvider)
              .getBytes(profile?.logoAssetId),
          builder: (context, snapshot) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 44,
                child: snapshot.data == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(child: Text(_initials(name))),
                      )
                    : Image.memory(snapshot.data!, fit: BoxFit.contain),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Client company',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String value) {
    final words = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((item) => item.isNotEmpty);
    final result = words.take(2).map((item) => item[0].toUpperCase()).join();
    return result.isEmpty ? '?' : result;
  }
}
