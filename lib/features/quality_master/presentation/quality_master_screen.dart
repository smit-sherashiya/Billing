import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../domain/quality.dart';
import '../domain/quality_repository.dart';
import '../domain/quality_validation_service.dart';

Future<bool> showQualityEditorDialog(
  BuildContext context, {
  Quality? quality,
}) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _QualityEditorDialog(quality: quality),
      ) ??
      false;
}

class QualityMasterScreen extends ConsumerStatefulWidget {
  const QualityMasterScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<QualityMasterScreen> createState() =>
      _QualityMasterScreenState();
}

class _QualityMasterScreenState extends ConsumerState<QualityMasterScreen> {
  late final TextEditingController _search;
  ActiveStatusFilter _status = ActiveStatusFilter.active;
  late Future<List<Quality>> _qualities;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.initialQuery ?? '');
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _reload() {
    _qualities = ref
        .read(qualityRepositoryProvider)
        .list(query: _search.text, status: _status);
  }

  void _scheduleReload() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(_reload);
    });
  }

  Future<void> _edit([Quality? quality]) async {
    final saved = await showQualityEditorDialog(context, quality: quality);
    if (saved && mounted) {
      setState(_reload);
      showSpeedySnackBar(
        context,
        quality == null ? 'Quality added.' : 'Quality changes saved.',
      );
    }
  }

  Future<void> _toggle(Quality quality) async {
    if (quality.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate quality?'),
          content: Text(
            '${quality.details.qualityName} will remain available in saved '
            'Challan snapshots.',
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
      title: 'Quality Master',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
          return Padding(
            padding: EdgeInsets.all(gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title: 'Quality Master',
                  subtitle:
                      'Maintain the Quality values available during Challan entry.',
                  actions: [
                    SpeedyButton.primary(
                      key: const Key('add-quality-action'),
                      label: 'Add Quality',
                      icon: Icons.add,
                      onPressed: _edit,
                    ),
                  ],
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(
                  padding: const EdgeInsets.all(SpeedySpacing.sm),
                  child: LayoutBuilder(
                    builder: (context, toolbarConstraints) => Wrap(
                      spacing: SpeedySpacing.xs,
                      runSpacing: SpeedySpacing.xs,
                      children: [
                        SizedBox(
                          key: const Key('quality-search'),
                          width: toolbarConstraints.maxWidth < 720
                              ? toolbarConstraints.maxWidth
                              : 340,
                          child: SpeedySearchField(
                            controller: _search,
                            hintText: 'Search Quality, HSN/SAC, or unit',
                            semanticLabel: 'Search qualities',
                            onChanged: (_) => _scheduleReload(),
                          ),
                        ),
                        SizedBox(
                          width: 176,
                          child: DropdownButtonFormField<ActiveStatusFilter>(
                            key: ValueKey('quality-status-${_status.name}'),
                            initialValue: _status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                            ),
                            items: ActiveStatusFilter.values
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(switch (value) {
                                      ActiveStatusFilter.active => 'Active',
                                      ActiveStatusFilter.inactive => 'Inactive',
                                      ActiveStatusFilter.all => 'All',
                                    }),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _status = value;
                                _reload();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: SpeedySpacing.md),
                Expanded(child: _content()),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content() => FutureBuilder<List<Quality>>(
    future: _qualities,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const SpeedyLoadingState(message: 'Loading qualitiesâ€¦');
      }
      if (snapshot.hasError) {
        return SpeedyErrorState(
          title: 'Qualities could not be loaded',
          message: '${snapshot.error}',
          onAction: () => setState(_reload),
        );
      }
      final qualities = snapshot.data ?? const [];
      if (qualities.isEmpty) {
        final filtered = _search.text.trim().isNotEmpty;
        return SpeedyEmptyState(
          key: const Key('quality-empty-state'),
          icon: filtered ? Icons.search_off_outlined : Icons.category_outlined,
          title: filtered
              ? 'No matching qualities'
              : 'No ${_statusLabel(_status)} qualities',
          message: filtered
              ? 'Try a different Quality name, HSN/SAC, or unit.'
              : 'Add a Quality to make it available during Challan entry.',
          actionLabel: filtered ? 'Clear search' : 'Add Quality',
          onAction: filtered
              ? () {
                  _search.clear();
                  setState(_reload);
                }
              : _edit,
        );
      }
      return Column(
        children: [
          const _QualityListHeader(),
          Expanded(
            child: ListView.builder(
              key: const Key('quality-list'),
              itemCount: qualities.length,
              itemBuilder: (context, index) {
                final quality = qualities[index];
                return SpeedyMasterRecordRow(
                  key: ValueKey('quality-row-${quality.id}'),
                  moreMenuKey: ValueKey('quality-more-${quality.id}'),
                  title: quality.details.qualityName,
                  metadata: [
                    'HSN/SAC ${quality.details.hsnSac}',
                    quality.details.unit,
                    'GST ${quality.details.formattedGstPercentage}',
                  ],
                  isActive: quality.isActive,
                  onView: () => context.go('/settings/qualities/${quality.id}'),
                  onEdit: () => _edit(quality),
                  onToggleActive: () => _toggle(quality),
                );
              },
            ),
          ),
        ],
      );
    },
  );

  String _statusLabel(ActiveStatusFilter status) => switch (status) {
    ActiveStatusFilter.active => 'active',
    ActiveStatusFilter.inactive => 'inactive',
    ActiveStatusFilter.all => 'saved',
  };
}

class _QualityListHeader extends StatelessWidget {
  const _QualityListHeader();

  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Row(
      children: [
        Expanded(
          child: Text('QUALITY', style: Theme.of(context).textTheme.labelSmall),
        ),
        Text('STATUS / ACTIONS', style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _QualityEditorDialog extends ConsumerStatefulWidget {
  const _QualityEditorDialog({this.quality});

  final Quality? quality;

  @override
  ConsumerState<_QualityEditorDialog> createState() =>
      _QualityEditorDialogState();
}

class _QualityEditorDialogState extends ConsumerState<_QualityEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _hsn;
  late final TextEditingController _unit;
  late final TextEditingController _gst;
  Map<String, String> _errors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final details = widget.quality?.details;
    _name = TextEditingController(text: details?.qualityName);
    _hsn = TextEditingController(text: details?.hsnSac);
    _unit = TextEditingController(text: details?.unit ?? 'MTR');
    _gst = TextEditingController(
      text: details == null
          ? '5'
          : (details.gstRateBasisPoints / 100).toStringAsFixed(
              details.gstRateBasisPoints % 100 == 0 ? 0 : 2,
            ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _hsn.dispose();
    _unit.dispose();
    _gst.dispose();
    super.dispose();
  }

  int? _gstBasisPoints() {
    final value = _gst.text.trim();
    if (!RegExp(r'^[0-9]{1,3}(?:\.[0-9]{1,2})?$').hasMatch(value)) {
      return null;
    }
    final parts = value.split('.');
    return int.parse(parts.first) * 100 +
        (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  }

  Future<void> _save() async {
    final gst = _gstBasisPoints();
    final details = QualityDetails(
      qualityName: _name.text,
      hsnSac: _hsn.text,
      unit: _unit.text,
      gstRateBasisPoints: gst ?? -1,
    ).normalized();
    final errors = ref.read(qualityValidationServiceProvider).validate(details);
    if (gst == null) {
      errors['gstRate'] =
          'Enter GST as a percentage with at most two decimals.';
    }
    setState(() => _errors = errors);
    if (errors.isNotEmpty || !_formKey.currentState!.validate()) return;

    final repository = ref.read(qualityRepositoryProvider);
    final all = await repository.list(status: ActiveStatusFilter.all);
    final duplicates = ref
        .read(qualityDuplicateDetectorProvider)
        .probableDuplicates(details, all, excludingId: widget.quality?.id);
    if (duplicates.isNotEmpty && mounted) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Possible duplicate quality'),
          content: Text(
            'A similar quality already exists: '
            '${duplicates.map((item) => item.details.qualityName).join(', ')}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Review'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save Anyway'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }
    setState(() => _saving = true);
    try {
      if (widget.quality == null) {
        await repository.add(details);
      } else {
        await repository.update(widget.quality!.id, details);
      }
      if (mounted) Navigator.pop(context, true);
    } on QualityValidationException catch (error) {
      if (mounted) setState(() => _errors = error.errors);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.quality == null ? 'Add Quality' : 'Edit Quality'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('quality-name-field'),
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Quality name',
                  errorText: _errors['qualityName'],
                ),
              ),
              const SizedBox(height: SpeedySpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('quality-hsn-field'),
                      controller: _hsn,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'HSN/SAC',
                        errorText: _errors['hsnSac'],
                      ),
                    ),
                  ),
                  const SizedBox(width: SpeedySpacing.sm),
                  Expanded(
                    child: TextFormField(
                      key: const Key('quality-unit-field'),
                      controller: _unit,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Unit',
                        errorText: _errors['unit'],
                      ),
                    ),
                  ),
                  const SizedBox(width: SpeedySpacing.sm),
                  Expanded(
                    child: TextFormField(
                      key: const Key('quality-gst-field'),
                      controller: _gst,
                      readOnly: true,
                      canRequestFocus: false,
                      showCursor: false,
                      decoration: InputDecoration(
                        labelText: 'GST rate',
                        helperText: 'GST is fixed at 5% in SpeedyBill v1.0.',
                        helperMaxLines: 2,
                        filled: true,
                        fillColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerLow,
                        suffixIcon: const Icon(Icons.lock_outline, size: 18),
                        errorText: _errors['gstRate'],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Quality'),
        ),
      ],
    );
  }
}
