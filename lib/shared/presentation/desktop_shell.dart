import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_branding.dart';
import '../../app/app_metadata.dart';
import '../../app/providers.dart';
import '../../features/backup/domain/backup_models.dart';
import 'account/change_password_dialog.dart';
import 'brand_mark.dart';
import 'design_system/design_system.dart';
import 'system_status_indicator.dart';

const _sidebarExtendedWidth = 224.0;
const _sidebarCompactWidth = 76.0;
const _sidebarInset = SpeedySpacing.sm;
const _accountFlyoutGap = SpeedySpacing.xs;

class DesktopNavigation {
  const DesktopNavigation._();

  static const labels = [
    'Transactions',
    'Party Master',
    'Broker Master',
    'History',
  ];

  static const paths = ['/transactions', '/parties', '/brokers', '/history'];

  static const icons = [
    Icons.receipt_long_outlined,
    Icons.groups_outlined,
    Icons.handshake_outlined,
    Icons.history_outlined,
  ];
}

class DesktopRouteContext {
  const DesktopRouteContext({
    required this.selectedIndex,
    required this.segments,
    required this.fallbackLocation,
  });

  final int? selectedIndex;
  final List<String> segments;
  final String fallbackLocation;

  bool get showsBack => segments.length > 1;

  DesktopRouteContext copyWith({List<String>? segments}) => DesktopRouteContext(
    selectedIndex: selectedIndex,
    segments: segments ?? this.segments,
    fallbackLocation: fallbackLocation,
  );

  factory DesktopRouteContext.fromLocation(String location) {
    final parts = Uri.parse(location).pathSegments;
    if (parts.isEmpty) {
      return const DesktopRouteContext(
        selectedIndex: 0,
        segments: ['Transactions'],
        fallbackLocation: '/transactions',
      );
    }
    final root = parts.first;
    switch (root) {
      case 'transactions':
        return DesktopRouteContext(
          selectedIndex: 0,
          segments: parts.length == 1
              ? const ['Transactions']
              : const ['Transactions', 'Document'],
          fallbackLocation: '/transactions',
        );
      case 'challans':
        final tail = parts.length > 2 ? parts[2] : null;
        return DesktopRouteContext(
          selectedIndex: 0,
          segments: [
            'Transactions',
            'Challan',
            if (tail == 'edit') 'Edit',
            if (tail == 'bill') 'Bill',
            if (tail == 'bill-pending') 'Bill pending',
          ],
          fallbackLocation: '/transactions',
        );
      case 'bills':
        return DesktopRouteContext(
          selectedIndex: 0,
          segments: [
            'Transactions',
            'Bill',
            if (parts.length > 2 && parts[2] == 'edit') 'Edit',
          ],
          fallbackLocation: '/transactions',
        );
      case 'parties':
        if (parts.length == 1) {
          return const DesktopRouteContext(
            selectedIndex: 1,
            segments: ['Party Master'],
            fallbackLocation: '/parties',
          );
        }
        final isNew = parts[1] == 'new';
        final isEdit = parts.length > 2 && parts[2] == 'edit';
        final isNewChallan =
            parts.length > 3 && parts[2] == 'challans' && parts[3] == 'new';
        return DesktopRouteContext(
          selectedIndex: 1,
          segments: [
            'Party Master',
            if (isNew) 'Add Party' else 'Party',
            if (isEdit) 'Edit',
            if (isNewChallan) 'New Challan',
          ],
          fallbackLocation: '/parties',
        );
      case 'brokers':
        if (parts.length == 1) {
          return const DesktopRouteContext(
            selectedIndex: 2,
            segments: ['Broker Master'],
            fallbackLocation: '/brokers',
          );
        }
        return DesktopRouteContext(
          selectedIndex: 2,
          segments: [
            'Broker Master',
            parts[1] == 'new' ? 'Add Broker' : 'Broker',
            if (parts.length > 2 && parts[2] == 'edit') 'Edit',
          ],
          fallbackLocation: '/brokers',
        );
      case 'history':
        if (parts.length == 1) {
          return const DesktopRouteContext(
            selectedIndex: 3,
            segments: ['History'],
            fallbackLocation: '/history',
          );
        }
        if (parts.length > 1 && parts[1] == 'transactions') {
          return DesktopRouteContext(
            selectedIndex: 3,
            segments: const ['History', 'Document'],
            fallbackLocation: '/history',
          );
        }
        return DesktopRouteContext(
          selectedIndex: 3,
          segments: [
            'History',
            parts[1] == 'bills' ? 'Bill' : 'Challan',
            if (parts.length > 4) 'Revision ${parts.last}',
          ],
          fallbackLocation: '/history',
        );
      case 'settings':
        return DesktopRouteContext(
          selectedIndex: null,
          segments: [
            'Settings',
            if (parts.length > 1) _settingsSegment(parts[1]),
          ],
          fallbackLocation: '/settings',
        );
      case 'profile':
        return const DesktopRouteContext(
          selectedIndex: null,
          segments: ['Settings', 'My Profile'],
          fallbackLocation: '/settings',
        );
      default:
        return const DesktopRouteContext(
          selectedIndex: null,
          segments: ['SpeedyBill'],
          fallbackLocation: '/transactions',
        );
    }
  }

