import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../bills/domain/bill_calculator.dart';
import '../../sales_register/application/sales_register_export_controller.dart';
import '../../sales_register/application/sales_register_export_service.dart';
import '../domain/document_transaction.dart';
import 'transaction_row.dart';

final _transactionsSessionStateProvider = Provider(
  (ref) => _TransactionsSessionState(),
);

class _TransactionsSessionState {
  String? financialYear;
  String query = '';
  DocumentTransactionStatus? status;
  List<String> years = const [];
  String? cachedFinancialYear;
  List<DocumentTransaction>? cachedTransactions;
}

class YearlyTransactionsScreen extends ConsumerStatefulWidget {
  const YearlyTransactionsScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<YearlyTransactionsScreen> createState() =>
      _YearlyTransactionsScreenState();
}

class _YearlyTransactionsScreenState
    extends ConsumerState<YearlyTransactionsScreen> {
  late Future<List<DocumentTransaction>> _transactions;
  late String _financialYear;
  List<String> _transactionYears = const [];
  DocumentTransactionStatus? _status;
  late String _query;
  late final TextEditingController _searchController;
  late final _TransactionsSessionState _session;

  @override
  void initState() {
    super.initState();
    _session = ref.read(_transactionsSessionStateProvider);
    _query = widget.initialQuery.isNotEmpty
        ? widget.initialQuery
        : _session.query;
    _status = _session.status;
    _transactionYears = _session.years;
    _searchController = TextEditingController(text: _query);
    _financialYear =
        _session.financialYear ?? _currentIndianFinancialYear(DateTime.now());
    _session
      ..financialYear = _financialYear
      ..query = _query;
    _reload();
    Future<void>.microtask(_initializeFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeFilters() async {
    final results = await Future.wait([
      ref.read(documentTransactionRepositoryProvider).listFinancialYears(),
      ref
          .read(salesRegisterExportControllerProvider)
          .initialize(_financialYear),
    ]);
    if (!mounted) return;
    setState(() {
      _transactionYears = results.first as List<String>;
      _session.years = _transactionYears;
    });
  }

  void _reload({bool force = false}) {
    if (!force &&
        _session.cachedFinancialYear == _financialYear &&
        _session.cachedTransactions != null) {
      _transactions = Future.value(_session.cachedTransactions);
      return;
    }
    final financialYear = _financialYear;
    _transactions = ref
        .read(documentTransactionRepositoryProvider)
        .listForFinancialYear(financialYear)
        .then((transactions) {
          _session
            ..cachedFinancialYear = financialYear
            ..cachedTransactions = transactions;
          return transactions;
        });
  }

  Future<void> _selectFinancialYear(String value) async {
    setState(() {
      _financialYear = value;
      _session.financialYear = value;
      _reload();
    });
    await ref
        .read(salesRegisterExportControllerProvider)
        .selectFinancialYear(value);
  }

  List<DocumentTransaction> _filtered(List<DocumentTransaction> transactions) {
    final query = _query.trim().toLowerCase();
    return transactions.where((transaction) {
      if (_status != null && transaction.status != _status) return false;
      if (query.isEmpty) return true;
      final billNumber = transaction.bill?.documentNumber;
      return transaction.partyName.toLowerCase().contains(query) ||
          transaction.documentNumber.toString().contains(query) ||
          (billNumber?.toString().contains(query) ?? false);
    }).toList();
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
      if (mounted) _message('Sales Register export failed: $error');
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
    final details = result.validation!.issues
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
              'Affected Bills:\n$details\n\nNo workbook was created.',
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

  Future<void> _openExportFile() async {
    try {
      await ref.read(salesRegisterExportControllerProvider).openFile();
    } catch (error) {
      _message('Could not open the workbook: $error');
    }
  }

  Future<void> _openExportFolder() async {
    try {
      await ref.read(salesRegisterExportControllerProvider).openFolder();
    } catch (error) {
      _message('Could not open the folder: $error');
    }
  }

  Future<void> _refresh() async {
    setState(() => _reload(force: true));
    await ref
        .read(salesRegisterExportControllerProvider)
        .selectFinancialYear(_financialYear);
  }

  @override
  Widget build(BuildContext context) {
    final export = ref.watch(salesRegisterExportControllerProvider);
    final years = <String>{
      _financialYear,
      ..._transactionYears,
      ...export.financialYears,
    }.toList()..sort((a, b) => b.compareTo(a));
    return DesktopShell(
      selectedIndex: 0,
      title: 'Transactions',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
          return Padding(
            padding: EdgeInsets.all(gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title: 'Transactions',
                  subtitle:
                      'Current Challans and linked Bills for the selected '
                      'financial year.',
                  actions: [
                    SpeedyButton.primary(
                      key: const Key('new-challan-action'),
                      label: 'New Challan',
                      icon: Icons.add,
                      onPressed: () => context.go('/parties'),
                    ),
                  ],
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(
                  padding: const EdgeInsets.all(SpeedySpacing.sm),
                  child: _TransactionsToolbar(
                    searchController: _searchController,
                    queryChanged: (value) => setState(() {
                      _query = value;
                      _session.query = value;
                    }),
                    selectedFinancialYear: _financialYear,
                    years: years,
                    financialYearChanged: export.loading
                        ? null
                        : _selectFinancialYear,
                    status: _status,
                    statusChanged: (value) => setState(() {
                      _status = value;
                      _session.status = value;
                    }),
                    eligibleCount: export.eligibleCount,
                    exportLoading: export.loading || export.exporting,
                    exportGenerating: export.exporting,
                    onExport:
                        export.loading ||
                            export.exporting ||
                            export.eligibleCount == 0
                        ? null
                        : _exportSalesRegister,
                    onRefresh: _refresh,
                  ),
                ),
                if (!export.loading && export.eligibleCount == 0) ...[
                  const SizedBox(height: SpeedySpacing.xs),
                  Text(
                    'No export-eligible Bills are available for '
                    '$_financialYear.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (export.state != SalesRegisterExportState.idle) ...[
                  const SizedBox(height: SpeedySpacing.xs),
                  _exportStatus(export),
                ],
                const SizedBox(height: SpeedySpacing.md),
                Expanded(
                  child: FutureBuilder<List<DocumentTransaction>>(
                    future: _transactions,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const SpeedyLoadingState(
                          message: 'Loading transactions…',
                        );
                      }
                      if (snapshot.hasError) {
                        return SingleChildScrollView(
                          child: SpeedyErrorState(
                            title: 'Transactions could not be loaded',
                            message: '${snapshot.error}',
                            onAction: _refresh,
                          ),
                        );
                      }
                      final all = snapshot.data ?? const [];
                      if (all.isEmpty) {
                        return SingleChildScrollView(
                          child: SpeedyEmptyState(
                            title: 'No transactions for $_financialYear',
                            message:
                                'Create a Challan through Party Master. '
                                'Saved transactions will appear here.',
                            icon: Icons.receipt_long_outlined,
                            actionLabel: 'New Challan',
                            onAction: () => context.go('/parties'),
                          ),
                        );
                      }
                      final transactions = _filtered(all);
                      if (transactions.isEmpty) {
                        return SingleChildScrollView(
                          child: SpeedyEmptyState(
                            key: const Key('transaction-no-results'),
                            title: 'No matching transactions',
                            message:
                                'Try a different Party, document number, or '
                                'status filter.',
                            icon: Icons.search_off_outlined,
                            actionLabel: 'Clear filters',
                            onAction: () => setState(() {
                              _searchController.clear();
                              _query = '';
                              _status = null;
                              _session
                                ..query = ''
                                ..status = null;
                            }),
                          ),
                        );
                      }
                      return _TransactionList(
                        transactions: transactions,
                        onOpen: (transaction) => context.push(
                          '/transactions/${transaction.sourceId}',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _exportStatus(SalesRegisterExportController export) {
    switch (export.state) {
      case SalesRegisterExportState.idle:
        return const SizedBox.shrink();
      case SalesRegisterExportState.generating:
        return const SpeedyInlineFeedback(
          key: Key('sales-register-export-generating'),
          tone: SpeedyFeedbackTone.info,
          title: 'Generating Sales Register',
          message:
              'Rebuilding all eligible Finalised and Cancelled Bills for the '
              'selected viewing FY…',
        );
      case SalesRegisterExportState.success:
        return SurfacePanel(
          key: const Key('sales-register-export-success'),
          padding: const EdgeInsets.symmetric(
            horizontal: SpeedySpacing.sm,
            vertical: SpeedySpacing.xs,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 18,
                color: SpeedyColors.textSecondary,
              ),
              const SizedBox(width: SpeedySpacing.xs),
              Expanded(
                child: Text(
                  export.savedPath!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SpeedyColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: SpeedySpacing.xs),
              SpeedyButton.secondary(
                key: const Key('sales-register-open-file'),
                label: 'Open File',
                icon: Icons.open_in_new_outlined,
                onPressed: _openExportFile,
              ),
              const SizedBox(width: SpeedySpacing.xxs),
              SpeedyButton.quiet(
                key: const Key('sales-register-open-folder'),
                label: 'Open Folder',
                icon: Icons.folder_open_outlined,
                onPressed: _openExportFolder,
              ),
            ],
          ),
        );
      case SalesRegisterExportState.validationBlocked:
        final issues = export.validation?.issues.length ?? 0;
        return SpeedyInlineFeedback(
          key: const Key('sales-register-export-blocked'),
          tone: SpeedyFeedbackTone.warning,
          title: 'Sales Register export blocked',
          message: issues == 0
              ? 'No eligible Bills are available for $_financialYear.'
              : '$issues Bill${issues == 1 ? '' : 's'} failed the fixed '
                    'GST or authoritative-calculation validation. No workbook '
                    'was created.',
        );
      case SalesRegisterExportState.failed:
        return SpeedyInlineFeedback(
          key: const Key('sales-register-export-failed'),
          tone: SpeedyFeedbackTone.error,
          title: 'Sales Register export failed',
          message: '${export.error}',
        );
    }
  }
}

class _TransactionsToolbar extends StatelessWidget {
  const _TransactionsToolbar({
    required this.searchController,
    required this.queryChanged,
    required this.selectedFinancialYear,
    required this.years,
    required this.financialYearChanged,
    required this.status,
    required this.statusChanged,
    required this.eligibleCount,
    required this.exportLoading,
    required this.exportGenerating,
    required this.onExport,
    required this.onRefresh,
  });

  final TextEditingController searchController;
  final ValueChanged<String> queryChanged;
  final String selectedFinancialYear;
  final List<String> years;
  final ValueChanged<String>? financialYearChanged;
  final DocumentTransactionStatus? status;
  final ValueChanged<DocumentTransactionStatus?> statusChanged;
  final int eligibleCount;
  final bool exportLoading;
  final bool exportGenerating;
  final VoidCallback? onExport;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final searchWidth = constraints.maxWidth >= 920
          ? 280.0
          : constraints.maxWidth >= 620
          ? 240.0
          : constraints.maxWidth;
      final search = KeyedSubtree(
        key: const Key('transaction-search'),
        child: SpeedySearchField(
          controller: searchController,
          hintText: 'Search party or document',
          semanticLabel: 'Search transactions',
          onChanged: queryChanged,
        ),
      );
      final financialYear = SizedBox(
        width: 148,
        child: DropdownButtonFormField<String>(
          key: ValueKey('transaction-fy-$selectedFinancialYear'),
          initialValue: selectedFinancialYear,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Viewing FY'),
          items: [
            for (final year in years)
              DropdownMenuItem(value: year, child: Text(year)),
          ],
          onChanged: financialYearChanged == null
              ? null
              : (value) {
                  if (value != null) financialYearChanged!(value);
                },
        ),
      );
      final statusFilter = SizedBox(
        width: 160,
        child: DropdownButtonFormField<DocumentTransactionStatus?>(
          key: const Key('transaction-status-filter'),
          initialValue: status,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            const DropdownMenuItem(value: null, child: Text('All statuses')),
            for (final value in DocumentTransactionStatus.values)
              DropdownMenuItem(value: value, child: Text(value.label)),
          ],
          onChanged: statusChanged,
        ),
      );
      final eligibility = Semantics(
        label: '$eligibleCount eligible Bills for Sales Register export',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.xxs),
          child: Text(
            exportLoading
                ? exportGenerating
                      ? 'Rebuilding full register…'
                      : 'Checking Bills…'
                : '$eligibleCount export eligible',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
      final exportAction = SpeedyButton.secondary(
        key: const Key('export-sales-register'),
        label: exportGenerating
            ? 'Generating…'
            : exportLoading
            ? 'Checking…'
            : 'Export Sales Register',
        icon: Icons.download_outlined,
        onPressed: onExport,
      );
      final refreshAction = IconButton(
        key: const Key('refresh-transactions'),
        tooltip: 'Refresh Transactions',
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh),
      );
      if (constraints.maxWidth >= 1040) {
        return Row(
          children: [
            Expanded(child: search),
            const SizedBox(width: SpeedySpacing.xs),
            financialYear,
            const SizedBox(width: SpeedySpacing.xs),
            statusFilter,
            const SizedBox(width: SpeedySpacing.xs),
            eligibility,
            const SizedBox(width: SpeedySpacing.xs),
            exportAction,
            const SizedBox(width: SpeedySpacing.xxs),
            refreshAction,
          ],
        );
      }
      return Wrap(
        spacing: SpeedySpacing.xs,
        runSpacing: SpeedySpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(width: searchWidth, child: search),
          financialYear,
          statusFilter,
          eligibility,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              exportAction,
              const SizedBox(width: SpeedySpacing.xxs),
              refreshAction,
            ],
          ),
        ],
      );
    },
  );
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({required this.transactions, required this.onOpen});

  final List<DocumentTransaction> transactions;
  final ValueChanged<DocumentTransaction> onOpen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _TransactionListHeader(),
      Expanded(
        child: ListView.builder(
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            final bill = transaction.bill;
            return TransactionRow(
              key: ValueKey('transaction-${transaction.sourceId}'),
              data: TransactionRowData(
                partyName: transaction.partyName,
                challanNumber: '${transaction.documentNumber}',
                billNumber: bill == null ? null : '${bill.documentNumber}',
                date: transaction.displayDate.toLocal(),
                status: transaction.status,
                totalTaka: transaction.totalTaka,
                totalMetres: transaction.totalMetres,
                rate: bill?.rate?.formatted,
                finalAmount: bill?.calculation == null
                    ? null
                    : formatIndianPaise(bill!.calculation!.finalAmountPaise),
              ),
              onTap: () => onOpen(transaction),
            );
          },
        ),
      ),
    ],
  );
}

class _TransactionListHeader extends StatelessWidget {
  const _TransactionListHeader();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: constraints.maxWidth < 900
          ? Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'TRANSACTIONS',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            )
          : Row(
              children: [
                SizedBox(
                  width: 116,
                  child: Text(
                    'DOCUMENT',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: SpeedySpacing.md),
                Expanded(
                  flex: 3,
                  child: Text(
                    'PARTY',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: SpeedySpacing.md),
                _TransactionHeaderCell(label: 'DATE', width: 100),
                _TransactionHeaderCell(label: 'TAKA', width: 64, numeric: true),
                _TransactionHeaderCell(
                  label: 'METRES',
                  width: 80,
                  numeric: true,
                ),
                _TransactionHeaderCell(label: 'RATE', width: 84, numeric: true),
                _TransactionHeaderCell(
                  label: 'AMOUNT',
                  width: 108,
                  numeric: true,
                ),
                const SizedBox(width: SpeedySpacing.sm),
                _TransactionHeaderCell(label: 'STATUS', width: 184),
                const SizedBox(width: 20),
              ],
            ),
    ),
  );
}

class _TransactionHeaderCell extends StatelessWidget {
  const _TransactionHeaderCell({
    required this.label,
    required this.width,
    this.numeric = false,
  });

  final String label;
  final double width;
  final bool numeric;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Text(
      label,
      textAlign: numeric ? TextAlign.right : TextAlign.left,
      style: Theme.of(context).textTheme.labelSmall,
    ),
  );
}

String _currentIndianFinancialYear(DateTime now) {
  final start = now.month >= DateTime.april ? now.year : now.year - 1;
  final end = ((start + 1) % 100).toString().padLeft(2, '0');
  return '$start-$end';
}
