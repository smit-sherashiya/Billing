import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late Future<String> _pdfRoot;
  bool _changingFolder = false;

  @override
  void initState() {
    super.initState();
    _reloadPdfRoot();
  }

  void _reloadPdfRoot() {
    _pdfRoot = ref.read(pdfFolderRepositoryProvider).getRootFolder();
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
        padding: const EdgeInsets.all(28),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 20),
          _SettingsTile(
            icon: Icons.business_outlined,
            title: 'Business Profile',
            subtitle:
                'Business identity, addresses, bank details, logo and terms',
            onTap: () => context.go('/settings/business-profile'),
          ),
          const Divider(),
          _SettingsTile(
            icon: Icons.category_outlined,
            title: 'Quality Master',
            subtitle: 'Quality names, HSN/SAC, units and GST percentages',
            onTap: () => context.go('/settings/qualities'),
          ),
          const Divider(),
          FutureBuilder<String>(
            future: _pdfRoot,
            builder: (context, snapshot) {
              final path = snapshot.data;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: const Text('PDF Folder'),
                subtitle: Text(
                  path == null
                      ? 'Loading configured local folder…'
                      : _pdfRootLabel(path),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: OutlinedButton.icon(
                  onPressed: path == null || _changingFolder
                      ? null
                      : () => _changePdfFolder(path),
                  icon: _changingFolder
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.folder_open_outlined),
                  label: const Text('Change Folder'),
                ),
              );
            },
          ),
          const Divider(),
          _SettingsTile(
            icon: Icons.restore_outlined,
            title: 'Restore Data',
            subtitle: 'Restore a validated private local data backup',
            onTap: () => context.go('/settings/restore'),
          ),
          const Divider(),
          const ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            leading: Icon(Icons.info_outline),
            title: Text('About SpeedyBill'),
            subtitle: Text(
              'Licence validation sends the activation code, a hashed device '
              'identifier and the application version. Business, billing and '
              'profile data remain stored locally and are not sent to the '
              'licence service.',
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
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
