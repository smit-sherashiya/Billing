import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../transactions/domain/document_transaction.dart';
import 'history_row.dart';

final _historySessionStateProvider = Provider((ref) => _HistorySessionState());

class _HistorySessionState {
  String query = '';
  String? financialYear;
  DocumentTransactionStatus? status;
  List<String>? years;
  List<DocumentTransaction>? records;
  String? recordsKey;
}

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
  late final _HistorySessionState _session;

  bool get _hasFilters =>
      _search.text.trim().isNotEmpty ||
      _financialYear != null ||
      _status != null;

  @override
  void initState() {
    super.initState();
    _session = ref.read(_historySessionStateProvider);
    final initialQuery = widget.initialQuery.isNotEmpty
        ? widget.initialQuery
        : _session.query;
    _search = TextEditingController(text: initialQuery);
    _financialYear = widget.initialFinancialYear ?? _session.financialYear;
    _status = widget.initialStatus ?? _session.status;
    _session
      ..query = initialQuery
      ..financialYear = _financialYear
      ..status = _status;
    _years = _session.years == null
        ? ref
              .read(documentTransactionRepositoryProvider)
              .listFinancialYears()
              .then((years) {
                _session.years = years;
                return years;
              })
        : Future.value(_session.years!);
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _reload({bool force = false}) {
    final key =
        '${_search.text.trim()}|${_financialYear ?? ''}|'
        '${_status?.name ?? ''}';
    if (!force && _session.recordsKey == key && _session.records != null) {
      _records = Future.value(_session.records);
      return;
    }
    _records = ref
        .read(documentTransactionRepositoryProvider)
        .listHistory(
          query: _search.text,
          financialYear: _financialYear,
          status: _status,
        )
        .then((records) {
          _session
            ..recordsKey = key
            ..records = records;
          return records;
        });
  }

  void _scheduleReload() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        _session.query = _search.text;
        setState(() => _reload(force: true));
      }
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    setState(() {
      _search.clear();
      _financialYear = null;
      _status = null;
      _session
        ..query = ''
        ..financialYear = null
        ..status = null;
      _reload(force: true);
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
                _session.financialYear = value;
                _reload(force: true);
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
              _session.status = value;
              _reload(force: true);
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
          child: SurfacePanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const _HistoryListHeader(),
                Expanded(
                  child: ListView.builder(
                    key: const PageStorageKey('history-list-scroll'),
                    itemCount: records.length,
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
                        onTap: () => context.push(
                          '/history/transactions/${transaction.sourceId}',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HistoryListHeader extends StatelessWidget {
  const _HistoryListHeader();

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
                'DOCUMENT HISTORY',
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
                  child: Text(
                    'PARTY',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: SpeedySpacing.md),
                SizedBox(
                  width: 82,
                  child: Text(
                    'FY',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SizedBox(
                  width: 104,
                  child: Text(
                    'DATE',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SizedBox(
                  width: 112,
                  child: Text(
                    'DOCUMENTS',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SizedBox(
                  width: 210,
                  child: Text(
                    'STATUS',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
    ),
  );
}
