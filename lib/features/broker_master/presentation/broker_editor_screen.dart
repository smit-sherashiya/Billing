import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../domain/broker.dart';
import '../domain/broker_duplicate_detector.dart';
import 'broker_form.dart';

class BrokerEditorScreen extends ConsumerStatefulWidget {
  const BrokerEditorScreen({super.key, this.brokerId});

  final int? brokerId;

  @override
  ConsumerState<BrokerEditorScreen> createState() => _BrokerEditorScreenState();
}

class _BrokerEditorScreenState extends ConsumerState<BrokerEditorScreen> {
  BrokerFormController? _form;
  Broker? _existing;
  Map<String, String> _errors = {};
  String? _errorMessage;
  bool _loading = true;
  bool _saving = false;

  bool get _isEditing => widget.brokerId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEditing) {
      _existing = await ref
          .read(brokerRepositoryProvider)
          .getById(widget.brokerId!);
      if (_existing == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _errorMessage = 'Broker not found.';
          });
        }
        return;
      }
    }
    final form = BrokerFormController(initial: _existing?.details)
      ..addListener(_onFormChanged);
    if (mounted) {
      setState(() {
        _form = form;
        _loading = false;
      });
    } else {
      form.dispose();
    }
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _form?.removeListener(_onFormChanged);
    _form?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _form!;
    final errors = ref
        .read(brokerValidationServiceProvider)
        .validate(form.details);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _errorMessage = 'Correct the highlighted fields before saving.';
      });
      return;
    }
    final repository = ref.read(brokerRepositoryProvider);
    final matches = ref
        .read(brokerDuplicateDetectorProvider)
        .findMatches(
          form.details,
          await repository.listAllForDuplicateCheck(),
          excludingBrokerId: widget.brokerId,
        );
    if (matches.isNotEmpty) {
      final proceed = await _confirmDuplicateSave(matches);
      if (!proceed || !mounted) return;
    }

    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    try {
      final saved = _isEditing
          ? await repository.update(widget.brokerId!, form.details)
          : await repository.add(form.details);
      form.markSaved();
      if (mounted) {
        showSpeedySnackBar(
          context,
          _isEditing ? 'Broker changes saved.' : 'Broker added.',
        );
        if (_isEditing && context.canPop()) {
          context.pop(saved.id);
        } else {
          context.pushReplacement('/brokers/${saved.id}');
        }
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = 'The broker could not be saved to local storage.';
        });
      }
    }
  }

  Future<bool> _confirmDuplicateSave(List<BrokerDuplicateMatch> matches) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Possible duplicate broker'),
            content: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Review these probable matches before continuing.',
                  ),
                  const SizedBox(height: 12),
                  for (final match in matches)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(match.broker.details.brokerName),
                      subtitle: Text(
                        match.reasons
                            .map(
                              (reason) =>
                                  reason == BrokerDuplicateReason.exactMobile
                                  ? 'same mobile number'
                                  : 'similar name',
                            )
                            .join(', '),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Review Form'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Save Anyway'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _cancel() async {
    if (_form?.isDirty == true &&
        !await confirmDiscardUnsavedChanges(context)) {
      return;
    }
    _form?.markSaved();
    if (mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(
          _existing == null ? '/brokers' : '/brokers/${_existing!.id}',
        );
      }
    }
  }

  Future<bool> _confirmNavigation() async {
    if (_form?.isDirty != true) {
      return true;
    }
    final discard = await confirmDiscardUnsavedChanges(context);
    if (discard) {
      _form?.markSaved();
    }
    return discard;
  }

  @override
  Widget build(BuildContext context) {
    final content = _loading
        ? const SpeedyLoadingState(message: 'Loading Broker form…')
        : _form == null
        ? SpeedyErrorState(
            title: 'Broker form is unavailable',
            message: _errorMessage ?? 'Broker not found.',
            actionLabel: null,
          )
        : SingleChildScrollView(
            child: SpeedyResponsiveContainer(
              maxWidth: SpeedyLayout.formContentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpeedyPageHeader(
                    title: _isEditing ? 'Edit Broker' : 'Add Broker',
                    subtitle:
                        'Maintain Broker information used during Challan '
                        'entry.',
                  ),
                  const SizedBox(height: SpeedySpacing.lg),
                  BrokerForm(controller: _form!, errors: _errors),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: SpeedySpacing.md),
                    SpeedyInlineFeedback(
                      message: _errorMessage!,
                      tone: SpeedyFeedbackTone.error,
                    ),
                  ],
                  const SizedBox(height: SpeedySpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: SpeedySpacing.xs,
                    runSpacing: SpeedySpacing.xs,
                    children: [
                      SpeedyButton.secondary(
                        label: 'Cancel',
                        onPressed: _saving ? null : _cancel,
                      ),
                      SpeedyButton.primary(
                        key: const Key('save-broker-action'),
                        label: _saving
                            ? 'Saving…'
                            : _isEditing
                            ? 'Save Changes'
                            : 'Add Broker',
                        icon: Icons.save_outlined,
                        onPressed: _saving ? null : _save,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
    return UnsavedChangesGuard(
      hasUnsavedChanges: _form?.isDirty == true,
      child: DesktopShell(
        selectedIndex: 2,
        title: _isEditing ? 'Edit Broker' : 'Add Broker',
        onBeforeNavigate: _confirmNavigation,
        child: content,
      ),
    );
  }
}
