import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/intentional_empty_state.dart';
import '../domain/quality.dart';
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
  const QualityMasterScreen({super.key});

  @override
  ConsumerState<QualityMasterScreen> createState() =>
      _QualityMasterScreenState();
}

class _QualityMasterScreenState extends ConsumerState<QualityMasterScreen> {
  final _search = TextEditingController();
  ActiveStatusFilter _status = ActiveStatusFilter.active;
  late Future<List<Quality>> _qualities;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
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
    await ref
        .read(qualityRepositoryProvider)
        .setActive(quality.id, !quality.isActive);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: null,
      title: 'Quality Master',
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 720;
                final search = TextField(
                  controller: _search,
                  onChanged: (_) => _scheduleReload(),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search quality, HSN/SAC or unit',
                  ),
                );
                final filter = DropdownButtonFormField<ActiveStatusFilter>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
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
                );
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _title(context),
                      const SizedBox(height: 16),
                      search,
                      const SizedBox(height: 12),
                      filter,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: _title(context)),
                    SizedBox(width: 310, child: search),
                    const SizedBox(width: 12),
                    SizedBox(width: 150, child: filter),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<Quality>>(
              future: _qualities,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return IntentionalEmptyState(
                    icon: Icons.error_outline,
                    title: 'Qualities could not be loaded',
                    message: '${snapshot.error}',
                  );
                }
                final qualities = snapshot.data ?? const [];
                if (qualities.isEmpty) {
                  return const IntentionalEmptyState(
                    icon: Icons.category_outlined,
                    title: 'No matching qualities',
                    message:
                        'Add a quality or adjust the search and status filter.',
                  );
                }
                return ListView.builder(
                  itemCount: qualities.length,
                  itemExtent: 76,
                  itemBuilder: (context, index) {
                    final quality = qualities[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 6,
                      ),
                      title: Text(
                        quality.details.qualityName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        'HSN/SAC ${quality.details.hsnSac}  |  '
                        '${quality.details.unit}  |  GST '
                        '${quality.details.formattedGstPercentage}',
                      ),
                      leading: Icon(
                        quality.isActive
                            ? Icons.check_circle_outline
                            : Icons.pause_circle_outline,
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Edit quality',
                            onPressed: () => _edit(quality),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: quality.isActive
                                ? 'Deactivate quality'
                                : 'Activate quality',
                            onPressed: () => _toggle(quality),
                            icon: Icon(
                              quality.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Quality Master',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ),
        FilledButton.icon(
          onPressed: _edit,
          icon: const Icon(Icons.add),
          label: const Text('Add Quality'),
        ),
      ],
    );
  }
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
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Quality name',
                  errorText: _errors['qualityName'],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hsn,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'HSN/SAC',
                        errorText: _errors['hsnSac'],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unit,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Unit',
                        errorText: _errors['unit'],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _gst,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                      decoration: InputDecoration(
                        labelText: 'GST %',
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
