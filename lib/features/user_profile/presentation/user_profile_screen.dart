import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../../managed_assets/domain/managed_asset.dart';
import '../domain/user_profile.dart';
import '../domain/user_profile_validation.dart';

class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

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
          _notice = 'Profile changes saved.';
        });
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
        _notice = 'Previous profile restored as a new revision.';
      });
    }
  }

  Future<void> _changePassword() async {
    final values = await showDialog<_PasswordChange>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _ChangePasswordDialog(),
    );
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
        setState(() {
          _notice = changed
              ? 'Login password changed.'
              : 'Current password was not accepted.';
        });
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(appCoordinatorProvider).currentUser;
    return DesktopShell(
      selectedIndex: null,
      title: 'Profile',
      onBeforeNavigate: _confirmNavigation,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          _ProfileAvatar(
                            bytes: _photoBytes,
                            name: _displayName.text,
                            radius: 44,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _displayName.text,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                                Text('@${user?.username ?? ''}'),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            key: const Key('edit-user-profile'),
                            onPressed: () => setState(() => _editing = true),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit Profile'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final fieldWidth = constraints.maxWidth >= 650
                                  ? (constraints.maxWidth - 16) / 2
                                  : constraints.maxWidth;
                              return Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                children: [
                                  SizedBox(
                                    width: fieldWidth,
                                    child: TextField(
                                      controller: _displayName,
                                      enabled: _editing,
                                      decoration: InputDecoration(
                                        labelText: 'Display name',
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
                                      decoration: const InputDecoration(
                                        labelText: 'Login username',
                                        helperText:
                                            'Username cannot be changed.',
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: fieldWidth,
                                    child: TextField(
                                      controller: _phone,
                                      enabled: _editing,
                                      decoration: InputDecoration(
                                        labelText: 'Phone number',
                                        errorText: _errors['phoneNumber'],
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: fieldWidth,
                                    child: TextField(
                                      controller: _email,
                                      enabled: _editing,
                                      decoration: InputDecoration(
                                        labelText: 'Email address',
                                        errorText: _errors['email'],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _ProfileAvatar(
                                bytes: _photoBytes,
                                name: _displayName.text,
                                radius: 34,
                              ),
                              OutlinedButton.icon(
                                onPressed: _editing ? _pickPhoto : null,
                                icon: const Icon(Icons.upload_outlined),
                                label: Text(
                                  _photoBytes == null
                                      ? 'Upload Photo'
                                      : 'Change Photo',
                                ),
                              ),
                              OutlinedButton(
                                onPressed: _photoBytes == null
                                    ? null
                                    : _previewPhoto,
                                child: const Text('Preview Photo'),
                              ),
                              TextButton.icon(
                                onPressed: _editing && _photoBytes != null
                                    ? _removePhoto
                                    : null,
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Remove Photo'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_notice != null) ...[
                        const SizedBox(height: 14),
                        Text(_notice!),
                      ],
                      const SizedBox(height: 16),
                      if (_editing)
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save Changes'),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Card(
                        child: ExpansionTile(
                          leading: const Icon(Icons.history),
                          title: const Text('Profile version history'),
                          children: [
                            for (final revision in _history)
                              ListTile(
                                title: Text(
                                  'Revision ${revision.revisionNumber} - '
                                  '${revision.data.displayName}',
                                ),
                                trailing: revision.isCurrent
                                    ? const Chip(label: Text('Current'))
                                    : TextButton(
                                        onPressed: () => _restore(revision),
                                        child: const Text(
                                          'Restore Previous Version',
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.password_outlined),
                        title: const Text('Change login password'),
                        subtitle: const Text(
                          'Requires the current password and is separate from '
                          'normal profile editing.',
                        ),
                        trailing: OutlinedButton(
                          onPressed: _changePassword,
                          child: const Text('Change Password'),
                        ),
                      ),
                    ],
                  ),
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

class _PasswordChange {
  const _PasswordChange(this.currentPassword, this.newPassword);

  final String currentPassword;
  final String newPassword;
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Change Password'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _current,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current password'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _next,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirm,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirm new password',
              errorText: _error,
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_next.text != _confirm.text) {
            setState(() => _error = 'New passwords do not match.');
            return;
          }
          Navigator.pop(context, _PasswordChange(_current.text, _next.text));
        },
        child: const Text('Change Password'),
      ),
    ],
  );
}
