import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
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
        context.go('/parties/${saved.id}');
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
      context.go(_existing == null ? '/parties' : '/parties/${_existing!.id}');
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
        ? const Center(child: CircularProgressIndicator())
        : _form == null
        ? Center(child: Text(_errorMessage ?? 'Party not found.'))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditing ? 'Edit Party' : 'Add Party',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Party information is stored only on this computer.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PartyForm(controller: _form!, errors: _errors),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: Text(_errorMessage!),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _saving ? null : _cancel,
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                            _isEditing ? 'Save Changes' : 'Add Party',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
    return UnsavedChangesGuard(
      hasUnsavedChanges: _form?.isDirty == true,
      child: DesktopShell(
        selectedIndex: 0,
        title: _isEditing ? 'Edit Party' : 'Add Party',
        onBeforeNavigate: _confirmNavigation,
        child: body,
      ),
    );
  }
}
