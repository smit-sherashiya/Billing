import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../transactions/domain/document_transaction.dart';
import 'history_row.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({
    super.key,
    this.initialQuery = '',
    this.initialFinancialYear,
    this.initialStatus,
  });

  final String initialQuery;
  final String? initialFinancialYear;
  final DocumentTransactionStatus? initialStatus;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late final TextEditingController _search;
  Timer? _debounce;
  late String? _financialYear;
  late DocumentTransactionStatus? _status;
  late Future<List<DocumentTransaction>> _records;
  late Future<List<String>> _years;

  bool get _hasFilters =>
      _search.text.trim().isNotEmpty ||
      _financialYear != null ||
      _status != null;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery);
    _financialYear = widget.initialFinancialYear;
    _status = widget.initialStatus;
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

  void _clearFilters() {
    _debounce?.cancel();
    setState(() {
      _search.clear();
      _financialYear = null;
      _status = null;
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 3,
      title: 'History',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpeedyResponsiveContainer(
            padding: EdgeInsets.fromLTRB(
              SpeedyLayout.pageGutterFor(MediaQuery.sizeOf(context).width),
              SpeedySpacing.lg,
              SpeedyLayout.pageGutterFor(MediaQuery.sizeOf(context).width),
              SpeedySpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpeedyPageHeader(
                  title: 'Document History',
                  subtitle:
                      'Review current transactions and their saved revisions '
                      'across financial years.',
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(child: _toolbar()),
              ],
            ),
          ),
          Expanded(child: _results()),
        ],
      ),
    );
  }

  Widget _toolbar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final search = SizedBox(
          width: constraints.maxWidth < SpeedyLayout.compactBreakpoint
              ? constraints.maxWidth
              : 360,
          child: SpeedySearchField(
            key: const Key('history-search-field'),
            controller: _search,
            hintText: 'Search Party or document number',
            semanticLabel: 'Search document history',
            onChanged: (_) => _scheduleReload(),
          ),
        );
        final financialYear = SizedBox(
          width: 190,
          child: FutureBuilder<List<String>>(
            future: _years,
            builder: (context, snapshot) => DropdownButtonFormField<String?>(
              key: const Key('history-fy-filter'),
              isExpanded: true,
              initialValue: _financialYear,
              decoration: const InputDecoration(labelText: 'Financial year'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All years')),
                for (final year in snapshot.data ?? const <String>[])
                  DropdownMenuItem(value: year, child: Text(year)),
              ],
              onChanged: (value) => setState(() {
                _financialYear = value;
                _reload();
              }),
            ),
          ),
        );
        final status = SizedBox(
          width: 190,
          child: DropdownButtonFormField<DocumentTransactionStatus?>(
            key: const Key('history-status-filter'),
            isExpanded: true,
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All statuses')),
              for (final value in DocumentTransactionStatus.values)
                DropdownMenuItem(value: value, child: Text(value.label)),
            ],
            onChanged: (value) => setState(() {
              _status = value;
              _reload();
            }),
          ),
        );
        return Wrap(
          spacing: SpeedySpacing.sm,
          runSpacing: SpeedySpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            search,
            financialYear,
            status,
            if (_hasFilters)
              TextButton.icon(
                key: const Key('history-clear-filters'),
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear filters'),
              ),
          ],
        );
      },
    );
  }

  Widget _results() {
    return FutureBuilder<List<DocumentTransaction>>(
      future: _records,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SpeedyLoadingState(message: 'Loading history…');
        }
        if (snapshot.hasError) {
          return SpeedyErrorState(
            title: 'History could not be loaded',
            message: '${snapshot.error}',
            onAction: () => setState(_reload),
          );
        }
        final records = snapshot.data ?? const [];
        if (records.isEmpty) {
          return SpeedyEmptyState(
            icon: Icons.history_outlined,
            title: _hasFilters
                ? 'No matching history'
                : 'No document history yet',
            message: _hasFilters
                ? 'Try a different Party, document number, FY, or status.'
                : 'Saved Challans and linked Bills will appear here across '
                      'all financial years.',
            actionLabel: _hasFilters ? 'Clear filters' : null,
            onAction: _hasFilters ? _clearFilters : null,
          );
        }
        return SpeedyResponsiveContainer(
          padding: const EdgeInsets.fromLTRB(
            SpeedySpacing.lg,
            0,
            SpeedySpacing.lg,
            SpeedySpacing.lg,
          ),
          child: ListView.separated(
            itemCount: records.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: SpeedySpacing.xs),
            itemBuilder: (context, index) {
              final transaction = records[index];
              return HistoryRow(
                key: Key('history-row-${transaction.sourceId}'),
                data: HistoryRowData(
                  sourceId: transaction.sourceId,
                  partyName: transaction.partyName,
                  documentNumber: transaction.documentNumber,
                  financialYear: transaction.financialYear,
                  documentDate: transaction.displayDate.toLocal(),
                  status: transaction.status,
                  totalTaka: transaction.totalTaka,
                  totalMetres: transaction.totalMetres,
                  hasBill: transaction.hasBill,
                ),
                onTap: () =>
                    context.go('/history/transactions/${transaction.sourceId}'),
              );
            },
          ),
        );
      },
    );
  }
}
