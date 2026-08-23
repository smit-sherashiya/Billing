import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/services/document_pdf_storage_service.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../bills/domain/bill.dart';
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
  late Future<List<ChallanRevision>> _revisions;
  bool _working = false;
  bool _canonicalPdfExists = false;
  bool _linkedBillPdfExists = false;
  Bill? _linkedBill;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _challan = _loadChallan();
    _revisions = ref
        .read(challanRepositoryProvider)
        .listRevisions(widget.challanId);
  }

  Future<Challan?> _loadChallan() async {
    final challan = await ref
        .read(challanRepositoryProvider)
        .getById(widget.challanId);
    if (challan == null) {
      _canonicalPdfExists = false;
      _linkedBillPdfExists = false;
      return null;
    }
    _linkedBill = await ref
        .read(billRepositoryProvider)
        .getByChallanId(challan.id);
    final verification = await _verifyChallanPdf(challan);
    _canonicalPdfExists = verification.isUsable;
    final linkedBill = _linkedBill;
    if (linkedBill == null || linkedBill.isDraft) {
      _linkedBillPdfExists = false;
    } else {
      final linkedVerification = await _verifyBillPdf(linkedBill);
      _linkedBillPdfExists = linkedVerification.isUsable;
    }
    return challan;
  }

  Future<void> _regenerate() async {
    setState(() => _working = true);
    try {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .regeneratePdf(widget.challanId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome.pdfGenerated
                ? 'Challan PDF regenerated.'
                : 'PDF generation failed. The saved Challan was not changed.',
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Challan PDF regeneration failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _reload();
        });
      }
    }
  }

  Future<void> _edit(Challan challan) async {
    await context.push<Object?>('/challans/${challan.id}/edit');
    if (mounted) setState(_reload);
  }

  Future<void> _openLinkedBill(Challan challan) async {
    final linkedBill = _linkedBill;
    if (linkedBill != null) {
      context.pushReplacement('/bills/${linkedBill.id}');
      return;
    }
    await context.push<Object?>('/challans/${challan.id}/bill');
    if (mounted) setState(_reload);
  }

  Future<void> _print(Challan challan) async {
    final verification = await _verifyChallanPdf(challan);
    final path = verification.filePath;
    if (!verification.isUsable || path == null) {
      if (!mounted) return;
      setState(() => _canonicalPdfExists = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PDF unavailable or stale. Regenerate the Challan PDF before printing.',
          ),
        ),
      );
      return;
    }
    await ref.read(challanPrintServiceProvider).printPdf(challan, path);
  }

  Future<void> _openPdf(Challan challan) async {
    final verification = await _verifyChallanPdf(challan);
    final path = verification.filePath;
    if (!verification.isUsable || path == null) {
      if (!mounted) return;
      setState(() => _canonicalPdfExists = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PDF unavailable or stale. Regenerate the Challan PDF.',
          ),
        ),
      );
      return;
    }
    try {
      await ref.read(documentPdfStorageServiceProvider).openPdf(path);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the Challan PDF: $error')),
      );
    }
  }

  Future<void> _openCancelledPdfs(Challan challan) async {
    final linkedBill = _linkedBill;
    final challanVerification = await _verifyChallanPdf(challan);
    final billVerification = linkedBill == null
        ? const PdfIntegrityResult.unavailable(
            PdfIntegrityFailure.missingMetadata,
          )
        : await _verifyBillPdf(linkedBill);
    final challanPath = challanVerification.filePath;
    final billPath = billVerification.filePath;
    if (!challanVerification.isUsable ||
        !billVerification.isUsable ||
        challanPath == null ||
        billPath == null) {
      if (!mounted) return;
      setState(() {
        _canonicalPdfExists = challanVerification.isUsable;
        _linkedBillPdfExists = billVerification.isUsable;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A cancelled PDF is unavailable or stale. Retry both PDFs.',
          ),
        ),
      );
      return;
    }
    try {
      final storage = ref.read(documentPdfStorageServiceProvider);
      await storage.openPdf(challanPath);
      await storage.openPdf(billPath);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the cancelled PDFs: $error')),
      );
    }
  }

  Future<PdfIntegrityResult> _verifyChallanPdf(Challan challan) async {
    final record = await ref
        .read(challanRepositoryProvider)
        .getCurrentPdf(challan.id);
    return ref
        .read(documentPdfStorageServiceProvider)
        .verifyCurrentPdf(
          kind: PdfDocumentKind.challan,
          financialYear: challan.financialYear,
          documentNumber: challan.documentNumber,
          currentRevision: challan.currentRevision,
          storedRevision: record?.revisionNumber,
          storedFilePath: record?.filePath,
          storedContentSha256: record?.contentSha256,
        );
  }

  Future<PdfIntegrityResult> _verifyBillPdf(Bill bill) async {
    final record = await ref
        .read(billRepositoryProvider)
        .getCurrentPdf(bill.id);
    return ref
        .read(documentPdfStorageServiceProvider)
        .verifyCurrentPdf(
          kind: PdfDocumentKind.bill,
          financialYear: bill.financialYear,
          documentNumber: bill.documentNumber,
          currentRevision: bill.currentRevision,
          storedRevision: record?.revisionNumber,
          storedFilePath: record?.filePath,
          storedContentSha256: record?.contentSha256,
        );
  }

  Future<void> _openFolder(Challan challan) async {
    try {
      await ref
          .read(documentPdfStorageServiceProvider)
          .openDocumentFolder(
            kind: PdfDocumentKind.challan,
            financialYear: challan.financialYear,
            documentNumber: challan.documentNumber,
          );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the Challans folder: $error')),
      );
    }
  }

  Future<void> _cancel(Challan challan) async {
    var reason = '';
    final linkedBill = _linkedBill;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Cancel Challan ${challan.documentNumber}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                linkedBill == null
                    ? 'This Challan will remain in History and its document '
                          'number will be preserved. This action cannot be undone.'
                    : 'Bill ${linkedBill.documentNumber} is linked. Both the '
                          'Challan and Bill will be cancelled. Their document '
                          'numbers and history will be preserved. This action '
                          'cannot be undone.',
              ),
              const SizedBox(height: SpeedySpacing.md),
              TextField(
                onChanged: (value) => setDialogState(() => reason = value),
                maxLength: 180,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Cancellation reason',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                linkedBill == null ? 'Keep Challan' : 'Keep Documents',
              ),
            ),
            FilledButton(
              onPressed: reason.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, reason.trim()),
              child: Text(
                linkedBill == null ? 'Cancel Challan' : 'Cancel Both',
              ),
            ),
          ],
        ),
      ),
    );
    if (value == null) return;
    setState(() => _working = true);
    try {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .cancel(challan.id, reason: value);
      if (!mounted) return;
      if (outcome.pdfError != null || outcome.linkedBillPdfError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cancellation was saved, but a cancelled PDF needs retry.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cancellation saved successfully.')),
        );
      }
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cancellation was not saved. The documents remain unchanged; '
            'please retry.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _reload();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 0,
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
    final hasCurrentPdf = _canonicalPdfExists;
    return DesktopBreadcrumbOverride(
      segments: ['Transactions', 'Challan ${challan.documentNumber}'],
      child: SingleChildScrollView(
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
              if (challan.status == ChallanStatus.cancelled)
                SpeedyCancelledStatusPanel(
                  title: _linkedBill == null
                      ? 'CHALLAN ${challan.documentNumber}'
                      : 'CHALLAN ${challan.documentNumber} + BILL ${_linkedBill!.documentNumber}',
                  message: _linkedBill == null
                      ? 'This Challan remains preserved in History.'
                      : 'Both linked documents have been cancelled.',
                  cancelledOnLabel:
                      'Cancelled on ${DateFormat('dd MMM yyyy').format(challan.updatedAt.toLocal())}',
                  onViewHistory: _working
                      ? null
                      : () =>
                            context.push('/history/transactions/${challan.id}'),
                  onOpenPdf: !_working && hasCurrentPdf
                      ? (_linkedBill == null
                            ? () => _openPdf(challan)
                            : (_linkedBillPdfExists
                                  ? () => _openCancelledPdfs(challan)
                                  : null))
                      : null,
                  openPdfLabel: _linkedBill == null ? 'Open PDF' : 'Open PDFs',
                  onPrintPdf: !_working && hasCurrentPdf
                      ? () => _print(challan)
                      : null,
                  onRetryPdf:
                      !hasCurrentPdf ||
                          (_linkedBill != null && !_linkedBillPdfExists)
                      ? (_working ? null : _regenerate)
                      : null,
                  retryPdfLabel: _linkedBill == null
                      ? 'Retry PDF'
                      : 'Retry PDFs',
                )
              else
                Wrap(
                  spacing: SpeedySpacing.xs,
                  runSpacing: SpeedySpacing.xs,
                  children: [
                    FilledButton.icon(
                      onPressed: challan.canEdit && !_working
                          ? () => _edit(challan)
                          : null,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                    OutlinedButton.icon(
                      key: const Key('challan-linked-bill-action'),
                      onPressed:
                          challan.status != ChallanStatus.cancelled &&
                              hasCurrentPdf &&
                              !_working
                          ? () => _openLinkedBill(challan)
                          : null,
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(
                        _linkedBill == null ? 'Create Bill' : 'Open Bill',
                      ),
                    ),
                    if (hasCurrentPdf)
                      _DocumentOutputGroup(
                        onOpen: _working ? null : () => _openPdf(challan),
                        onOpenFolder: _working
                            ? null
                            : () => _openFolder(challan),
                        onPrint: _working ? null : () => _print(challan),
                      ),
                    if (hasCurrentPdf)
                      TextButton.icon(
                        onPressed: _working ? null : _regenerate,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Regenerate PDF'),
                      ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      onPressed:
                          challan.status != ChallanStatus.cancelled && !_working
                          ? () => _cancel(challan)
                          : null,
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancel'),
                    ),
                  ],
                ),
              if (!hasCurrentPdf &&
                  challan.status != ChallanStatus.cancelled) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedyInlineFeedback(
                  key: const Key('challan-pdf-unavailable'),
                  title: 'PDF unavailable for the current revision.',
                  message:
                      'Open, print, and Bill actions remain unavailable until regeneration succeeds.',
                  tone: SpeedyFeedbackTone.error,
                  actionLabel: 'Regenerate',
                  onAction: _working ? null : _regenerate,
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
                  future: _revisions,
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

class _DocumentOutputGroup extends StatelessWidget {
  const _DocumentOutputGroup({
    required this.onOpen,
    required this.onOpenFolder,
    required this.onPrint,
  });

  final VoidCallback? onOpen;
  final VoidCallback? onOpenFolder;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('challan-document-output-actions'),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(SpeedyRadii.control),
    ),
    child: Wrap(
      spacing: 0,
      children: [
        TextButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Open PDF'),
        ),
        TextButton.icon(
          onPressed: onOpenFolder,
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text('Open Folder'),
        ),
        TextButton.icon(
          onPressed: onPrint,
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Print'),
        ),
      ],
    ),
  );
}
