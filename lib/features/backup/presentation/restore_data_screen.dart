import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../application/restore_controller.dart';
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
    Future<void>.microtask(() => ref.read(restoreControllerProvider).refresh());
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
              label: const Text('Restart SpeedyBill'),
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
    final selectedPoint = controller.restorePoints
        .where((item) => item.id == _selectedId && item.canRestore)
        .firstOrNull;
    return DesktopShell(
      selectedIndex: null,
      title: 'Restore Data',
      child: LayoutBuilder(
        builder: (context, constraints) => Padding(
          padding: EdgeInsets.all(
            SpeedyLayout.pageGutterFor(constraints.maxWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SpeedyPageHeader(
                title: 'Restore Data',
                subtitle:
                    'Choose a validated local restore point. PDF and Excel '
                    'files are stored separately and are not changed.',
              ),
              const SizedBox(height: SpeedySpacing.md),
              Expanded(child: _restorePointContent(controller)),
              const SizedBox(height: SpeedySpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: SpeedyButton.primary(
                  key: const Key('restore-selected-action'),
                  label: controller.restoring
                      ? 'Restoring...'
                      : 'Restore Selected',
                  icon: Icons.restore,
                  onPressed: controller.restoring || selectedPoint == null
                      ? null
                      : () => _beginRestore(selectedPoint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _restorePointContent(RestoreController controller) {
    if (controller.loading) {
      return const SpeedyLoadingState(message: 'Loading restore points…');
    }
    if (controller.error case final error?) {
      return SpeedyErrorState(
        title: 'Restore points could not be loaded',
        message: error,
        onAction: controller.refresh,
      );
    }
    if (controller.restorePoints.isEmpty) {
      return const SpeedyEmptyState(
        icon: Icons.restore_outlined,
        title: 'No local restore points',
        message: 'Validated automatic and manual backups will appear here.',
      );
    }
    return SurfacePanel(
      padding: EdgeInsets.zero,
      child: ListView.separated(
        itemCount: controller.restorePoints.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final point = controller.restorePoints[index];
          final manifest = point.manifest;
          final valid = point.canRestore && manifest != null;
          return ListTile(
            key: ValueKey('restore-point-${point.id}'),
            minTileHeight: 60,
            selected: point.id == _selectedId,
            selectedTileColor: SpeedyColors.primaryTint,
            enabled: valid && !controller.restoring,
            onTap: valid && !controller.restoring
                ? () => setState(() => _selectedId = point.id)
                : null,
            leading: Icon(
              point.id == _selectedId
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: Text(
              valid
                  ? _dateTime(manifest.createdAtUtc)
                  : 'Invalid restore point',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: SpeedyTypography.semiBold,
              ),
            ),
            subtitle: valid
                ? Text(
                    '${manifest.type.label} \u00B7 Validated \u00B7 '
                    'App ${manifest.applicationVersion}',
                  )
                : const Text(
                    'Validation failed; this restore point cannot be used.',
                  ),
            trailing: valid
                ? const Tooltip(
                    message: 'Validated restore point',
                    child: Icon(
                      Icons.verified_outlined,
                      semanticLabel: 'Validated restore point',
                      color: SpeedyColors.success,
                    ),
                  )
                : const SpeedyStatusChip(
                    label: 'Unavailable',
                    kind: SpeedyStatusKind.error,
                  ),
          );
        },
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
