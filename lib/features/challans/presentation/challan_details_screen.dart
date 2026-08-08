import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/challan.dart';
import 'challan_summary.dart';

class ChallanDetailsScreen extends ConsumerStatefulWidget {
  const ChallanDetailsScreen({required this.challanId, super.key});

  final int challanId;

  @override
  ConsumerState<ChallanDetailsScreen> createState() =>
      _ChallanDetailsScreenState();
}

class _ChallanDetailsScreenState extends ConsumerState<ChallanDetailsScreen> {
  late Future<Challan?> _challan;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _challan = ref.read(challanRepositoryProvider).getById(widget.challanId);
  }

  Future<void> _regenerate() async {
    setState(() => _working = true);
    final outcome = await ref
        .read(challanApplicationServiceProvider)
        .regeneratePdf(widget.challanId);
    if (!mounted) return;
    setState(() {
      _working = false;
      _reload();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outcome.pdfGenerated
              ? 'Challan PDF regenerated.'
              : 'PDF generation failed. The saved Challan was not changed.',
        ),
      ),
    );
  }

  Future<void> _print(Challan challan) async {
    var current = challan;
    if (current.currentPdfPath == null ||
        !await File(current.currentPdfPath!).exists()) {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .regeneratePdf(current.id);
      if (!outcome.pdfGenerated) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF regeneration failed.')),
          );
        }
        return;
      }
      current = outcome.challan;
    }
    await ref
        .read(challanPrintServiceProvider)
        .printPdf(current, current.currentPdfPath!);
  }

  Future<void> _cancel(Challan challan) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel Challan ${challan.documentNumber}?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'The record, number, snapshots, revisions and PDF history will '
              'be preserved. This number will never be reused.',
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reason,
              maxLength: 180,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Cancellation reason (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Challan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Challan'),
          ),
        ],
      ),
    );
    final value = reason.text;
    reason.dispose();
    if (confirmed != true) return;
    await ref
        .read(challanApplicationServiceProvider)
        .cancel(challan.id, reason: value);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: null,
      title: 'Challan Details',
      child: FutureBuilder<Challan?>(
        future: _challan,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading Challan details\u2026',
            );
          }
          final challan = snapshot.data;
          if (challan == null) {
            return const SpeedyErrorState(
              title: 'Challan unavailable',
              message: 'The requested Challan could not be found.',
              actionLabel: null,
            );
          }
          return _content(context, challan);
        },
      ),
    );
  }

  Widget _content(BuildContext context, Challan challan) {
    final hasCurrentPdf = challan.currentPdfPath != null;
    return SingleChildScrollView(
      child: SpeedyResponsiveContainer(
        maxWidth: SpeedyLayout.contentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpeedyPageHeader(
              title: 'Challan ${challan.documentNumber}',
              subtitle: challan.party.partyName,
              actions: [_statusChip(challan)],
            ),
            const SizedBox(height: SpeedySpacing.md),
            Wrap(
              spacing: SpeedySpacing.xs,
              runSpacing: SpeedySpacing.xs,
              children: [
                FilledButton.icon(
                  onPressed: challan.canEdit && !_working
                      ? () => context.go('/challans/${challan.id}/edit')
                      : null,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                OutlinedButton.icon(
                  onPressed:
                      challan.status != ChallanStatus.cancelled &&
                          hasCurrentPdf &&
                          !_working
                      ? () => context.go('/challans/${challan.id}/bill')
                      : null,
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Create / Open Bill'),
                ),
                OutlinedButton.icon(
                  onPressed: _working || !hasCurrentPdf
                      ? null
                      : () => _print(challan),
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Print'),
                ),
                OutlinedButton.icon(
                  onPressed: _working ? null : _regenerate,
                  icon: const Icon(Icons.refresh),
                  label: Text(hasCurrentPdf ? 'Regenerate PDF' : 'Retry PDF'),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed:
                      challan.status == ChallanStatus.billPending && !_working
                      ? () => _cancel(challan)
                      : null,
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel'),
                ),
              ],
            ),
            if (!hasCurrentPdf) ...[
              const SizedBox(height: SpeedySpacing.md),
              const SpeedyInlineFeedback(
                title: 'PDF unavailable for the current revision.',
                message:
                    'Printing and Bill generation stay disabled until Retry PDF succeeds.',
                tone: SpeedyFeedbackTone.error,
              ),
            ],
            const SizedBox(height: SpeedySpacing.lg),
            ChallanSummary(challan: challan),
            const SizedBox(height: SpeedySpacing.lg),
            SpeedySection(
              title: 'Taka Entries',
              subtitle:
                  '${challan.totalTaka} taka \u00b7 ${challan.totalMetresFormatted} metres',
              child: _takaTable(context, challan),
            ),
            const SizedBox(height: SpeedySpacing.lg),
            SpeedySection(
              title: 'Revision and Audit Timeline',
              subtitle: 'Saved document events for this Challan.',
              child: FutureBuilder<List<ChallanRevision>>(
                future: ref
                    .read(challanRepositoryProvider)
                    .listRevisions(challan.id),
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
                      for (
                        var index = 0;
                        index < revisions.length;
                        index++
                      ) ...[
                        if (index > 0) const Divider(height: 1),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history),
                          title: Text(
                            'Revision ${revisions[index].revisionNumber} \u00b7 '
                            '${_eventLabel(revisions[index].eventType)}',
                          ),
                          subtitle: Text(
                            DateFormat(
                              'dd MMM yyyy, HH:mm',
                            ).format(revisions[index].createdAt.toLocal()),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(Challan challan) => switch (challan.status) {
    ChallanStatus.billPending => const SpeedyStatusChip(
      label: 'Bill Pending',
      kind: SpeedyStatusKind.warning,
    ),
    ChallanStatus.billed => const SpeedyStatusChip(
      label: 'Billed',
      kind: SpeedyStatusKind.success,
    ),
    ChallanStatus.cancelled => const SpeedyStatusChip(
      label: 'Cancelled',
      kind: SpeedyStatusKind.error,
    ),
  };

  Widget _takaTable(BuildContext context, Challan challan) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: constraints.maxWidth < 520 ? 520 : constraints.maxWidth,
          child: Table(
            columnWidths: const {
              0: FixedColumnWidth(64),
              1: FlexColumnWidth(),
              2: FixedColumnWidth(180),
            },
            border: TableBorder.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            children: [
              _tableRow(context, 'Row', 'Taka No.', 'Metres', header: true),
              for (final entry in challan.takaEntries)
                _tableRow(
                  context,
                  '${entry.serialNumber}',
                  entry.takaNumber,
                  entry.metres.formatted,
                ),
            ],
          ),
        ),
      ),
    );
  }

  TableRow _tableRow(
    BuildContext context,
    String serial,
    String taka,
    String metres, {
    bool header = false,
  }) {
    final style = header
        ? Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    Widget cell(String value, {TextAlign? align}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(value, style: style, textAlign: align),
    );
    return TableRow(
      decoration: header
          ? BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
            )
          : null,
      children: [
        cell(serial),
        cell(taka),
        cell(metres, align: TextAlign.right),
      ],
    );
  }

  String _eventLabel(String event) => switch (event) {
    'created' => 'Created',
    'edited' => 'Edited',
    'cancelled' => 'Cancelled',
    _ => event,
  };
}