  static String _settingsSegment(String value) => switch (value) {
    'business-profile' => 'Business Profile',
    'qualities' => 'Quality Master',
    'restore' => 'Restore Data',
    _ => 'Settings',
  };
}

class DesktopShellHost extends ConsumerStatefulWidget {
  const DesktopShellHost({
    required this.routeContext,
    required this.child,
    super.key,
  });

  final DesktopRouteContext routeContext;
  final Widget child;

  @override
  ConsumerState<DesktopShellHost> createState() => _DesktopShellHostState();
}

class _DesktopShellHostState extends ConsumerState<DesktopShellHost> {
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();
  final _DesktopShellController _controller = _DesktopShellController();

  @override
  void didUpdateWidget(DesktopShellHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameSegments(
          oldWidget.routeContext.segments,
          widget.routeContext.segments,
        ) ||
        oldWidget.routeContext.fallbackLocation !=
            widget.routeContext.fallbackLocation) {
      _controller.clearBreadcrumb();
    }
  }

  bool _sameSegments(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }

  Future<void> _back() async {
    if (!await _controller.mayNavigate()) return;
    if (!mounted) return;
    if (GoRouter.of(context).canPop()) {
      context.pop();
    } else {
      context.go(widget.routeContext.fallbackLocation);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<String>?>(
    valueListenable: _controller.breadcrumbSegments,
    builder: (context, breadcrumbSegments, child) {
      final routeContext = breadcrumbSegments == null
          ? widget.routeContext
          : widget.routeContext.copyWith(segments: breadcrumbSegments);
      return _DesktopShellChrome(
        key: const Key('desktop-shell-host'),
        selectedIndex: routeContext.selectedIndex,
        routeContext: routeContext,
        onBeforeNavigate: _controller.mayNavigate,
        onBack: routeContext.showsBack ? _back : null,
        child: child!,
      );
    },
    child: _DesktopShellScope(
      controller: _controller,
      child: PageStorage(bucket: _pageStorageBucket, child: widget.child),
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

/// Replaces route-derived breadcrumb placeholders with identity loaded from the
/// domain document. Route parameters remain repository IDs and are never shown.
class DesktopBreadcrumbOverride extends StatefulWidget {
  const DesktopBreadcrumbOverride({
    required this.segments,
    required this.child,
    super.key,
  });

  final List<String> segments;
  final Widget child;

  @override
  State<DesktopBreadcrumbOverride> createState() =>
      _DesktopBreadcrumbOverrideState();
}

class _DesktopBreadcrumbOverrideState extends State<DesktopBreadcrumbOverride> {
  _DesktopShellController? _controller;

  void _registerAfterBuild(_DesktopShellController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(_controller, controller)) return;
      controller.registerBreadcrumb(this, widget.segments);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = _DesktopShellScope.maybeOf(context)?.controller;
    if (!identical(controller, _controller)) {
      _controller?.unregisterBreadcrumb(this);
      _controller = controller;
    }
    if (controller != null) _registerAfterBuild(controller);
  }

  @override
  void didUpdateWidget(DesktopBreadcrumbOverride oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (controller != null) _registerAfterBuild(controller);
  }

  @override
  void dispose() {
    _controller?.unregisterBreadcrumb(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = _DesktopShellScope.maybeOf(context);
    if (scope != null) {
      return _DesktopWorkspaceRegistration(
        controller: scope.controller,
        onBeforeNavigate: onBeforeNavigate,
        child: child,
      );
    }
    return _DesktopShellChrome(
      selectedIndex: selectedIndex,
      routeContext: DesktopRouteContext(
        selectedIndex: selectedIndex,
        segments: [title],
        fallbackLocation:
            DesktopNavigation.paths[selectedIndex == null ? 0 : selectedIndex!],
      ),
      onBeforeNavigate: onBeforeNavigate,
      child: child,
    );
  }
}

class _DesktopShellChrome extends ConsumerWidget {
  const _DesktopShellChrome({
    required this.selectedIndex,
    required this.routeContext,
    required this.child,
    this.onBeforeNavigate,
    this.onBack,
    super.key,
  });

  final int? selectedIndex;
  final DesktopRouteContext routeContext;
  final Widget child;
  final Future<bool> Function()? onBeforeNavigate;
  final VoidCallback? onBack;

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

  Future<void> _backupNow(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(backupControllerProvider);
    if (controller.running) return;
    await controller.backupNow();
    if (!context.mounted) return;
    switch (controller.status) {
      case BackupUiStatus.success:
        _showBackupMessage(context, 'Backup completed');
        unawaited(ref.read(restoreControllerProvider).refresh());
        return;
      case BackupUiStatus.failure:
        _showBackupMessage(
          context,
          controller.message ?? 'Backup could not be completed.',
          error: true,
        );
        return;
      case BackupUiStatus.idle || BackupUiStatus.running:
        return;
    }
  }

  void _showBackupMessage(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final leftMargin = (width - 380)
        .clamp(SpeedySpacing.md, double.infinity)
        .toDouble();
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          left: leftMargin,
          right: SpeedySpacing.md,
          bottom: SpeedySpacing.md,
        ),
        duration: Duration(seconds: error ? 5 : 3),
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
        content: Text(message),
      ),
    );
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
    final businessName = _businessName(
      coordinator.activeProfile?.data.displayName,
      coordinator.activeProfile?.data.legalBusinessName,
    );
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
                    _ApplicationHeader(
                      businessName: businessName,
                      routeContext: routeContext,
                      financialYear: financialYear,
                      onBack: onBack,
                      status: SystemStatusIndicator(
                        licenseStatus: coordinator.licenseStatus,
                        backupStatus: backup.status,
                        lastSuccessfulBackupUtc: backup.lastSuccessfulBackupUtc,
                        onBackupNow: () => _backupNow(context, ref),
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

class _DesktopShellController {
  Future<bool> Function()? _guard;
  Object? _breadcrumbOwner;
  bool _disposed = false;
  final ValueNotifier<List<String>?> breadcrumbSegments = ValueNotifier(null);

  Future<bool> mayNavigate() async => await _guard?.call() ?? true;

  void register(Future<bool> Function()? guard) => _guard = guard;

  void unregister(Future<bool> Function()? guard) {
    if (identical(_guard, guard)) _guard = null;
  }

  void registerBreadcrumb(Object owner, List<String> segments) {
    _breadcrumbOwner = owner;
    final next = List<String>.unmodifiable(segments);
    if (!_sameBreadcrumb(breadcrumbSegments.value, next)) {
      breadcrumbSegments.value = next;
    }
  }

  void unregisterBreadcrumb(Object owner) {
    if (!identical(_breadcrumbOwner, owner)) return;
    _breadcrumbOwner = null;
    _clearBreadcrumbAfterBuild();
  }

  void clearBreadcrumb() {
    _breadcrumbOwner = null;
    _clearBreadcrumbAfterBuild();
  }

  void _clearBreadcrumbAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || _breadcrumbOwner != null) return;
      breadcrumbSegments.value = null;
    });
  }

  bool _sameBreadcrumb(List<String>? current, List<String> next) {
    if (current == null || current.length != next.length) return false;
    for (var index = 0; index < current.length; index++) {
      if (current[index] != next[index]) return false;
    }
    return true;
  }

  void dispose() {
    _disposed = true;
    breadcrumbSegments.dispose();
  }
}

class _DesktopShellScope extends InheritedWidget {
  const _DesktopShellScope({required this.controller, required super.child});

  final _DesktopShellController controller;

  static _DesktopShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DesktopShellScope>();

  @override
  bool updateShouldNotify(_DesktopShellScope oldWidget) => false;
}

class _DesktopWorkspaceRegistration extends StatefulWidget {
  const _DesktopWorkspaceRegistration({
    required this.controller,
    required this.onBeforeNavigate,
    required this.child,
  });

  final _DesktopShellController controller;
  final Future<bool> Function()? onBeforeNavigate;
  final Widget child;

  @override
  State<_DesktopWorkspaceRegistration> createState() =>
      _DesktopWorkspaceRegistrationState();
}

class _DesktopWorkspaceRegistrationState
    extends State<_DesktopWorkspaceRegistration> {
  @override
  void initState() {
    super.initState();
    widget.controller.register(widget.onBeforeNavigate);
  }

  @override
  void didUpdateWidget(_DesktopWorkspaceRegistration oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.controller.unregister(oldWidget.onBeforeNavigate);
    widget.controller.register(widget.onBeforeNavigate);
  }

  @override
  void dispose() {
    widget.controller.unregister(widget.onBeforeNavigate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('desktop-sidebar'),
    decoration: const BoxDecoration(
      color: SpeedyColors.surface,
      border: Border(right: BorderSide(color: SpeedyColors.border)),
    ),
    child: SizedBox(
      width: extended ? _sidebarExtendedWidth : _sidebarCompactWidth,
      child: Padding(
        padding: const EdgeInsets.all(_sidebarInset),
        child: Column(
          children: [
            SizedBox(
              key: const Key('sidebar-logo-slot'),
              height: 52,
              child: extended
                  ? const Align(
                      alignment: Alignment.centerLeft,
                      child: BrandMark(
                        key: Key('sidebar-brand-mark'),
                        compact: true,
                      ),
                    )
                  : const Tooltip(
                      message: AppBranding.applicationName,
                      child: Icon(
                        Icons.receipt_long_rounded,
                        color: SpeedyColors.primary,
                        size: 26,
                      ),
                    ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            for (
              var index = 0;
              index < DesktopNavigation.labels.length;
              index++
            )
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
            const Divider(),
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
      ),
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
    key: Key('sidebar-${label.toLowerCase().replaceAll(' ', '-')}'),
    selected: selected,
    button: true,
    label: label,
    child: Tooltip(
      message: extended ? '' : label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(SpeedyRadii.chip),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(SpeedyRadii.chip),
          hoverColor: SpeedyColors.surfaceAlt,
          focusColor: SpeedyColors.primaryTint,
          child: AnimatedContainer(
            duration: SpeedyMotion.quick,
            curve: SpeedyMotion.standardCurve,
            height: 40,
            decoration: BoxDecoration(
              color: selected ? SpeedyColors.primaryTint : Colors.transparent,
              borderRadius: BorderRadius.circular(SpeedyRadii.chip),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (selected)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      key: Key('sidebar-selected-indicator'),
                      width: 2,
                      height: 20,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: SpeedyColors.primary,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: extended ? SpeedySpacing.sm : 0,
                  ),
                  child: Row(
                    mainAxisAlignment: extended
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: selected
                            ? SpeedyColors.primary
                            : SpeedyColors.textSecondary,
                      ),
                      if (extended) ...[
                        const SizedBox(width: SpeedySpacing.sm),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: selected
                                      ? SpeedyColors.primary
                                      : SpeedyColors.textPrimary,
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
    offset: Offset(
      (extended ? _sidebarExtendedWidth : _sidebarCompactWidth) -
          (_sidebarInset * 2) +
          _accountFlyoutGap,
      0,
    ),
    constraints: const BoxConstraints(minWidth: 196, maxWidth: 212),
    color: SpeedyColors.surface,
    surfaceTintColor: Colors.transparent,
    elevation: SpeedyElevation.floating,
    shadowColor: SpeedyElevation.floatingShadow.first.color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SpeedyRadii.control),
      side: const BorderSide(color: SpeedyColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    requestFocus: true,
    popUpAnimationStyle: const AnimationStyle(
      duration: SpeedyMotion.standard,
      reverseDuration: SpeedyMotion.quick,
      curve: SpeedyMotion.standardCurve,
      reverseCurve: SpeedyMotion.exitCurve,
    ),
    onSelected: (action) => switch (action) {
      _AccountAction.profile => onProfile(),
      _AccountAction.changePassword => onChangePassword(),
      _AccountAction.settings => onSettings(),
      _AccountAction.about => onAbout(),
      _AccountAction.logout => onLogout(),
    },
    itemBuilder: (context) => const [
      PopupMenuItem(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.sm),
        value: _AccountAction.profile,
        child: _AccountMenuItem(
          key: Key('account-my-profile'),
          icon: Icons.person_outline,
          label: 'My Profile',
        ),
      ),
      PopupMenuItem(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.sm),
        value: _AccountAction.changePassword,
        child: _AccountMenuItem(
          key: Key('account-change-password'),
          icon: Icons.password_outlined,
          label: 'Change Password',
        ),
      ),
      PopupMenuItem(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.sm),
        value: _AccountAction.settings,
        child: _AccountMenuItem(
          key: Key('account-settings'),
          icon: Icons.settings_outlined,
          label: 'Settings',
        ),
      ),
      PopupMenuItem(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.sm),
        value: _AccountAction.about,
        child: _AccountMenuItem(
          key: Key('account-about'),
          icon: Icons.info_outline,
          label: 'About SpeedyBill',
        ),
      ),
      PopupMenuDivider(height: SpeedySpacing.xs),
      PopupMenuItem(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: SpeedySpacing.sm),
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
      key: const Key('sidebar-account-card'),
      decoration: BoxDecoration(
        color: SpeedyColors.surfaceAlt,
        borderRadius: BorderRadius.circular(SpeedyRadii.chip),
        border: Border.all(color: SpeedyColors.border),
      ),
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: extended ? SpeedySpacing.sm : SpeedySpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              CircleAvatar(
                key: const Key('operator-profile-avatar'),
                radius: 16,
                backgroundColor: SpeedyColors.primaryTint,
                foregroundColor: SpeedyColors.primary,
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
                      color: SpeedyColors.textPrimary,
                      fontWeight: SpeedyTypography.semiBold,
                    ),
                  ),
                ),
                const Icon(
                  Icons.more_horiz,
                  size: 18,
                  color: SpeedyColors.textSecondary,
                ),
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
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}

class _ApplicationHeader extends StatelessWidget {
  const _ApplicationHeader({
    required this.businessName,
    required this.routeContext,
    required this.financialYear,
    required this.status,
    this.onBack,
  });

  final String businessName;
  final DesktopRouteContext routeContext;
  final String financialYear;
  final Widget status;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('desktop-context-header'),
    height: 56,
    color: Theme.of(context).colorScheme.surface,
    padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.lg),
    child: Row(
      children: [
        Expanded(
          child: _BusinessIdentity(
            businessName: businessName,
            routeContext: routeContext,
            onBack: onBack,
          ),
        ),
        const SizedBox(width: SpeedySpacing.md),
        _HeaderStatusCluster(financialYear: financialYear, status: status),
      ],
    ),
  );
}

class _BusinessIdentity extends StatelessWidget {
  const _BusinessIdentity({
    required this.businessName,
    required this.routeContext,
    this.onBack,
  });

  final String businessName;
  final DesktopRouteContext routeContext;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: SpeedyColors.surfaceAlt,
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
        ),
        child: const Icon(
          Icons.domain_outlined,
          size: 16,
          color: SpeedyColors.textSecondary,
        ),
      ),
      const SizedBox(width: SpeedySpacing.xs),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              businessName,
              key: const Key('business-identity-name'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: SpeedyTypography.bold,
              ),
            ),
            _WorkflowBreadcrumb(
              key: const Key('application-page-context'),
              segments: routeContext.segments,
              onBack: onBack,
            ),
          ],
        ),
      ),
    ],
  );
}

