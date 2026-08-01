import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../application/backup_controller.dart';
import '../domain/backup_models.dart';

class LocalBackupStatusBar extends ConsumerWidget {
  const LocalBackupStatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(backupControllerProvider);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: _BackupStatusContent(controller: controller),
        ),
      ),
    );
  }
}

class _BackupStatusContent extends StatelessWidget {
  const _BackupStatusContent({required this.controller});

  final BackupController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.status == BackupUiStatus.running) {
      return Semantics(
        liveRegion: true,
        label: 'Backing up application data',
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.storage_outlined, size: 20),
                SizedBox(width: 10),
                Expanded(child: Text('Backing up application data...')),
              ],
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(),
          ],
        ),
      );
    }

    final failed = controller.status == BackupUiStatus.failure;
    final completed = controller.status == BackupUiStatus.success;
    final title = failed
        ? 'Backup could not be completed'
        : completed
        ? 'Backup completed'
        : 'Data protected';
    final time = _formattedTime(controller.lastSuccessfulBackupUtc);
    final subtitle = completed
        ? controller.message == null
              ? time
              : '$time. ${controller.message}'
        : controller.lastSuccessfulBackupUtc == null
        ? 'No successful local backup yet'
        : 'Last backup: $time';
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final information = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failed ? Icons.warning_amber_rounded : Icons.verified_outlined,
              color: failed ? scheme.error : const Color(0xFF217A3C),
              size: 21,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        );
        final action = OutlinedButton.icon(
          key: const Key('backup-now-action'),
          onPressed: controller.running ? null : controller.backupNow,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(failed ? 'Retry' : 'Backup Now'),
        );
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              information,
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight, child: action),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: information),
            const SizedBox(width: 16),
            action,
          ],
        );
      },
    );
  }

  String _formattedTime(DateTime? utc) {
    if (utc == null) return '';
    final local = indiaTime(utc);
    final now = indiaTime(DateTime.now().toUtc());
    final prefix =
        local.year == now.year &&
            local.month == now.month &&
            local.day == now.day
        ? 'Today'
        : DateFormat('dd MMM yyyy').format(local);
    return '$prefix, ${DateFormat.jm().format(local)}';
  }
}
