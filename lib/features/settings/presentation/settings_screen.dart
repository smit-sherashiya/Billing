import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late Future<String> _pdfRoot;
  late Future<bool> _billCopyLabelsEnabled;
  bool _changingFolder = false;
  bool _changingBillCopyLabels = false;

  @override
  void initState() {
    super.initState();
    _reloadPdfRoot();
    _reloadBillCopyLabels();
  }

  void _reloadPdfRoot() {
    _pdfRoot = ref.read(pdfFolderRepositoryProvider).getRootFolder();
  }

  void _reloadBillCopyLabels() {
    _billCopyLabelsEnabled = ref
        .read(billCopyLabelSettingsRepositoryProvider)
        .areCopyLabelsEnabled();
  }

  Future<void> _setBillCopyLabels(bool enabled) async {
    if (_changingBillCopyLabels) return;
    setState(() => _changingBillCopyLabels = true);
    try {
      await ref
          .read(billCopyLabelSettingsRepositoryProvider)
          .setCopyLabelsEnabled(enabled);
      if (!mounted) return;
      setState(_reloadBillCopyLabels);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? 'Bill copy labels enabled.'
                : 'Bill copy labels disabled.',
          ),
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bill copy labels could not be updated: $error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _changingBillCopyLabels = false);
    }
  }

  Future<void> _changePdfFolder(String current) async {
    if (_changingFolder) return;
    setState(() => _changingFolder = true);
    try {
      final selected = await getDirectoryPath(
        initialDirectory: current,
        confirmButtonText: 'Use This Folder',
        canCreateDirectories: true,
      );
      if (selected == null || !mounted) return;
      await ref.read(pdfFolderRepositoryProvider).setRootFolder(selected);
      if (!mounted) return;
      setState(_reloadPdfRoot);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('PDF folder updated.')));
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF folder could not be changed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _changingFolder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: null,
      title: 'Settings',
      child: ListView(
        children: [
          SpeedyResponsiveContainer(
            maxWidth: SpeedyLayout.formContentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpeedyPageHeader(
                  title: 'Settings',
                  subtitle:
                      'Manage business setup, document storage, master data, and application information.',
                ),
                const SizedBox(height: SpeedySpacing.lg),
                SurfacePanel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _SettingsTile(
                        icon: Icons.business_outlined,
                        title: 'Business Profile',
                        subtitle:
                            'Business identity, address, tax, bank, and document branding',
                        onTap: () => context.go('/settings/business-profile'),
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.category_outlined,
                        title: 'Quality Master',
                        subtitle:
                            'Quality names, HSN/SAC, unit, GST, and active status',
                        onTap: () => context.go('/settings/qualities'),
                      ),
                      const Divider(height: 1),
                      FutureBuilder<String>(
                        future: _pdfRoot,
                        builder: (context, snapshot) {
                          final path = snapshot.data;
                          return _SettingsTile(
                            icon: Icons.picture_as_pdf_outlined,
                            title: 'PDF Folder',
                            subtitle: path == null
                                ? 'Loading configured local folder...'
                                : _pdfRootLabel(path),
                            trailing: SpeedyButton.secondary(
                              label: _changingFolder
                                  ? 'Changing...'
                                  : 'Change Folder',
                              icon: Icons.folder_open_outlined,
                              onPressed: path == null || _changingFolder
                                  ? null
                                  : () => _changePdfFolder(path),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      FutureBuilder<bool>(
                        future: _billCopyLabelsEnabled,
                        builder: (context, snapshot) {
                          final enabled = snapshot.data ?? true;
                          return _SettingsTile(
                            icon: Icons.copy_all_outlined,
                            title: 'Bill Copy Labels',
                            subtitle:
                                'Show Original, Duplicate, and Triplicate labels on Bills',
                            trailing: Switch(
                              key: const Key('bill-copy-labels-toggle'),
                              value: enabled,
                              onChanged:
                                  snapshot.connectionState ==
                                          ConnectionState.waiting ||
                                      _changingBillCopyLabels
                                  ? null
                                  : _setBillCopyLabels,
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      _SettingsTile(
                        icon: Icons.restore_outlined,
                        title: 'Restore Data',
                        subtitle:
                            'Restore a validated private local data backup',
                        onTap: () => context.go('/settings/restore'),
                      ),
                      const Divider(height: 1),
                      const _SettingsTile(
                        icon: Icons.info_outline,
                        title: 'About SpeedyBill',
                        subtitle:
                            'Application information, support context, and privacy summary',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _pdfRootLabel(String path) {
    final legacyDefault = RegExp(r'(^|[\\/])Dreamt Billing$');
    return legacyDefault.hasMatch(path)
        ? 'Existing PDF folder (kept for compatibility)'
        : path;
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      mouseCursor: onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpeedySpacing.md,
          vertical: SpeedySpacing.sm,
        ),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: SpeedySpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: SpeedySpacing.xxs),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SpeedySpacing.md),
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : const Icon(Icons.chevron_right)),
          ],
        ),
      ),
    );
  }
}
