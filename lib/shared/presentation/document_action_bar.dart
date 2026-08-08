import 'package:flutter/material.dart';

enum DocumentSaveState { unsaved, saving, saved, pdfFailed }

class DocumentActionBar extends StatelessWidget {
  const DocumentActionBar({
    required this.editing,
    required this.saveState,
    required this.printSemanticLabel,
    required this.onEditDone,
    required this.onSave,
    required this.onPrint,
    this.showEditControl = true,
    this.unsavedSaveLabel = 'Save',
    this.printing = false,
    this.trailingActionLabel,
    this.onTrailingAction,
    this.trailingActionEnabled = false,
    this.trailingActionWorking = false,
    super.key,
  });

  final bool editing;
  final DocumentSaveState saveState;
  final String printSemanticLabel;
  final VoidCallback? onEditDone;
  final VoidCallback? onSave;
  final VoidCallback? onPrint;
  final bool showEditControl;
  final String unsavedSaveLabel;
  final bool printing;
  final String? trailingActionLabel;
  final VoidCallback? onTrailingAction;
  final bool trailingActionEnabled;
  final bool trailingActionWorking;

  bool get _saveNeedsPrimary =>
      !editing &&
      (saveState == DocumentSaveState.unsaved ||
          saveState == DocumentSaveState.pdfFailed);

  @override
  Widget build(BuildContext context) {
    final editDone = editing
        ? FilledButton.icon(
            key: const Key('document-done-action'),
            onPressed: onEditDone,
            icon: const Icon(Icons.done_outlined),
            label: const Text('Done'),
          )
        : OutlinedButton.icon(
            key: const Key('document-edit-action'),
            onPressed: onEditDone,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit'),
          );
    final rightActions = <Widget>[
      _saveButton(),
      _printButton(),
      if (trailingActionLabel != null) _trailingButton(),
    ];
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 680) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showEditControl) ...[
                        Align(alignment: Alignment.centerLeft, child: editDone),
                        const SizedBox(height: 10),
                      ],
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: rightActions,
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    if (showEditControl) editDone,
                    const Spacer(),
                    for (
                      var index = 0;
                      index < rightActions.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(width: 10),
                      rightActions[index],
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _saveButton() {
    final label = switch (saveState) {
      DocumentSaveState.unsaved => unsavedSaveLabel,
      DocumentSaveState.saving => 'Saving…',
      DocumentSaveState.saved => 'Saved',
      DocumentSaveState.pdfFailed => 'Retry PDF',
    };
    final icon = saveState == DocumentSaveState.saving
        ? const SizedBox.square(
            dimension: 17,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(
            saveState == DocumentSaveState.pdfFailed
                ? Icons.refresh_outlined
                : Icons.save_outlined,
          );
    if (_saveNeedsPrimary) {
      return FilledButton.icon(
        key: const Key('document-save-action'),
        onPressed: onSave,
        icon: icon,
        label: Text(label),
      );
    }
    return OutlinedButton.icon(
      key: const Key('document-save-action'),
      onPressed: onSave,
      icon: icon,
      label: Text(label),
    );
  }

  Widget _printButton() {
    final enabled = onPrint != null && !printing;
    return Semantics(
      button: true,
      enabled: enabled,
      label: printSemanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: 'Print',
        child: SizedBox.square(
          dimension: 44,
          child: IconButton(
            key: const Key('document-print-action'),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            onPressed: enabled ? onPrint : null,
            icon: printing
                ? const SizedBox.square(
                    dimension: 19,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.print_outlined),
          ),
        ),
      ),
    );
  }

  Widget _trailingButton() {
    final enabled =
        trailingActionEnabled &&
        !trailingActionWorking &&
        onTrailingAction != null;
    return FilledButton.icon(
      key: const Key('document-trailing-action'),
      onPressed: enabled ? onTrailingAction : null,
      icon: trailingActionWorking
          ? const SizedBox.square(
              dimension: 17,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.receipt_long_outlined),
      label: Text(trailingActionLabel!),
    );
  }
}

/// Contextual document mode control. Persistence remains in
/// [DocumentActionBar], so Done can never be mistaken for Save.
class DocumentEditFab extends StatelessWidget {
  const DocumentEditFab({
    required this.editing,
    required this.onPressed,
    super.key,
  });

  final bool editing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: editing ? 'Done editing (Ctrl+E)' : 'Edit (Ctrl+E)',
      child: FloatingActionButton.extended(
        key: Key(editing ? 'document-done-action' : 'document-edit-action'),
        heroTag: null,
        onPressed: onPressed,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 120),
          child: Icon(
            editing ? Icons.done_outlined : Icons.edit_outlined,
            key: ValueKey(editing),
          ),
        ),
        label: Text(editing ? 'Done' : 'Edit'),
      ),
    );
  }
}
