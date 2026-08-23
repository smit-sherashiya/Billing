import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/detail_field.dart';
import '../domain/quality.dart';
import '../domain/quality_repository.dart';
import 'quality_master_screen.dart';

class QualityDetailsScreen extends ConsumerStatefulWidget {
  const QualityDetailsScreen({required this.qualityId, super.key});

  final int qualityId;

  @override
  ConsumerState<QualityDetailsScreen> createState() =>
      _QualityDetailsScreenState();
}

class _QualityDetailsScreenState extends ConsumerState<QualityDetailsScreen> {
  late Future<Quality?> _quality;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _quality = ref.read(qualityRepositoryProvider).getById(widget.qualityId);
  }

  Future<void> _edit(Quality quality) async {
    final saved = await showQualityEditorDialog(context, quality: quality);
    if (saved && mounted) setState(_reload);
  }

  Future<void> _toggle(Quality quality) async {
    if (quality.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate quality?'),
          content: Text(
            '${quality.details.qualityName} will remain available in saved Challan snapshots.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep Active'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await ref
          .read(qualityRepositoryProvider)
          .setActive(quality.id, !quality.isActive);
      if (mounted) setState(_reload);
    } on LastActiveQualityException catch (error) {
      if (mounted) showSpeedySnackBar(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: null,
      title: 'Quality Details',
      child: FutureBuilder<Quality?>(
        future: _quality,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading Quality detailsâ€¦',
            );
          }
          final quality = snapshot.data;
          if (snapshot.hasError || quality == null) {
            return SpeedyErrorState(
              title: 'Quality details are unavailable',
              message: 'The Quality could not be loaded from local storage.',
              onAction: () => setState(_reload),
            );
          }
          return SingleChildScrollView(
            child: SpeedyResponsiveContainer(
              maxWidth: SpeedyLayout.formContentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpeedyPageHeader(
                    title: quality.details.qualityName,
                    subtitle:
                        'Quality identity, tax classification, unit, and availability.',
                    actions: [
                      SpeedyButton.primary(
                        key: const Key('edit-quality-action'),
                        label: 'Edit Quality',
                        icon: Icons.edit_outlined,
                        onPressed: () => _edit(quality),
                      ),
                    ],
                  ),
                  const SizedBox(height: SpeedySpacing.lg),
                  SpeedySection(
                    title: 'Quality information',
                    trailing: Wrap(
                      spacing: SpeedySpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SpeedyStatusChip(
                          label: quality.isActive ? 'Active' : 'Inactive',
                          kind: quality.isActive
                              ? SpeedyStatusKind.success
                              : SpeedyStatusKind.neutral,
                        ),
                        SpeedyButton.quiet(
                          label: quality.isActive ? 'Deactivate' : 'Activate',
                          onPressed: () => _toggle(quality),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth >= 680
                            ? (constraints.maxWidth - SpeedySpacing.md) / 2
                            : constraints.maxWidth;
                        return Wrap(
                          spacing: SpeedySpacing.md,
                          children: [
                            SizedBox(
                              width: width,
                              child: DetailField(
                                label: 'Quality name',
                                value: quality.details.qualityName,
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: DetailField(
                                label: 'Internal ID',
                                value: '${quality.id}',
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: DetailField(
                                label: 'HSN/SAC',
                                value: quality.details.hsnSac,
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: DetailField(
                                label: 'Unit',
                                value: quality.details.unit,
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: DetailField(
                                label: 'GST',
                                value: quality.details.formattedGstPercentage,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: SpeedySpacing.md),
                  const SpeedyInlineFeedback(
                    title: 'SpeedyBill v1.0 tax rule',
                    message:
                        'Quality GST is fixed at 5% (CGST 2.5% + SGST 2.5%).',
                    tone: SpeedyFeedbackTone.info,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