class _WorkflowBreadcrumb extends StatelessWidget {
  const _WorkflowBreadcrumb({
    required this.segments,
    required this.onBack,
    super.key,
  });

  final List<String> segments;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (onBack != null) ...[
        InkWell(
          key: const Key('workflow-back-action'),
          onTap: onBack,
          borderRadius: BorderRadius.circular(SpeedyRadii.chip),
          child: const Padding(
            padding: EdgeInsets.only(right: SpeedySpacing.xxs),
            child: Icon(
              Icons.arrow_back,
              size: 14,
              color: SpeedyColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: SpeedySpacing.xxs),
      ],
      Flexible(
        child: Text.rich(
          TextSpan(
            children: [
              for (var index = 0; index < segments.length; index++) ...[
                if (index > 0)
                  const TextSpan(
                    text: '  \u203A  ',
                    style: TextStyle(color: SpeedyColors.textDisabled),
                  ),
                TextSpan(
                  text: segments[index],
                  style: TextStyle(
                    color: index == segments.length - 1
                        ? SpeedyColors.textSecondary
                        : SpeedyColors.textDisabled,
                    fontWeight: index == segments.length - 1
                        ? SpeedyTypography.medium
                        : SpeedyTypography.regular,
                  ),
                ),
              ],
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}

class _HeaderStatusCluster extends StatelessWidget {
  const _HeaderStatusCluster({
    required this.financialYear,
    required this.status,
  });

  final String financialYear;
  final Widget status;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('header-status-cluster'),
    decoration: BoxDecoration(
      color: SpeedyColors.surfaceAlt,
      borderRadius: BorderRadius.circular(SpeedyRadii.control),
      border: Border.all(color: SpeedyColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SpeedySpacing.xs,
        vertical: SpeedySpacing.xxs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FinancialYearIndicator(financialYear: financialYear),
          const SizedBox(width: SpeedySpacing.xs),
          Container(width: 1, height: 20, color: SpeedyColors.border),
          const SizedBox(width: SpeedySpacing.xs),
          status,
        ],
      ),
    ),
  );
}

class _FinancialYearIndicator extends StatelessWidget {
  const _FinancialYearIndicator({required this.financialYear});

  final String financialYear;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Current financial year $financialYear',
    readOnly: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: SpeedyColors.textSecondary,
        ),
        const SizedBox(width: SpeedySpacing.xs),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CURRENT FY',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: SpeedyColors.textSecondary,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              financialYear,
              key: const Key('current-financial-year'),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: SpeedyColors.textPrimary,
                fontWeight: SpeedyTypography.semiBold,
              ),
            ),
          ],
        ),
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

String _businessName(String? displayName, String? legalBusinessName) {
  final preferred = displayName?.trim();
  if (preferred != null && preferred.isNotEmpty) return preferred;
  final legal = legalBusinessName?.trim();
  if (legal != null && legal.isNotEmpty) return legal;
  return 'Business not set';
}
