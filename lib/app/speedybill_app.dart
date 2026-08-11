import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/authentication/presentation/session_lock_overlay.dart';
import 'app_branding.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class SpeedyBillApp extends ConsumerStatefulWidget {
  const SpeedyBillApp({super.key});

  @override
  ConsumerState<SpeedyBillApp> createState() => _SpeedyBillAppState();
}

class _SpeedyBillAppState extends ConsumerState<SpeedyBillApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appCoordinatorProvider).initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      ref.read(appCoordinatorProvider).clearSessionOnClose();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final coordinator = ref.read(appCoordinatorProvider);
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (node, event) {
        coordinator.recordActivity();
        return KeyEventResult.ignored;
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => coordinator.recordActivity(),
        onPointerSignal: (_) => coordinator.recordActivity(),
        child: MaterialApp.router(
          title: AppBranding.applicationName,
          debugShowCheckedModeBanner: false,
          theme: SpeedyBillTheme.light,
          routerConfig: router,
          builder: (context, child) => SessionLockGate(
            coordinator: coordinator,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
