import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/managed_file_storage_service.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../../managed_assets/domain/managed_asset.dart';
import '../domain/business_profile.dart';
import '../domain/profile_validation.dart';
import 'profile_form.dart';

class BusinessProfileSettingsScreen extends ConsumerStatefulWidget {
  const BusinessProfileSettingsScreen({super.key});

  @override
  ConsumerState<BusinessProfileSettingsScreen> createState() =>
      _BusinessProfileSettingsScreenState();
}

class _BusinessProfileSettingsScreenState
    extends ConsumerState<BusinessProfileSettingsScreen> {
  BusinessProfileFormController? _controller;
  Map<String, String> _errors = const {};
  String? _notice;
  Uint8List? _logoBytes;
  String? _pendingLogoAssetId;
  List<BusinessProfileVersion> _history = const [];
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= BusinessProfileFormController(
      initial: ref.read(appCoordinatorProvider).activeProfile?.data,
    );
    if (!_loaded) {
      _loaded = true;
      _reloadSupportingData();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _reloadSupportingData() async {
    final profile = ref.read(appCoordinatorProvider).activeProfile;
    final results = await Future.wait([
      ref
          .read(managedAssetRepositoryProvider)
          .getBytes(profile?.data.logoAssetId),
      ref.read(businessProfileRepositoryProvider).getVersionHistory(),
    ]);
    if (!mounted) return;
    setState(() {
      _logoBytes = results[0] as Uint8List?;
      _history = results[1] as List<BusinessProfileVersion>;
    });
  }

  Future<void> _pickImage(ManagedImageKind kind) async {
    const group = XTypeGroup(
      label: 'Images',
      extensions: ['png', 'jpg', 'jpeg'],
    );
    final selected = await openFile(acceptedTypeGroups: [group]);
    if (selected == null) return;
    try {
      if (kind == ManagedImageKind.logo) {
        final asset = await ref
            .read(managedAssetRepositoryProvider)
            .importImageFile(selected.path, ManagedAssetType.clientCompanyLogo);
        final previousPending = _pendingLogoAssetId;
        if (previousPending != null && previousPending != asset.id) {
          await ref
              .read(managedAssetRepositoryProvider)
              .deleteIfUnreferenced(previousPending);
        }
        _controller!
          ..logoAssetId = asset.id
          ..logoPath = null;
        if (mounted) {
          setState(() {
            _logoBytes = asset.bytes;
            _pendingLogoAssetId =
                asset.id ==
                    ref
                        .read(appCoordinatorProvider)
                        .activeProfile
                        ?.data
                        .logoAssetId
                ? null
                : asset.id;
            _notice = 'Company logo imported. Save Changes to activate it.';
          });
        }
      } else {
        final path = await ref
            .read(managedFileStorageServiceProvider)
            .importImage(selected.path, kind);
        _controller!.signatureImagePath = path;
        if (mounted) {
          setState(() => _notice = 'Signature image imported locally.');
        }
      }
    } on Object catch (error) {
      if (mounted) setState(() => _notice = '$error');
    }
  }

  Future<void> _removeLogo() async {
    await _discardPendingLogo();
    if (!mounted) return;
    setState(() {
      _controller!
        ..logoAssetId = null
        ..logoPath = null;
      _logoBytes = null;
      _notice = 'Company logo will be removed after Save Changes.';
    });
  }

  Future<void> _discardPendingLogo() async {
    final pending = _pendingLogoAssetId;
    _pendingLogoAssetId = null;
    if (pending != null) {
      await ref
          .read(managedAssetRepositoryProvider)
          .deleteIfUnreferenced(pending);
    }
  }

  bool get _isDirty {
    final active = ref.read(appCoordinatorProvider).activeProfile?.data;
    return active != null && !active.sameAs(_controller!.data);
  }

  Future<bool> _confirmNavigation() async {
    if (!_isDirty) return true;
    final decision = await promptUnsavedChanges(context);
    final mayLeave = switch (decision) {
      UnsavedChangesDecision.save => await _save(),
      UnsavedChangesDecision.discard => true,
      UnsavedChangesDecision.stay => false,
    };
    if (mayLeave && decision == UnsavedChangesDecision.discard) {
      await _discardPendingLogo();
    }
    return mayLeave;
  }

  Future<bool> _save() async {
    final errors = ProfileValidation.validate(_controller!.data);
    if (errors.isNotEmpty) {
      setState(() {
        _errors = errors;
        _notice = 'Correct the highlighted fields before saving.';
      });
      return false;
    }
    if (!_isDirty) {
      setState(() => _notice = 'No changes to save.');
      return true;
    }
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PasswordConfirmationDialog(),
    );
    if (password == null || !mounted) return false;
    final saved = await ref
        .read(appCoordinatorProvider)
        .updateBusinessProfile(
          data: _controller!.data,
          passwordConfirmation: password,
        );
    if (!mounted) return saved;
    if (saved) {
      _pendingLogoAssetId = null;
      _controller!.load(ref.read(appCoordinatorProvider).activeProfile!.data);
      await _reloadSupportingData();
    }
    setState(() {
      _errors = const {};
      _notice = ref.read(appCoordinatorProvider).statusMessage;
    });
    return saved;
  }

  Future<void> _restore(BusinessProfileVersion version) async {
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PasswordConfirmationDialog(),
    );
    if (password == null || !mounted) return;
    final restored = await ref
        .read(appCoordinatorProvider)
        .restoreBusinessProfileVersion(
          versionId: version.id,
          passwordConfirmation: password,
        );
    if (!mounted) return;
    if (restored) {
      _controller!.load(ref.read(appCoordinatorProvider).activeProfile!.data);
      await _reloadSupportingData();
    }
    setState(() => _notice = ref.read(appCoordinatorProvider).statusMessage);
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = ref.watch(appCoordinatorProvider);
    return DesktopShell(
      selectedIndex: null,
      title: 'Settings - Business Profile',
      onBeforeNavigate: _confirmNavigation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Business Profile',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Company logos are stored in the local database so '
                            'they remain available after data-only restore.',
                          ),
                        ],
                      ),
                    ),
                    if (coordinator.activeProfile != null)
                      Chip(
                        avatar: const Icon(Icons.history, size: 18),
                        label: Text(
                          'Active version '
                          '${coordinator.activeProfile!.versionNumber}',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                for (final section in ProfileSection.values) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _sectionTitle(section),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 18),
                          BusinessProfileSectionForm(
                            controller: _controller!,
                            section: section,
                            errors: _errors,
                            onPickLogo: () => _pickImage(ManagedImageKind.logo),
                            onPickSignature: () =>
                                _pickImage(ManagedImageKind.signature),
                            logoPreviewBytes: _logoBytes,
                            onRemoveLogo: _removeLogo,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_notice != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    child: Text(_notice!),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_history.isNotEmpty) ...[
                  Card(
                    child: ExpansionTile(
                      leading: const Icon(Icons.history),
                      title: const Text('Business Profile version history'),
                      subtitle: const Text(
                        'Restore Previous Version creates a new current version.',
                      ),
                      children: [
                        for (final version in _history)
                          ListTile(
                            title: Text('Version ${version.versionNumber}'),
                            subtitle: Text(version.data.displayName),
                            trailing: version.isActive
                                ? const Chip(label: Text('Current'))
                                : TextButton(
                                    onPressed: coordinator.busy
                                        ? null
                                        : () => _restore(version),
                                    child: const Text(
                                      'Restore Previous Version',
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: coordinator.busy ? null : _save,
                    icon: coordinator.busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _sectionTitle(ProfileSection section) => switch (section) {
    ProfileSection.identity => 'Business identity and address',
    ProfileSection.contactTax => 'Contact and tax information',
    ProfileSection.banking => 'Bank and signatory details',
    ProfileSection.documentsTerms =>
      'Company Logo, signature, terms, and defaults',
  };
}

class PasswordConfirmationDialog extends StatefulWidget {
  const PasswordConfirmationDialog({super.key});

  @override
  State<PasswordConfirmationDialog> createState() =>
      _PasswordConfirmationDialogState();
}

class _PasswordConfirmationDialogState
    extends State<PasswordConfirmationDialog> {
  final _controller = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm sensitive changes'),
      content: SizedBox(
        width: 390,
        child: TextField(
          controller: _controller,
          autofocus: true,
          obscureText: !_show,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) {
            if (value.isNotEmpty) Navigator.of(context).pop(value);
          },
          decoration: InputDecoration(
            labelText: 'Current password',
            suffixIcon: IconButton(
              tooltip: _show ? 'Hide password' : 'Show password',
              onPressed: () => setState(() => _show = !_show),
              icon: Icon(
                _show
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_controller.text.isNotEmpty) {
              Navigator.of(context).pop(_controller.text);
            }
          },
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
