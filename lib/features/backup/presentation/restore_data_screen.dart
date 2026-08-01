import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../domain/backup_models.dart';

class RestoreDataScreen extends ConsumerStatefulWidget {
  const RestoreDataScreen({super.key});

  @override
  ConsumerState<RestoreDataScreen> createState() => _RestoreDataScreenState();
}

class _RestoreDataScreenState extends ConsumerState<RestoreDataScreen> {
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => ref.read(restoreControllerProvider).load());
  }

  Future<void> _beginRestore(BackupRestorePoint point) async {
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (user == null) return;
    final password = await _requestPassword();
    if (password == null || !mounted) return;
    final confirmed = await ref
        .read(restoreControllerProvider)
        .confirmPassword(userId: user.id, password: password);
    if (!mounted) return;
    if (!confirmed) {
      _message('Password confirmation failed.');
      return;
    }
    final finalConfirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace current application data?'),
        content: const Text(
          'Current Parties, Brokers, Qualities, Challans, Bills and History '
          'will be replaced by the selected restore point. A validated '
          'Before Restore safety backup will be created first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore Data'),
          ),
        ],
      ),
    );
    if (finalConfirmation != true || !mounted) return;
    final result = await ref
        .read(restoreControllerProvider)
        .restore(restorePoint: point, userId: user.id, password: password);
    if (!mounted) return;
    if (result.requiresRestart) {
      await _showRestartRequired(result);
    } else {
      _message(result.message);
    }
  }

  Future<String?> _requestPassword() async {
    return showDialog<String>(
      context: context,
      builder: (context) => const _PasswordConfirmationDialog(),
    );
  }

  Future<void> _showRestartRequired(RestoreResult result) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(result.success ? 'Restore completed' : 'Data recovered'),
          content: Text(result.message),
          actions: [
            FilledButton.icon(
              onPressed: () async {
                ref.read(appCoordinatorProvider).clearSessionOnClose();
                await ref.read(restoreControllerProvider).restartApplication();
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restart Dreamt Billing'),
            ),
          ],
        ),
      ),
    );
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(restoreControllerProvider);
    return DesktopShell(
      selectedIndex: null,
      title: 'Restore Data',
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Restore Data',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose a validated local restore point. PDF and Excel files '
              'are stored separately and are not changed by restore.',
            ),
            const SizedBox(height: 18),
            if (controller.loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (controller.error != null)
              Expanded(
                child: Center(
                  child: Text(
                    controller.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              )
            else if (controller.restorePoints.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('No local restore points available.'),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: controller.restorePoints.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final point = controller.restorePoints[index];
                    final manifest = point.manifest;
                    final valid = point.canRestore && manifest != null;
                    final selected = point.id == _selectedId;
                    return ListTile(
                      selected: selected,
                      enabled: valid && !controller.restoring,
                      onTap: valid && !controller.restoring
                          ? () => setState(() => _selectedId = point.id)
                          : null,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                      ),
                      title: Text(
                        valid
                            ? _dateTime(manifest.createdAtUtc)
                            : 'Invalid restore point',
                      ),
                      subtitle: Text(
                        valid
                            ? '${manifest.type.label} - Validated - '
                                  'App ${manifest.applicationVersion}'
                            : 'Validation failed; this restore point cannot '
                                  'be used.',
                      ),
                      trailing: Icon(
                        valid
                            ? Icons.storage_outlined
                            : Icons.warning_amber_rounded,
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: controller.restoring
                    ? null
                    : () {
                        final point = controller.restorePoints
                            .where((item) => item.id == _selectedId)
                            .firstOrNull;
                        if (point != null) _beginRestore(point);
                      },
                icon: controller.restoring
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.restore),
                label: Text(
                  controller.restoring ? 'Restoring...' : 'Restore Selected',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateTime(DateTime utc) {
    final date = indiaTime(utc);
    return DateFormat('dd MMM yyyy, h:mm a').format(date);
  }
}

class _PasswordConfirmationDialog extends StatefulWidget {
  const _PasswordConfirmationDialog();

  @override
  State<_PasswordConfirmationDialog> createState() =>
      _PasswordConfirmationDialogState();
}

class _PasswordConfirmationDialogState
    extends State<_PasswordConfirmationDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm current password'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: true,
        onSubmitted: (value) => Navigator.pop(context, value),
        decoration: const InputDecoration(labelText: 'Password'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
