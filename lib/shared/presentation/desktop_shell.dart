import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import 'brand_mark.dart';

class DesktopNavigation {
  const DesktopNavigation._();

  static const labels = [
    'Party Master',
    'Yearly Transactions',
    'Broker Master',
    'History',
  ];

  static const paths = ['/parties', '/transactions', '/brokers', '/history'];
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
    if (onBeforeNavigate != null && !await onBeforeNavigate!()) {
      return;
    }
    if (context.mounted) {
      context.go(path);
    }
  }

  Future<void> _logout(BuildContext context, VoidCallback logout) async {
    if (onBeforeNavigate != null && !await onBeforeNavigate!()) {
      return;
    }
    logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinator = ref.watch(appCoordinatorProvider);
    final financialYear =
        coordinator.activeProfile?.data.defaultFinancialYear ?? 'Not set';
    final user = coordinator.currentUser;
    return LayoutBuilder(
      builder: (context, constraints) {
        final extended = constraints.maxWidth >= 1000;
        final compactTopBar = constraints.maxWidth < 820;
        return Scaffold(
          body: Row(
            children: [
              Container(
                color: const Color(0xFF17234D),
                child: NavigationRail(
                  backgroundColor: Colors.transparent,
                  extended: extended,
                  minWidth: 72,
                  minExtendedWidth: 232,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) =>
                      _navigate(context, DesktopNavigation.paths[index]),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups),
                      label: Text('Party Master'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('Yearly Transactions'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.handshake_outlined),
                      selectedIcon: Icon(Icons.handshake),
                      label: Text('Broker Master'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: Text('History'),
                    ),
                  ],
                  selectedIconTheme: const IconThemeData(color: Colors.white),
                  unselectedIconTheme: const IconThemeData(
                    color: Colors.white70,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 68,
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Row(
                        children: [
                          const Flexible(child: BrandMark()),
                          if (!compactTopBar) ...[
                            const SizedBox(width: 24),
                            Container(
                              width: 1,
                              height: 26,
                              color: const Color(0xFFE1E5EE),
                            ),
                            const SizedBox(width: 20),
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (!compactTopBar)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                'FY $financialYear',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () => _navigate(context, '/settings'),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                          IconButton(
                            key: const Key('operator-profile-action'),
                            tooltip:
                                'Profile: '
                                '${coordinator.currentUserProfile?.data.displayName ?? user?.username ?? 'User'}',
                            onPressed: () => _navigate(context, '/profile'),
                            icon: CircleAvatar(
                              radius: 16,
                              foregroundImage:
                                  coordinator.currentUserPhotoBytes == null
                                  ? null
                                  : MemoryImage(
                                      coordinator.currentUserPhotoBytes!,
                                    ),
                              child: coordinator.currentUserPhotoBytes == null
                                  ? Text(
                                      _initials(
                                        coordinator
                                                .currentUserProfile
                                                ?.data
                                                .displayName ??
                                            user?.username ??
                                            'User',
                                      ),
                                      style: const TextStyle(fontSize: 11),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 4),
                          compactTopBar
                              ? IconButton(
                                  tooltip: 'Logout',
                                  onPressed: () =>
                                      _logout(context, coordinator.logout),
                                  icon: const Icon(Icons.logout),
                                )
                              : OutlinedButton.icon(
                                  onPressed: () =>
                                      _logout(context, coordinator.logout),
                                  icon: const Icon(Icons.logout, size: 18),
                                  label: const Text('Logout'),
                                ),
                        ],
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

  String _initials(String value) {
    final words = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    final result = words.take(2).map((word) => word[0].toUpperCase()).join();
    return result.isEmpty ? '?' : result;
  }
}
