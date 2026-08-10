import 'package:flutter/material.dart';

typedef UnsavedChangesCallback = Future<bool> Function();

enum UnsavedChangesDecision { save, discard, stay }

Future<UnsavedChangesDecision> promptUnsavedChanges(
  BuildContext context,
) async {
  return await showDialog<UnsavedChangesDecision>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Unsaved changes'),
          content: const Text('Save your changes before leaving this screen?'),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(UnsavedChangesDecision.stay),
              child: const Text('Stay Here'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(UnsavedChangesDecision.discard),
              child: const Text('Discard Changes'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(UnsavedChangesDecision.save),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ) ??
      UnsavedChangesDecision.stay;
}

Future<bool> confirmDiscardUnsavedChanges(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Discard unsaved changes?'),
          content: const Text(
            'Your changes have not been saved. Leave this screen and discard them?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard Changes'),
            ),
          ],
        ),
      ) ??
      false;
}

class UnsavedChangesGuard extends StatefulWidget {
  const UnsavedChangesGuard({
    required this.hasUnsavedChanges,
    required this.child,
    super.key,
  });

  final bool hasUnsavedChanges;
  final Widget child;

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  bool _allowNextPop = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowNextPop || !widget.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !widget.hasUnsavedChanges) {
          return;
        }
        final shouldDiscard = await confirmDiscardUnsavedChanges(context);
        if (shouldDiscard && context.mounted) {
          setState(() => _allowNextPop = true);
          Navigator.of(context).pop(result);
        }
      },
      child: widget.child,
    );
  }
}
