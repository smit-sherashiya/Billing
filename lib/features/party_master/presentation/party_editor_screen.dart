import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../domain/party.dart';
import '../domain/party_duplicate_detector.dart';
import 'party_form.dart';

class PartyEditorScreen extends ConsumerStatefulWidget {
  const PartyEditorScreen({super.key, this.partyId});

  final int? partyId;

  @override
  ConsumerState<PartyEditorScreen> createState() => _PartyEditorScreenState();
}

class _PartyEditorScreenState extends ConsumerState<PartyEditorScreen> {
  PartyFormController? _form;
  Party? _existing;
  Map<String, String> _errors = {};
  String? _errorMessage;
  bool _loading = true;
  bool _saving = false;

  bool get _isEditing => widget.partyId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isEditing) {
      _existing = await ref
          .read(partyRepositoryProvider)
          .getById(widget.partyId!);
      if (_existing == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _errorMessage = 'Party not found.';
          });
        }
        return;
      }
    }
    final form = PartyFormController(initial: _existing?.details)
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
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _form?.removeListener(_onFormChanged);
    _form?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _form!;
    final validation = ref.read(partyValidationServiceProvider);
    final errors = validation.validate(form.details);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _errorMessage = 'Correct the highlighted fields before saving.';
      });
      return;
    }

    final repository = ref.read(partyRepositoryProvider);
    final matches = ref
        .read(partyDuplicateDetectorProvider)
        .findMatches(
          form.details,
          await repository.listAllForDuplicateCheck(),
          excludingPartyId: widget.partyId,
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
          ? await repository.update(widget.partyId!, form.details)
          : await repository.add(form.details);
      form.markSaved();
      if (mounted) {
        showSpeedySnackBar(
          context,
          _isEditing ? 'Party changes saved.' : 'Party added.',
        );
        if (_isEditing && context.canPop()) {
          context.pop(saved.id);
        } else {
          context.pushReplacement('/parties/${saved.id}');
        }
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorMessage = 'The party could not be saved to local storage.';
        });
      }
    }
  }

  Future<bool> _confirmDuplicateSave(List<PartyDuplicateMatch> matches) async {
    final hasExactGstin = matches.any(
      (match) => match.requiresExplicitConfirmation,
    );
    return await showDialog<bool>(
          context: context,
          barrierDismissible: !hasExactGstin,
          builder: (context) => AlertDialog(
            title: Text(
              hasExactGstin
                  ? 'Confirm duplicate GSTIN'
                  : 'Possible duplicate party',
            ),
            content: SizedBox(
              width: 540,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    hasExactGstin
                        ? 'An existing party has the same GSTIN. Review the '
                              'match and explicitly confirm before saving.'
                        : 'Review these probable matches before continuing.',
                  ),
                  const SizedBox(height: 14),
                  for (final match in matches)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(match.party.details.partyName),
                      subtitle: Text(_partyMatchSummary(match), maxLines: 3),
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
                child: Text(
                  hasExactGstin ? 'Confirm & Save Anyway' : 'Save Anyway',
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _partyMatchSummary(PartyDuplicateMatch match) {
    final reasons = match.reasons
        .map((reason) {
          return switch (reason) {
            PartyDuplicateReason.exactGstin => 'same GSTIN',
            PartyDuplicateReason.exactMobile => 'same mobile number',
            PartyDuplicateReason.similarName => 'similar name',
          };
        })
        .join(', ');
    final mobile = match.party.details.mobileNumber;
    return mobile == null ? reasons : '$reasons · Mobile $mobile';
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
          _existing == null ? '/parties' : '/parties/${_existing!.id}',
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
    final body = _loading
        ? const SpeedyLoadingState(message: 'Loading Party form…')
        : _form == null
        ? SpeedyErrorState(
            title: 'Party form is unavailable',
            message: _errorMessage ?? 'Party not found.',
            actionLabel: null,
          )
        : SingleChildScrollView(
            child: SpeedyResponsiveContainer(
              maxWidth: SpeedyLayout.formContentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SpeedyPageHeader(
                    title: _isEditing ? 'Edit Party' : 'Add Party',
                    subtitle:
                        'Maintain the Party information used by future '
                        'Challans and Bills.',
                  ),
                  const SizedBox(height: SpeedySpacing.lg),
                  PartyForm(controller: _form!, errors: _errors),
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
                        key: const Key('save-party-action'),
                        label: _saving
                            ? 'Saving…'
                            : _isEditing
                            ? 'Save Changes'
                            : 'Add Party',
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
        selectedIndex: 1,
        title: _isEditing ? 'Edit Party' : 'Add Party',
        onBeforeNavigate: _confirmNavigation,
        child: body,
      ),
    );
  }
}
