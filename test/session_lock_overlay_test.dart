import 'package:dreamt_billing/features/authentication/presentation/session_lock_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets(
    'lock preserves route and unsaved editor state while blocking shortcuts',
    (tester) async {
      final coordinator = testCoordinator();
      final saveCount = ValueNotifier<int>(0);
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(body: Text('Home')),
          ),
          GoRoute(
            path: '/editor',
            builder: (context, state) => _UnsavedEditor(saveCount: saveCount),
          ),
        ],
      );
      addTearDown(() {
        router.dispose();
        coordinator.dispose();
        saveCount.dispose();
      });

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => SessionLockGate(
            coordinator: coordinator,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      );
      router.go('/editor');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('unsaved-editor-field')),
        'unsaved challan note',
      );

      coordinator.lockNow();
      await tester.pump();

      expect(coordinator.authenticated, isTrue);
      expect(router.state.uri.path, '/editor');
      expect(find.byKey(const Key('session-lock-overlay')), findsOneWidget);
      expect(find.text('unsaved challan note'), findsOneWidget);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(saveCount.value, 0);

      await tester.enterText(
        find.byKey(const Key('session-lock-password')),
        'test',
      );
      await tester.tap(find.byKey(const Key('session-unlock-action')));
      await tester.pumpAndSettle();

      expect(coordinator.sessionLocked, isFalse);
      expect(router.state.uri.path, '/editor');
      expect(find.byKey(const Key('session-lock-overlay')), findsNothing);
      expect(find.text('unsaved challan note'), findsOneWidget);

      coordinator.logout();
      await tester.pump();
    },
  );

  testWidgets('lock overlay logout clears the authenticated session', (
    tester,
  ) async {
    final coordinator = testCoordinator();
    addTearDown(coordinator.dispose);
    coordinator.lockNow();

    await tester.pumpWidget(
      MaterialApp(
        home: SessionLockGate(
          coordinator: coordinator,
          child: const Scaffold(body: Text('Protected work')),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('session-lock-logout-action')));
    await tester.pump();

    expect(coordinator.authenticated, isFalse);
    expect(coordinator.currentUser, isNull);
    expect(coordinator.sessionLocked, isFalse);
  });
}

class _UnsavedEditor extends StatefulWidget {
  const _UnsavedEditor({required this.saveCount});

  final ValueNotifier<int> saveCount;

  @override
  State<_UnsavedEditor> createState() => _UnsavedEditorState();
}

class _UnsavedEditorState extends State<_UnsavedEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () {
          widget.saveCount.value++;
        },
      },
      child: TextField(
        key: const Key('unsaved-editor-field'),
        controller: _controller,
      ),
    ),
  );
}
