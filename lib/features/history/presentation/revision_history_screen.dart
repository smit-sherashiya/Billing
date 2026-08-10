import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../bills/domain/bill.dart';
import '../../bills/domain/bill_calculator.dart';
import '../../challans/domain/challan.dart';
import '../../transactions/domain/document_transaction.dart';

enum RevisionDocumentType { challan, bill }

class TransactionRevisionHistoryScreen extends ConsumerWidget {
  const TransactionRevisionHistoryScreen({required this.challanId, super.key});

  final int challanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DesktopShell(
      selectedIndex: 3,
      title: 'Revision History',
      child: FutureBuilder<_TransactionVersions?>(
        future: _load(ref),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading revision history…',
            );
          }
          if (snapshot.hasError) {
            return SpeedyErrorState(
              title: 'Revision history could not be loaded',
              message: '${snapshot.error}',
              actionLabel: null,
            );
          }
          final versions = snapshot.data;
          if (versions == null) {
            return const SpeedyErrorState(
              title: 'Transaction unavailable',
              message: 'The requested transaction could not be found.',
              actionLabel: null,
            );
          }
          return _content(context, versions);
        },
      ),
    );
  }

  Future<_TransactionVersions?> _load(WidgetRef ref) async {
    final transaction = await ref
        .read(documentTransactionRepositoryProvider)
        .getByChallanId(challanId);
    if (transaction == null) return null;
    final challanVersions = await ref
        .read(challanRepositoryProvider)
        .listRevisions(challanId);
    final bill = transaction.bill;
    final billVersions = bill == null
        ? const <BillRevision>[]
        : await ref.read(billRepositoryProvider).listRevisions(bill.id);
    return _TransactionVersions(
      transaction: transaction,
      challanVersions: challanVersions,
      billVersions: billVersions,
    );
  }

  Widget _content(BuildContext context, _TransactionVersions versions) {
    final transaction = versions.transaction;
    return DesktopBreadcrumbOverride(
      segments: ['History', 'Document ${transaction.documentNumber}'],
      child: SingleChildScrollView(
        child: SpeedyResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpeedyPageHeader(
                title:
                    'Revision History · Document '
                    '${transaction.documentNumber}',
                subtitle:
                    'FY ${transaction.financialYear} · '
                    '${transaction.partyName}',
                actions: [
                  SpeedyStatusChip(
                    label: transaction.status.label,
                    kind: _transactionStatusKind(transaction.status),
                  ),
                ],
              ),
              const SizedBox(height: SpeedySpacing.md),
              const SpeedyInlineFeedback(
                title: 'Read-only revision record',
                message:
                    'The current version appears first. Select a version to '
                    'inspect its saved snapshot.',
                tone: SpeedyFeedbackTone.info,
              ),
              const SizedBox(height: SpeedySpacing.lg),
              _versionSection(
                context,
                title: 'Challan versions',
                documentType: RevisionDocumentType.challan,
                documentId: transaction.challan.id,
                currentRevision: transaction.challan.currentRevision,
                versions: versions.challanVersions
                    .map(_VersionEntry.fromChallan)
                    .toList(),
              ),
              const SizedBox(height: SpeedySpacing.md),
              if (transaction.bill case final bill?)
                _versionSection(
                  context,
                  title: 'Bill versions',
                  documentType: RevisionDocumentType.bill,
                  documentId: bill.id,
                  currentRevision: bill.currentRevision,
                  versions: versions.billVersions
                      .map(_VersionEntry.fromBill)
                      .toList(),
                )
              else
                const SpeedySection(
                  title: 'Bill versions',
                  child: Text('No Bill has been created for this Challan.'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _versionSection(
    BuildContext context, {
    required String title,
    required RevisionDocumentType documentType,
    required int documentId,
    required int currentRevision,
    required List<_VersionEntry> versions,
  }) {
    versions.sort((a, b) => b.revisionNumber.compareTo(a.revisionNumber));
    return SpeedySection(
      title: title,
      subtitle:
          '${versions.length} saved version${versions.length == 1 ? '' : 's'}',
      child: versions.isEmpty
          ? const Text('No saved versions are available.')
          : _RevisionVersionList(
              documentType: documentType,
              currentRevision: currentRevision,
              versions: versions,
              onOpen: (version) => context.push(
                '/history/${documentType.name}s/$documentId/revisions/'
                '${version.revisionNumber}',
              ),
            ),
    );
  }
}

class _RevisionVersionList extends StatefulWidget {
  const _RevisionVersionList({
    required this.documentType,
    required this.currentRevision,
    required this.versions,
    required this.onOpen,
  });

  final RevisionDocumentType documentType;
  final int currentRevision;
  final List<_VersionEntry> versions;
  final ValueChanged<_VersionEntry> onOpen;

  @override
  State<_RevisionVersionList> createState() => _RevisionVersionListState();
}

class _RevisionVersionListState extends State<_RevisionVersionList> {
  static const _initialVisibleCount = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final visible = _expanded
        ? widget.versions
        : widget.versions.take(_initialVisibleCount).toList();
    return Column(
      children: [
        for (var index = 0; index < visible.length; index++) ...[
          if (index > 0) const Divider(height: 1),
          _RevisionRow(
            key: Key(
              '${widget.documentType.name}-revision-'
              '${visible[index].revisionNumber}',
            ),
            version: visible[index],
            current: visible[index].revisionNumber == widget.currentRevision,
            onTap: () => widget.onOpen(visible[index]),
          ),
        ],
        if (widget.versions.length > _initialVisibleCount) ...[
          const Divider(height: 1),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(
                _expanded ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              label: Text(
                _expanded
                    ? 'Show recent versions'
                    : 'View all ${widget.versions.length} versions',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class RevisionSnapshotScreen extends ConsumerWidget {
  const RevisionSnapshotScreen({
    required this.documentType,
    required this.documentId,
    required this.revisionNumber,
    super.key,
  });

  final RevisionDocumentType documentType;
  final int documentId;
  final int revisionNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DesktopShell(
      selectedIndex: 3,
      title: 'Revision Snapshot',
      child: FutureBuilder<_SnapshotVersion?>(
        future: _load(ref),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(message: 'Loading saved snapshot…');
          }
          if (snapshot.hasError) {
            return SpeedyErrorState(
              title: 'Snapshot could not be loaded',
              message: '${snapshot.error}',
              actionLabel: null,
            );
          }
          final version = snapshot.data;
          if (version == null) {
            return const SpeedyErrorState(
              title: 'Revision unavailable',
              message: 'The requested saved revision could not be found.',
              actionLabel: null,
            );
          }
          return _SnapshotContent(
            documentType: documentType,
            documentId: documentId,
            version: version,
          );
        },
      ),
    );
  }

  Future<_SnapshotVersion?> _load(WidgetRef ref) async {
    if (documentType == RevisionDocumentType.challan) {
      final current = await ref
          .read(challanRepositoryProvider)
          .getById(documentId);
      if (current == null) return null;
      final revisions = await ref
          .read(challanRepositoryProvider)
          .listRevisions(documentId);
      final selected = revisions
          .where((value) => value.revisionNumber == revisionNumber)
          .firstOrNull;
      return selected == null
          ? null
          : _SnapshotVersion(
              revision: _VersionEntry.fromChallan(selected),
              currentRevision: current.currentRevision,
            );
    }
    final current = await ref.read(billRepositoryProvider).getById(documentId);
    if (current == null) return null;
    final revisions = await ref
        .read(billRepositoryProvider)
        .listRevisions(documentId);
    final selected = revisions
        .where((value) => value.revisionNumber == revisionNumber)
        .firstOrNull;
    return selected == null
        ? null
        : _SnapshotVersion(
            revision: _VersionEntry.fromBill(selected),
            currentRevision: current.currentRevision,
          );
  }
}

class _SnapshotContent extends StatelessWidget {
  const _SnapshotContent({
    required this.documentType,
    required this.documentId,
    required this.version,
  });

  final RevisionDocumentType documentType;
  final int documentId;
  final _SnapshotVersion version;

  bool get _isCurrent =>
      version.revision.revisionNumber == version.currentRevision;

  @override
  Widget build(BuildContext context) {
    final data = _SnapshotData.tryParse(version.revision.snapshotJson);
    final label = documentType == RevisionDocumentType.challan
        ? 'Challan'
        : 'Bill';
    if (data == null) {
      return const SingleChildScrollView(
        child: SpeedyResponsiveContainer(
          child: SpeedyErrorState(
            title: 'Snapshot could not be read',
            message:
                'This saved revision contains malformed or unsupported data. '
                'No data was changed.',
            actionLabel: null,
          ),
        ),
      );
    }
    final documentNumber = data.integer('documentNumber')?.toString() ?? '—';
    return DesktopBreadcrumbOverride(
      segments: [
        'History',
        '$label $documentNumber',
        'Revision ${version.revision.revisionNumber}',
      ],
      child: Semantics(
        readOnly: true,
        label: 'Read-only $label revision ${version.revision.revisionNumber}',
        child: SingleChildScrollView(
          child: SpeedyResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title:
                      '$label $documentNumber · Revision '
                      '${version.revision.revisionNumber}',
                  subtitle:
                      'Saved ${_dateTime(version.revision.createdAt)} · '
                      '${_eventLabel(version.revision.eventType)}',
                  actions: [
                    SpeedyStatusChip(
                      label: _isCurrent ? 'CURRENT' : 'OLD VERSION',
                      kind: _isCurrent
                          ? SpeedyStatusKind.success
                          : SpeedyStatusKind.warning,
                    ),
                    if (!_isCurrent)
                      OutlinedButton.icon(
                        onPressed: () => context.pushReplacement(
                          '/history/${documentType.name}s/$documentId/revisions/'
                          '${version.currentRevision}',
                        ),
                        icon: const Icon(Icons.update_outlined),
                        label: const Text('Open Current Version'),
                      ),
                  ],
                ),
                if (!_isCurrent) ...[
                  const SizedBox(height: SpeedySpacing.md),
                  const SpeedyInlineFeedback(
                    key: Key('old-version-notice'),
                    title: 'You are viewing an old version.',
                    message:
                        'A newer saved revision exists. This historical '
                        'snapshot is read-only.',
                    tone: SpeedyFeedbackTone.warning,
                  ),
                ],
                const SizedBox(height: SpeedySpacing.lg),
                _metadata(context, data),
                const SizedBox(height: SpeedySpacing.md),
                _identity(context, data),
                const SizedBox(height: SpeedySpacing.md),
                if (documentType == RevisionDocumentType.challan)
                  ..._challanSections(context, data)
                else
                  ..._billSections(context, data),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metadata(BuildContext context, _SnapshotData data) {
    return SpeedySection(
      title: 'Version metadata',
      child: _fieldGrid(context, [
        ('Version', _isCurrent ? 'CURRENT' : 'OLD VERSION'),
        ('Revision', '${version.revision.revisionNumber}'),
        ('Saved at', _dateTime(version.revision.createdAt)),
        ('Action', _eventLabel(version.revision.eventType)),
        ('Status', _statusLabel(data.text('status'))),
        ('Financial Year', _text(data.text('financialYear'))),
      ]),
    );
  }

  Widget _identity(BuildContext context, _SnapshotData data) {
    final party = data.map('party');
    final quality = data.map('quality');
    return SpeedySection(
      title: 'Saved identity',
      subtitle: 'Values are read directly from this revision snapshot.',
      child: _fieldGrid(context, [
        ('Party', _text(party['partyName'])),
        (
          'Broker',
          _text(data.value('brokerName'), empty: 'Direct / No Broker'),
        ),
        ('Quality', _text(quality['qualityName'])),
        ('GSTIN', _text(party['gstin'])),
      ]),
    );
  }

  List<Widget> _challanSections(BuildContext context, _SnapshotData data) {
    final entries = data.list('takaEntries');
    final metres = entries.fold<int>(
      0,
      (total, value) =>
          total + (_integer(_asMap(value)['metresHundredths']) ?? 0),
    );
    return [
      SpeedySection(
        title: 'Challan details',
        child: _fieldGrid(context, [
          ('Challan Date', _snapshotDate(data.text('challanDate'))),
          ('Total Taka', '${entries.length}'),
          ('Total Metres', _hundredths(metres)),
          ('Remark', _text(data.value('remarks'))),
          ('Declaration', _text(data.value('declaration'))),
          ('Cancellation reason', _text(data.value('cancellationReason'))),
        ]),
      ),
      const SizedBox(height: SpeedySpacing.md),
      SpeedySection(
        title: 'Taka snapshot',
        subtitle:
            '${entries.length} saved row${entries.length == 1 ? '' : 's'}',
        child: entries.isEmpty
            ? const Text('No Taka rows were saved in this revision.')
            : Column(
                children: [
                  const _TakaSnapshotRow.header(),
                  const Divider(height: 1),
                  for (final entry in entries)
                    _TakaSnapshotRow(data: _asMap(entry)),
                ],
              ),
      ),
    ];
  }

  List<Widget> _billSections(BuildContext context, _SnapshotData data) {
    final calculationFields = <(String, String)>[
      ('Taxable Amount', _money(data.integer('taxableAmountPaise'))),
      ('CGST 2.5%', _money(data.integer('cgstPaise'))),
      ('SGST 2.5%', _money(data.integer('sgstPaise'))),
      ('Final Bill Amount', _money(data.integer('finalAmountPaise'))),
    ];
    return [
      SpeedySection(
        title: 'Bill details',
        child: _fieldGrid(context, [
          ('Challan Date', _snapshotDate(data.text('challanDate'))),
          ('Bill Date', _snapshotDate(data.text('billDate'))),
          ('Supply Date', _snapshotDate(data.text('supplyDate'))),
          ('Due Days', _text(data.value('dueDays'))),
          ('Due Date', _snapshotDate(data.text('dueDate'))),
          ('Total Taka', _text(data.value('totalTaka'))),
          ('Total Metres', _hundredths(data.integer('totalMetresHundredths'))),
          ('Rate', _money(data.integer('ratePaisePerMetre'))),
          ('Bill Remark', _text(data.value('remark'))),
          ('Cancellation reason', _text(data.value('cancellationReason'))),
        ]),
      ),
      const SizedBox(height: SpeedySpacing.md),
      SpeedySection(
        title: 'Saved calculation',
        subtitle: 'Exact values stored in this Bill revision snapshot.',
        child: _fieldGrid(context, calculationFields),
      ),
    ];
  }

  Widget _fieldGrid(BuildContext context, List<(String, String)> values) {
    return LayoutBuilder(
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
                child: _SnapshotValue(label: value.$1, value: value.$2),
              ),
          ],
        );
      },
    );
  }
}

class _RevisionRow extends StatelessWidget {
  const _RevisionRow({
    required this.version,
    required this.current,
    required this.onTap,
    super.key,
  });

  final _VersionEntry version;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final snapshot = _SnapshotData.tryParse(version.snapshotJson);
    return InkWell(
      onTap: onTap,
      mouseCursor: SystemMouseCursors.click,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SpeedySpacing.sm),
        child: Row(
          children: [
            Icon(
              current ? Icons.check_circle_outline : Icons.history_outlined,
              size: 20,
            ),
            const SizedBox(width: SpeedySpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revision ${version.revisionNumber} · '
                    '${_eventLabel(version.eventType)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: SpeedyTypography.semiBold,
                    ),
                  ),
                  const SizedBox(height: SpeedySpacing.xxs),
                  Text(
                    '${_dateTime(version.createdAt)} · '
                    '${_statusLabel(snapshot?.text('status'))}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SpeedyStatusChip(
              label: current ? 'CURRENT' : 'OLD VERSION',
              kind: current
                  ? SpeedyStatusKind.success
                  : SpeedyStatusKind.warning,
            ),
            const SizedBox(width: SpeedySpacing.xs),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SnapshotValue extends StatelessWidget {
  const _SnapshotValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SpeedySpacing.sm),
        child: Column(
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
        ),
      ),
    );
  }
}

class _TakaSnapshotRow extends StatelessWidget {
  const _TakaSnapshotRow({required this.data}) : header = false;
  const _TakaSnapshotRow.header() : data = const {}, header = true;

  final Map<String, dynamic> data;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontWeight: header ? SpeedyTypography.semiBold : null,
      color: header ? Theme.of(context).colorScheme.onSurfaceVariant : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SpeedySpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            child: Text(
              header ? 'Row' : _text(data['serialNumber']),
              style: style,
            ),
          ),
          Expanded(
            child: Text(
              header ? 'Taka No.' : _text(data['takaNumber']),
              style: style,
            ),
          ),
          SizedBox(
            width: 110,
            child: Text(
              header
                  ? 'Metres'
                  : _hundredths(_integer(data['metresHundredths'])),
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionEntry {
  const _VersionEntry({
    required this.revisionNumber,
    required this.eventType,
    required this.snapshotJson,
    required this.createdAt,
  });

  factory _VersionEntry.fromChallan(ChallanRevision value) => _VersionEntry(
    revisionNumber: value.revisionNumber,
    eventType: value.eventType,
    snapshotJson: value.snapshotJson,
    createdAt: value.createdAt,
  );

  factory _VersionEntry.fromBill(BillRevision value) => _VersionEntry(
    revisionNumber: value.revisionNumber,
    eventType: value.eventType,
    snapshotJson: value.snapshotJson,
    createdAt: value.createdAt,
  );

  final int revisionNumber;
  final String eventType;
  final String snapshotJson;
  final DateTime createdAt;
}

class _SnapshotVersion {
  const _SnapshotVersion({
    required this.revision,
    required this.currentRevision,
  });

  final _VersionEntry revision;
  final int currentRevision;
}

class _TransactionVersions {
  const _TransactionVersions({
    required this.transaction,
    required this.challanVersions,
    required this.billVersions,
  });

  final DocumentTransaction transaction;
  final List<ChallanRevision> challanVersions;
  final List<BillRevision> billVersions;
}

class _SnapshotData {
  _SnapshotData._(this.values);

  static _SnapshotData? tryParse(String source) {
    final values = decodeRevisionSnapshot(source);
    return values == null ? null : _SnapshotData._(values);
  }

  final Map<String, dynamic> values;

  Object? value(String key) => values[key];
  String? text(String key) => values[key]?.toString();
  int? integer(String key) => _integer(values[key]);
  Map<String, dynamic> map(String key) => _asMap(values[key]);
  List<dynamic> list(String key) => switch (values[key]) {
    final List<dynamic> value => value,
    _ => const [],
  };
}

Map<String, dynamic>? decodeRevisionSnapshot(String source) {
  try {
    final decoded = jsonDecode(source);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const <String, dynamic>{};

int? _integer(Object? value) => switch (value) {
  final num value => value.toInt(),
  final String value => int.tryParse(value),
  _ => null,
};

String _text(Object? value, {String empty = '—'}) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? empty : text;
}

String _hundredths(int? value) {
  if (value == null) return '—';
  final whole = value ~/ 100;
  final fraction = value.abs() % 100;
  return fraction == 0
      ? '$whole'
      : '$whole.${fraction.toString().padLeft(2, '0')}';
}

String _money(int? value) => value == null ? '—' : 'Rs. ${formatPaise(value)}';

String _snapshotDate(String? value) {
  final parsed = DateTime.tryParse(value ?? '');
  return parsed == null ? '—' : DateFormat('dd MMM yyyy').format(parsed);
}

String _dateTime(DateTime value) =>
    DateFormat('dd MMM yyyy, hh:mm a').format(value.toLocal());

String _eventLabel(String value) => value
    .split('_')
    .where((part) => part.isNotEmpty)
    .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
    .join(' ');

String _statusLabel(String? value) => switch (value) {
  'bill_pending' => 'Bill Pending',
  'draft' => 'Draft',
  'finalised' => 'Finalised',
  'billed' => 'Billed',
  'cancelled' => 'Cancelled',
  null || '' => '—',
  _ => _eventLabel(value),
};

SpeedyStatusKind _transactionStatusKind(DocumentTransactionStatus status) =>
    switch (status) {
      DocumentTransactionStatus.billed => SpeedyStatusKind.success,
      DocumentTransactionStatus.cancelled => SpeedyStatusKind.error,
      DocumentTransactionStatus.billDraft => SpeedyStatusKind.info,
      DocumentTransactionStatus.billPending => SpeedyStatusKind.warning,
    };
