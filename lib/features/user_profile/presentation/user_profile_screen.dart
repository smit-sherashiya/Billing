import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/account/change_password_dialog.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../../managed_assets/domain/managed_asset.dart';
import '../domain/user_profile.dart';
import '../domain/user_profile_validation.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key, this.initiallyEditing = false});

  final bool initiallyEditing;

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  final _displayName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  UserProfileRevision? _current;
  List<UserProfileRevision> _history = const [];
  Uint8List? _photoBytes;
  String? _photoAssetId;
  String? _pendingPhotoAssetId;
  Map<String, String> _errors = const {};
  String? _notice;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _editing = widget.initiallyEditing;
    _load();
  }

  @override
  void dispose() {
    _displayName.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (user == null) return;
    final repository = ref.read(userProfileRepositoryProvider);
    final current = await repository.getCurrent(user.id);
    final history = await repository.getHistory(user.id);
    final bytes = await ref
        .read(managedAssetRepositoryProvider)
        .getBytes(current?.data.photoAssetId);
    if (!mounted) return;
    setState(() {
      _current = current;
      _history = history;
      _photoBytes = bytes;
      _photoAssetId = current?.data.photoAssetId;
      _displayName.text = current?.data.displayName ?? user.username;
      _phone.text = current?.data.phoneNumber ?? '';
      _email.text = current?.data.email ?? '';
      _loading = false;
    });
  }

  UserProfileData get _data => UserProfileData(
    displayName: _displayName.text,
    phoneNumber: _phone.text,
    email: _email.text,
    photoAssetId: _photoAssetId,
  );

  bool get _dirty => _current != null && !_current!.data.sameAs(_data);

  Future<bool> _confirmNavigation() async {
    if (!_dirty) return true;
    final decision = await promptUnsavedChanges(context);
    final mayLeave = switch (decision) {
      UnsavedChangesDecision.save => await _save(),
      UnsavedChangesDecision.discard => true,
      UnsavedChangesDecision.stay => false,
    };
    if (mayLeave && decision == UnsavedChangesDecision.discard) {
      await _discardPendingPhoto();
    }
    return mayLeave;
  }

  Future<void> _pickPhoto() async {
    const group = XTypeGroup(
      label: 'Profile photos',
      extensions: ['png', 'jpg', 'jpeg'],
    );
    final selected = await openFile(acceptedTypeGroups: [group]);
    if (selected == null) return;
    try {
      final asset = await ref
          .read(managedAssetRepositoryProvider)
          .importImageFile(selected.path, ManagedAssetType.userProfilePhoto);
      if (!mounted) return;
      final previousPending = _pendingPhotoAssetId;
      if (previousPending != null && previousPending != asset.id) {
        await ref
            .read(managedAssetRepositoryProvider)
            .deleteIfUnreferenced(previousPending);
      }
      setState(() {
        _photoAssetId = asset.id;
        _pendingPhotoAssetId = asset.id == _current?.data.photoAssetId
            ? null
            : asset.id;
        _photoBytes = asset.bytes;
        _notice = 'Profile photo imported. Save Changes to activate it.';
      });
    } on Object catch (error) {
      if (mounted) setState(() => _notice = '$error');
    }
  }

  Future<void> _removePhoto() async {
    await _discardPendingPhoto();
    if (!mounted) return;
    setState(() {
      _photoAssetId = null;
      _photoBytes = null;
      _notice = 'Profile photo will be removed after Save Changes.';
    });
  }

  Future<void> _discardPendingPhoto() async {
    final pending = _pendingPhotoAssetId;
    _pendingPhotoAssetId = null;
    if (pending != null) {
      await ref
          .read(managedAssetRepositoryProvider)
          .deleteIfUnreferenced(pending);
    }
  }

  Future<bool> _save() async {
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (user == null || _saving) return false;
    final errors = const UserProfileValidation().validate(_data);
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return false;
    }
    if (!_dirty) {
      setState(() {
        _editing = false;
        _notice = 'No changes to save.';
      });
      return true;
    }
    setState(() => _saving = true);
    try {
      await ref.read(userProfileRepositoryProvider).update(user.id, _data);
      _pendingPhotoAssetId = null;
      await ref.read(appCoordinatorProvider).refreshUserProfile();
      await _load();
      if (mounted) {
        setState(() {
          _editing = false;
          _errors = const {};
          _notice = null;
        });
        showSpeedySnackBar(context, 'Profile saved.');
      }
      return true;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _restore(UserProfileRevision revision) async {
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (user == null) return;
    await ref.read(userProfileRepositoryProvider).restore(user.id, revision.id);
    await ref.read(appCoordinatorProvider).refreshUserProfile();
    await _load();
    if (mounted) {
      setState(() {
        _editing = false;
        _notice = null;
      });
      showSpeedySnackBar(
        context,
        'Previous profile restored as a new revision.',
      );
    }
  }

  Future<void> _changePassword() async {
    final values = await showChangePasswordPrompt(context);
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (values == null || user == null || !mounted) return;
    try {
      final changed = await ref
          .read(authenticationRepositoryProvider)
          .changePassword(
            userId: user.id,
            currentPassword: values.currentPassword,
            newPassword: values.newPassword,
          );
      if (mounted) {
        if (changed) {
          setState(() => _notice = null);
          showSpeedySnackBar(context, 'Login password changed.');
        } else {
          setState(() => _notice = 'Current password was not accepted.');
        }
      }
    } on FormatException catch (error) {
      if (mounted) setState(() => _notice = error.message);
    }
  }

  void _previewPhoto() {
    if (_photoBytes == null) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Photo Preview'),
        content: SizedBox.square(
          dimension: 320,
          child: Image.memory(_photoBytes!, fit: BoxFit.contain),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  InputDecoration _profileFieldDecoration(
    BuildContext context, {
    required String label,
    String? errorText,
    String? helperText,
    bool alwaysReadOnly = false,
  }) {
    final detailMode = !_editing || alwaysReadOnly;
    return InputDecoration(
      labelText: label,
      errorText: errorText,
      helperText: helperText,
      filled: detailMode,
      fillColor: detailMode
          ? Theme.of(context).colorScheme.surfaceContainerLow
          : null,
      border: detailMode ? InputBorder.none : null,
      enabledBorder: detailMode ? InputBorder.none : null,
      focusedBorder: detailMode ? InputBorder.none : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(appCoordinatorProvider).currentUser;
    return DesktopShell(
      selectedIndex: null,
      title: 'Profile',
      onBeforeNavigate: _confirmNavigation,
      child: _loading
          ? const SpeedyLoadingState(message: 'Loading user profileâ€¦')
          : SingleChildScrollView(
              child: SpeedyResponsiveContainer(
                maxWidth: SpeedyLayout.formContentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SpeedyPageHeader(
                      title: 'User Profile',
                      subtitle:
                          'Personal contact details for the signed-in SpeedyBill user.',
                      actions: [
                        if (_editing)
                          SpeedyButton.secondary(
                            key: const Key('done-user-profile'),
                            label: 'Done',
                            icon: Icons.check_outlined,
                            onPressed: () => setState(() => _editing = false),
                          )
                        else
                          SpeedyButton.primary(
                            key: const Key('edit-user-profile'),
                            label: 'Edit Profile',
                            icon: Icons.edit_outlined,
                            onPressed: () => setState(() => _editing = true),
                          ),
                        if (_editing || _dirty)
                          SpeedyButton.primary(
                            key: const Key('save-user-profile'),
                            label: 'Save Changes',
                            icon: Icons.save_outlined,
                            onPressed: _saving ? null : _save,
                          ),
                      ],
                    ),
                    const SizedBox(height: SpeedySpacing.lg),
                    SpeedyCard(
                      child: Wrap(
                        spacing: SpeedySpacing.md,
                        runSpacing: SpeedySpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _ProfileAvatar(
                            bytes: _photoBytes,
                            name: _displayName.text,
                            radius: 42,
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 240),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _displayName.text,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: SpeedySpacing.xxs),
                                Text(
                                  '@${user?.username ?? ''}',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SpeedySpacing.md),
                    SpeedySection(
                      title: 'Profile details',
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final fieldWidth = constraints.maxWidth >= 650
                              ? (constraints.maxWidth - SpeedySpacing.md) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: SpeedySpacing.md,
                            runSpacing: SpeedySpacing.md,
                            children: [
                              SizedBox(
                                width: fieldWidth,
                                child: TextField(
                                  controller: _displayName,
                                  readOnly: !_editing,
                                  canRequestFocus: _editing,
                                  onChanged: (_) => setState(() {}),
                                  decoration: _profileFieldDecoration(
                                    context,
                                    label: 'Display name',
                                    errorText: _errors['displayName'],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: TextFormField(
                                  key: const Key('readonly-login-username'),
                                  initialValue: user?.username ?? '',
                                  readOnly: true,
                                  canRequestFocus: false,
                                  decoration: _profileFieldDecoration(
                                    context,
                                    label: 'Login username',
                                    helperText: 'Username cannot be changed.',
                                    alwaysReadOnly: true,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: TextField(
                                  controller: _phone,
                                  readOnly: !_editing,
                                  canRequestFocus: _editing,
                                  decoration: _profileFieldDecoration(
                                    context,
                                    label: 'Phone number',
                                    errorText: _errors['phoneNumber'],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: TextField(
                                  controller: _email,
                                  readOnly: !_editing,
                                  canRequestFocus: _editing,
                                  decoration: _profileFieldDecoration(
                                    context,
                                    label: 'Email address',
                                    errorText: _errors['email'],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: SpeedySpacing.md),
                    SpeedySection(
                      title: 'Profile photo',
                      child: Wrap(
                        spacing: SpeedySpacing.sm,
                        runSpacing: SpeedySpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _ProfileAvatar(
                            bytes: _photoBytes,
                            name: _displayName.text,
                            radius: 32,
                          ),
                          SpeedyButton.secondary(
                            label: _photoBytes == null
                                ? 'Upload Photo'
                                : 'Change Photo',
                            icon: Icons.upload_outlined,
                            onPressed: _editing ? _pickPhoto : null,
                          ),
                          SpeedyButton.quiet(
                            label: 'Preview Photo',
                            onPressed: _photoBytes == null
                                ? null
                                : _previewPhoto,
                          ),
                          SpeedyButton.quiet(
                            label: 'Remove Photo',
                            icon: Icons.delete_outline,
                            onPressed: _editing && _photoBytes != null
                                ? _removePhoto
                                : null,
                          ),
                        ],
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
                    const SizedBox(height: SpeedySpacing.md),
                    SpeedySection(
                      title: 'Profile version history',
                      child: Column(
                        children: [
                          for (final revision in _history)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Revision ${revision.revisionNumber} - '
                                '${revision.data.displayName}',
                              ),
                              trailing: revision.isCurrent
                                  ? const SpeedyStatusChip(
                                      label: 'Current',
                                      kind: SpeedyStatusKind.success,
                                    )
                                  : SpeedyButton.quiet(
                                      label: 'Restore Previous Version',
                                      onPressed: () => _restore(revision),
                                    ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SpeedySpacing.md),
                    SpeedySection(
                      title: 'Password',
                      subtitle:
                          'Password changes are separate from profile editing.',
                      trailing: SpeedyButton.secondary(
                        label: 'Change Password',
                        icon: Icons.password_outlined,
                        onPressed: _changePassword,
                      ),
                      child: const Text(
                        'Your current password is required before a new password is accepted.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.bytes,
    required this.name,
    required this.radius,
  });

  final Uint8List? bytes;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    key: const Key('operator-profile-avatar'),
    radius: radius,
    foregroundImage: bytes == null ? null : MemoryImage(bytes!),
    child: bytes == null ? Text(_initials(name)) : null,
  );

  String _initials(String value) {
    final words = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    final letters = words.take(2).map((word) => word[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }
}
