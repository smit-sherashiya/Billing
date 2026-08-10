import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/managed_file_storage_service.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../../managed_assets/domain/managed_asset.dart';
import '../domain/business_profile.dart';
import '../domain/profile_validation.dart';
import 'profile_form.dart';

class BusinessProfileSettingsScreen extends ConsumerStatefulWidget {
  const BusinessProfileSettingsScreen({
    super.key,
    this.initiallyEditing = false,
  });

  final bool initiallyEditing;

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
  late bool _editing = widget.initiallyEditing;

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
      _editing = false;
      if (mounted) {
        showSpeedySnackBar(context, 'Business Profile saved.');
      }
    }
    setState(() {
      _errors = const {};
      _notice = saved ? null : ref.read(appCoordinatorProvider).statusMessage;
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
      if (mounted) {
        showSpeedySnackBar(
          context,
          'Previous Business Profile restored as the current version.',
        );
      }
    }
    setState(
      () => _notice = restored
          ? null
          : ref.read(appCoordinatorProvider).statusMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = ref.watch(appCoordinatorProvider);
    return DesktopShell(
      selectedIndex: null,
      title: 'Settings - Business Profile',
      onBeforeNavigate: _confirmNavigation,
      child: SingleChildScrollView(
        child: SpeedyResponsiveContainer(
          maxWidth: SpeedyLayout.contentWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpeedyPageHeader(
                title: 'Business Profile',
                subtitle:
                    'Details and branding used for future documents. Existing document snapshots are unchanged.',
                actions: [
                  if (_editing)
                    SpeedyButton.secondary(
                      key: const Key('business-profile-done'),
                      label: 'Done',
                      icon: Icons.check_outlined,
                      onPressed: () => setState(() => _editing = false),
                    )
                  else
                    SpeedyButton.secondary(
                      key: const Key('edit-business-profile'),
                      label: 'Edit Profile',
                      icon: Icons.edit_outlined,
                      onPressed: () => setState(() => _editing = true),
                    ),
                  if (_editing || _isDirty)
                    SpeedyButton.primary(
                      key: const Key('save-business-profile'),
                      label: 'Save Changes',
                      icon: Icons.save_outlined,
                      onPressed: coordinator.busy ? null : _save,
                    ),
                ],
              ),
              const SizedBox(height: SpeedySpacing.sm),
              Wrap(
                spacing: SpeedySpacing.xs,
                runSpacing: SpeedySpacing.xs,
                children: [
                  if (coordinator.activeProfile != null)
                    SpeedyStatusChip(
                      label:
                          'Current version ${coordinator.activeProfile!.versionNumber}',
                      kind: SpeedyStatusKind.info,
                    ),
                  SpeedyStatusChip(
                    label: _editing ? 'Editing' : 'View mode',
                    kind: _editing
                        ? SpeedyStatusKind.warning
                        : SpeedyStatusKind.neutral,
                  ),
                ],
              ),
              const SizedBox(height: SpeedySpacing.lg),
              for (final section in ProfileSection.values) ...[
                SpeedySection(
                  title: _sectionTitle(section),
                  child: BusinessProfileSectionForm(
                    controller: _controller!,
                    section: section,
                    errors: _errors,
                    editable: _editing,
                    onChanged: () => setState(() {}),
                    onPickLogo: () => _pickImage(ManagedImageKind.logo),
                    onPickSignature: () =>
                        _pickImage(ManagedImageKind.signature),
                    logoPreviewBytes: _logoBytes,
                    onRemoveLogo: _removeLogo,
                  ),
                ),
                const SizedBox(height: SpeedySpacing.md),
              ],
              SpeedySection(
                title: 'Document Header Preview',
                subtitle:
                    'Screen-only preview of the logo and no-logo layouts used by future documents.',
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth >= 860
                        ? (constraints.maxWidth - SpeedySpacing.md) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: SpeedySpacing.md,
                      runSpacing: SpeedySpacing.md,
                      children: [
                        SizedBox(
                          width: width,
                          child: BusinessDocumentHeaderPreview(
                            key: const Key('business-header-current-preview'),
                            data: _controller!.data,
                            showLogo: true,
                            logoBytes: _logoBytes,
                            label: _logoBytes == null
                                ? 'Logo layout (upload a logo to preview it)'
                                : 'Current logo layout',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: BusinessDocumentHeaderPreview(
                            key: const Key('business-header-no-logo-preview'),
                            data: _controller!.data,
                            showLogo: false,
                            label: 'No-logo centered layout',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (_notice != null) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedyInlineFeedback(
                  message: _notice!,
                  tone: _errors.isEmpty
                      ? SpeedyFeedbackTone.info
                      : SpeedyFeedbackTone.error,
                ),
              ],
              if (_history.isNotEmpty) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedySection(
                  title: 'Business Profile version history',
                  subtitle:
                      'Restoring an earlier version creates a new current version.',
                  child: Column(
                    children: [
                      for (final version in _history)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text('Version ${version.versionNumber}'),
                          subtitle: Text(version.data.displayName),
                          trailing: version.isActive
                              ? const SpeedyStatusChip(
                                  label: 'Current',
                                  kind: SpeedyStatusKind.success,
                                )
                              : SpeedyButton.quiet(
                                  label: 'Restore Previous Version',
                                  onPressed: coordinator.busy
                                      ? null
                                      : () => _restore(version),
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _sectionTitle(ProfileSection section) => switch (section) {
    ProfileSection.identity => 'Business identity',
    ProfileSection.address => 'Address',
    ProfileSection.contactTax => 'Contact and tax information',
    ProfileSection.banking => 'Bank and signatory details',
    ProfileSection.documentsTerms => 'Logo and document branding',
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
