import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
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
            return const Center(child: CircularProgressIndicator());
          }
          final challan = snapshot.data;
          if (challan == null) {
            return const Center(
              child: Text('Challan details are unavailable.'),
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
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!hasCurrentPdf) ...[
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.error_outline),
                    title: Text('PDF unavailable for the current revision.'),
                    subtitle: Text(
                      'Printing and Bill generation stay disabled until Retry PDF succeeds.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed:
                        challan.status != ChallanStatus.cancelled &&
                            hasCurrentPdf &&
                            !_working
                        ? () => context.go('/challans/${challan.id}/bill')
                        : null,
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Create / Open Bill'),
                  ),
                  FilledButton.icon(
                    onPressed: challan.canEdit && !_working
                        ? () => context.go('/challans/${challan.id}/edit')
                        : null,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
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
                  OutlinedButton.icon(
                    onPressed:
                        challan.status == ChallanStatus.billPending && !_working
                        ? () => _cancel(challan)
                        : null,
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ChallanSummary(challan: challan),
              const SizedBox(height: 22),
              Text(
                'Taka Entries',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              _takaTable(context, challan),
              const SizedBox(height: 24),
              Text(
                'Revision and Audit Timeline',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<ChallanRevision>>(
                future: ref
                    .read(challanRepositoryProvider)
                    .listRevisions(challan.id),
                builder: (context, snapshot) {
                  final revisions = snapshot.data ?? const [];
                  if (revisions.isEmpty) {
                    return const Text('No revision history is available.');
                  }
                  return Column(
                    children: [
                      for (final revision in revisions)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history),
                          title: Text(
                            'Revision ${revision.revisionNumber} - '
                            '${_eventLabel(revision.eventType)}',
                          ),
                          subtitle: Text(
                            DateFormat(
                              'dd MMM yyyy, HH:mm',
                            ).format(revision.createdAt.toLocal()),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _takaTable(BuildContext context, Challan challan) {
    return Table(
      columnWidths: const {
        0: FixedColumnWidth(58),
        1: FlexColumnWidth(),
        2: FixedColumnWidth(180),
      },
      border: TableBorder.all(color: const Color(0xFFE1E5EE)),
      children: [
        _tableRow(context, 'Sr.', 'Taka No.', 'Metres', header: true),
        for (final entry in challan.takaEntries)
          _tableRow(
            context,
            '${entry.serialNumber}',
            entry.takaNumber,
            entry.metres.formatted,
          ),
      ],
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
    Widget cell(String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(value, style: style),
    );
    return TableRow(children: [cell(serial), cell(taka), cell(metres)]);
  }

  String _eventLabel(String event) => switch (event) {
    'created' => 'Created',
    'edited' => 'Edited',
    'cancelled' => 'Cancelled',
    _ => event,
  };
}
