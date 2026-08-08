import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_branding.dart';
import '../../app/app_metadata.dart';
import '../../app/providers.dart';
import 'account/change_password_dialog.dart';
import 'brand_mark.dart';
import 'design_system/design_system.dart';
import 'system_status_indicator.dart';

class DesktopNavigation {
  const DesktopNavigation._();

  static const labels = [
    'Party Master',
    'Yearly Transactions',
    'Broker Master',
    'History',
  ];

  static const paths = ['/parties', '/transactions', '/brokers', '/history'];

  static const icons = [
    Icons.groups_outlined,
    Icons.receipt_long_outlined,
    Icons.handshake_outlined,
    Icons.history_outlined,
  ];
}

class DesktopShell extends ConsumerWidget {
  const DesktopShell({
    required this.selectedIndex,
    required this.title,
    required this.child,
    super.key,
    this.onBeforeNavigate,
  });

  final int? selectedIndex;
  final String title;
  final Widget child;
  final Future<bool> Function()? onBeforeNavigate;

  Future<void> _navigate(BuildContext context, String path) async {
    if (onBeforeNavigate != null && !await onBeforeNavigate!()) return;
    if (context.mounted) context.go(path);
  }

  Future<void> _logout(BuildContext context, VoidCallback logout) async {
    if (onBeforeNavigate != null && !await onBeforeNavigate!()) return;
    logout();
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    if (onBeforeNavigate != null && !await onBeforeNavigate!()) return;
    if (!context.mounted) return;
    final request = await showChangePasswordPrompt(context);
    final user = ref.read(appCoordinatorProvider).currentUser;
    if (request == null || user == null || !context.mounted) return;
    String message;
    try {
      final changed = await ref
          .read(authenticationRepositoryProvider)
          .changePassword(
            userId: user.id,
            currentPassword: request.currentPassword,
            newPassword: request.newPassword,
          );
      message = changed
          ? 'Login password changed.'
          : 'Current password was not accepted.';
    } on FormatException catch (error) {
      message = error.message;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppBranding.applicationName,
      applicationVersion: AppMetadata.version,
      applicationIcon: const SizedBox(
        width: 140,
        child: BrandMark(compact: true),
      ),
      children: const [
        Text('Desktop billing and document management for textile businesses.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinator = ref.watch(appCoordinatorProvider);
    final backup = ref.watch(backupControllerProvider);
    final financialYear =
        coordinator.activeProfile?.data.defaultFinancialYear ?? 'Not set';
    final displayName =
        coordinator.currentUserProfile?.data.displayName ??
        coordinator.currentUser?.username ??
        'User';
    return LayoutBuilder(
      builder: (context, constraints) {
        final extended = constraints.maxWidth >= 920;
        return Scaffold(
          body: Row(
            children: [
              _DesktopSidebar(
                extended: extended,
                selectedIndex: selectedIndex,
                displayName: displayName,
                photoBytes: coordinator.currentUserPhotoBytes,
                onNavigate: (path) => _navigate(context, path),
                onProfile: () => _navigate(context, '/profile'),
                onChangePassword: () => _changePassword(context, ref),
                onSettings: () => _navigate(context, '/settings'),
                onAbout: () => _showAbout(context),
                onLogout: () => _logout(context, coordinator.logout),
              ),
              Expanded(
                child: Column(
                  children: [
                    _ContextHeader(
                      title: title,
                      financialYear: financialYear,
                      status: SystemStatusIndicator(
                        licenseStatus: coordinator.licenseStatus,
                        backupStatus: backup.status,
                        lastSuccessfulBackupUtc: backup.lastSuccessfulBackupUtc,
                        onBackupNow: backup.running ? null : backup.backupNow,
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.extended,
    required this.selectedIndex,
    required this.displayName,
    required this.photoBytes,
    required this.onNavigate,
    required this.onProfile,
    required this.onChangePassword,
    required this.onSettings,
    required this.onAbout,
    required this.onLogout,
  });

  final bool extended;
  final int? selectedIndex;
  final String displayName;
  final Uint8List? photoBytes;
  final ValueChanged<String> onNavigate;
  final VoidCallback onProfile;
  final VoidCallback onChangePassword;
  final VoidCallback onSettings;
  final VoidCallback onAbout;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('desktop-sidebar'),
    width: extended ? 224 : 76,
    color: SpeedyColors.primaryPressed,
    padding: const EdgeInsets.all(SpeedySpacing.sm),
    child: Column(
      children: [
        SizedBox(
          height: 44,
          child: extended
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(SpeedyRadii.control),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SpeedySpacing.xs,
                        vertical: SpeedySpacing.xxs,
                      ),
                      child: BrandMark(compact: true, onDarkBackground: true),
                    ),
                  ),
                )
              : const Tooltip(
                  message: AppBranding.applicationName,
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
        ),
        const SizedBox(height: SpeedySpacing.md),
        for (var index = 0; index < DesktopNavigation.labels.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: SpeedySpacing.xxs),
            child: _NavigationItem(
              label: DesktopNavigation.labels[index],
              icon: DesktopNavigation.icons[index],
              selected: selectedIndex == index,
              extended: extended,
              onTap: () => onNavigate(DesktopNavigation.paths[index]),
            ),
          ),
        const Spacer(),
        const Divider(color: Color(0x44FFFFFF)),
        const SizedBox(height: SpeedySpacing.xs),
        _AccountMenu(
          extended: extended,
          displayName: displayName,
          photoBytes: photoBytes,
          onProfile: onProfile,
          onChangePassword: onChangePassword,
          onSettings: onSettings,
          onAbout: onAbout,
          onLogout: onLogout,
        ),
      ],
    ),
  );
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: label,
    child: Tooltip(
      message: extended ? '' : label,
      child: Material(
        color: selected ? const Color(0xFF314D9C) : Colors.transparent,
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
        child: InkWell(
          key: Key('sidebar-${label.toLowerCase().replaceAll(' ', '-')}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
          hoverColor: Colors.white.withValues(alpha: 0.08),
          focusColor: Colors.white.withValues(alpha: 0.14),
          child: AnimatedContainer(
            duration: SpeedyMotion.quick,
            curve: SpeedyMotion.standardCurve,
            height: 40,
            padding: EdgeInsets.symmetric(
              horizontal: extended ? SpeedySpacing.sm : 0,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SpeedyRadii.control),
              border: selected
                  ? const Border(
                      left: BorderSide(color: Colors.white, width: 3),
                    )
                  : null,
            ),
            child: Row(
              mainAxisAlignment: extended
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: Colors.white),
                if (extended) ...[
                  const SizedBox(width: SpeedySpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: selected
                            ? SpeedyTypography.semiBold
                            : SpeedyTypography.medium,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({
    required this.extended,
    required this.displayName,
    required this.photoBytes,
    required this.onProfile,
    required this.onChangePassword,
    required this.onSettings,
    required this.onAbout,
    required this.onLogout,
  });

  final bool extended;
  final String displayName;
  final Uint8List? photoBytes;
  final VoidCallback onProfile;
  final VoidCallback onChangePassword;
  final VoidCallback onSettings;
  final VoidCallback onAbout;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_AccountAction>(
    key: const Key('account-menu-action'),
    tooltip: 'Account menu for $displayName',
    position: PopupMenuPosition.over,
    offset: Offset(extended ? 220 : 60, -220),
    onSelected: (action) => switch (action) {
      _AccountAction.profile => onProfile(),
      _AccountAction.changePassword => onChangePassword(),
      _AccountAction.settings => onSettings(),
      _AccountAction.about => onAbout(),
      _AccountAction.logout => onLogout(),
    },
    itemBuilder: (context) => const [
      PopupMenuItem(
        value: _AccountAction.profile,
        child: _AccountMenuItem(
          key: Key('account-my-profile'),
          icon: Icons.person_outline,
          label: 'My Profile',
        ),
      ),
      PopupMenuItem(
        value: _AccountAction.changePassword,
        child: _AccountMenuItem(
          key: Key('account-change-password'),
          icon: Icons.password_outlined,
          label: 'Change Password',
        ),
      ),
      PopupMenuItem(
        value: _AccountAction.settings,
        child: _AccountMenuItem(
          key: Key('account-settings'),
          icon: Icons.settings_outlined,
          label: 'Settings',
        ),
      ),
      PopupMenuItem(
        value: _AccountAction.about,
        child: _AccountMenuItem(
          key: Key('account-about'),
          icon: Icons.info_outline,
          label: 'About SpeedyBill',
        ),
      ),
      PopupMenuDivider(),
      PopupMenuItem(
        value: _AccountAction.logout,
        child: _AccountMenuItem(
          key: Key('account-logout'),
          icon: Icons.logout,
          label: 'Log out',
          destructive: true,
        ),
      ),
    ],
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.xs),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              CircleAvatar(
                key: const Key('operator-profile-avatar'),
                radius: 16,
                foregroundImage: photoBytes == null
                    ? null
                    : MemoryImage(photoBytes!),
                child: photoBytes == null
                    ? Text(
                        _initials(displayName),
                        style: const TextStyle(fontSize: 11),
                      )
                    : null,
              ),
              if (extended) ...[
                const SizedBox(width: SpeedySpacing.xs),
                Expanded(
                  child: Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: SpeedyTypography.semiBold,
                    ),
                  ),
                ),
                const Icon(Icons.more_horiz, size: 18, color: Colors.white70),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _AccountMenuItem extends StatelessWidget {
  const _AccountMenuItem({
    required this.icon,
    required this.label,
    super.key,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: SpeedySpacing.sm),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

class _ContextHeader extends StatelessWidget {
  const _ContextHeader({
    required this.title,
    required this.financialYear,
    required this.status,
  });

  final String title;
  final String financialYear;
  final Widget status;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('desktop-context-header'),
    height: 56,
    color: Theme.of(context).colorScheme.surface,
    padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.lg),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Text(
          'Current FY $financialYear',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: SpeedySpacing.md),
        status,
      ],
    ),
  );
}

enum _AccountAction { profile, changePassword, settings, about, logout }

String _initials(String value) {
  final words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  final result = words.take(2).map((word) => word[0].toUpperCase()).join();
  return result.isEmpty ? '?' : result;
}
