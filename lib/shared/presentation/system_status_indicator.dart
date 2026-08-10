import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/backup/domain/backup_models.dart';
import '../../features/licensing/domain/license_models.dart';
import 'design_system/design_system.dart';

class SystemStatusIndicator extends StatelessWidget {
  const SystemStatusIndicator({
    required this.licenseStatus,
    required this.backupStatus,
    super.key,
    this.lastSuccessfulBackupUtc,
    this.onBackupNow,
  });

  final LicenseStatus licenseStatus;
  final BackupUiStatus backupStatus;
  final DateTime? lastSuccessfulBackupUtc;
  final Future<void> Function()? onBackupNow;

  @override
  Widget build(BuildContext context) {
    final summary = SystemStatusSummary.from(
      licenseStatus: licenseStatus,
      backupStatus: backupStatus,
      lastSuccessfulBackupUtc: lastSuccessfulBackupUtc,
    );
    return PopupMenuButton<_SystemStatusAction>(
      key: const Key('system-status-action'),
      tooltip: 'Open System Status',
      position: PopupMenuPosition.under,
      onSelected: (action) async {
        if (action == _SystemStatusAction.backupNow) {
          await onBackupNow?.call();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<_SystemStatusAction>(
          enabled: false,
          child: SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'System Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: SpeedySpacing.sm),
                _StatusLine(
                  icon: Icons.verified_user_outlined,
                  label: 'Licence',
                  value: summary.licenseLabel,
                ),
                const SizedBox(height: SpeedySpacing.sm),
                _StatusLine(
                  icon: Icons.backup_outlined,
                  label: 'Local backup',
                  value: summary.backupLabel,
                ),
                if (summary.issueLabel != null) ...[
                  const SizedBox(height: SpeedySpacing.sm),
                  SpeedyInlineFeedback(
                    message: summary.issueLabel!,
                    tone: switch (summary.kind) {
                      SpeedyStatusKind.success => SpeedyFeedbackTone.success,
                      SpeedyStatusKind.warning => SpeedyFeedbackTone.warning,
                      SpeedyStatusKind.error => SpeedyFeedbackTone.error,
                      SpeedyStatusKind.info ||
                      SpeedyStatusKind.neutral => SpeedyFeedbackTone.info,
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        if (onBackupNow != null) const PopupMenuDivider(),
        if (onBackupNow != null)
          PopupMenuItem<_SystemStatusAction>(
            key: const Key('system-backup-now-action'),
            enabled: backupStatus != BackupUiStatus.running,
            value: backupStatus == BackupUiStatus.running
                ? null
                : _SystemStatusAction.backupNow,
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: backupStatus == BackupUiStatus.running
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.backup_outlined),
              title: Text(
                backupStatus == BackupUiStatus.running
                    ? 'Backing up\u2026'
                    : 'Back up now',
              ),
            ),
          ),
      ],
      child: SpeedyStatusChip(
        label: summary.compactLabel,
        kind: summary.kind,
        icon: Icons.monitor_heart_outlined,
      ),
    );
  }
}

class SystemStatusSummary {
  const SystemStatusSummary({
    required this.compactLabel,
    required this.kind,
    required this.licenseLabel,
    required this.backupLabel,
    this.issueLabel,
  });

  final String compactLabel;
  final SpeedyStatusKind kind;
  final String licenseLabel;
  final String backupLabel;
  final String? issueLabel;

  factory SystemStatusSummary.from({
    required LicenseStatus licenseStatus,
    required BackupUiStatus backupStatus,
    DateTime? lastSuccessfulBackupUtc,
  }) {
    final licenseLabel = switch (licenseStatus) {
      LicenseStatus.active => 'Active',
      LicenseStatus.networkUnavailable => 'Offline validation',
      _ => 'Needs attention',
    };
    final backupLabel = switch (backupStatus) {
      BackupUiStatus.running => 'Backup in progress',
      BackupUiStatus.failure => 'Backup needs attention',
      _ when lastSuccessfulBackupUtc != null =>
        'Last successful ${_formatBackup(lastSuccessfulBackupUtc)}',
      _ => 'No completed backup reported',
    };

    if (licenseStatus != LicenseStatus.active &&
        licenseStatus != LicenseStatus.networkUnavailable) {
      return SystemStatusSummary(
        compactLabel: 'Action needed',
        kind: SpeedyStatusKind.error,
        licenseLabel: licenseLabel,
        backupLabel: backupLabel,
        issueLabel: 'The licence state needs attention.',
      );
    }
    if (backupStatus == BackupUiStatus.failure) {
      return SystemStatusSummary(
        compactLabel: 'Action needed',
        kind: SpeedyStatusKind.error,
        licenseLabel: licenseLabel,
        backupLabel: backupLabel,
        issueLabel: 'The most recent backup attempt did not complete.',
      );
    }
    if (backupStatus == BackupUiStatus.running) {
      return SystemStatusSummary(
        compactLabel: 'Backup running',
        kind: SpeedyStatusKind.info,
        licenseLabel: licenseLabel,
        backupLabel: backupLabel,
      );
    }
    if (licenseStatus == LicenseStatus.networkUnavailable ||
        lastSuccessfulBackupUtc == null) {
      return SystemStatusSummary(
        compactLabel: 'Check status',
        kind: SpeedyStatusKind.warning,
        licenseLabel: licenseLabel,
        backupLabel: backupLabel,
        issueLabel: licenseStatus == LicenseStatus.networkUnavailable
            ? 'Online licence validation is currently unavailable.'
            : 'A completed local backup has not been reported yet.',
      );
    }
    return SystemStatusSummary(
      compactLabel: 'All systems ready',
      kind: SpeedyStatusKind.success,
      licenseLabel: licenseLabel,
      backupLabel: backupLabel,
    );
  }

  static String _formatBackup(DateTime utc) {
    final local = indiaTime(utc);
    return DateFormat('dd MMM yyyy, h:mm a').format(local);
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: SpeedySpacing.xs),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    ],
  );
}

enum _SystemStatusAction { backupNow }
