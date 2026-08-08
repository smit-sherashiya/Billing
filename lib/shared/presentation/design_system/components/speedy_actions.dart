import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';

enum SpeedyButtonVariant { primary, secondary, quiet, destructive }

/// A deliberately small wrapper around Material buttons that standardizes the
/// four action roles used throughout SpeedyBill.
class SpeedyButton extends StatelessWidget {
  const SpeedyButton._({
    required this.label,
    required this.onPressed,
    required this.variant,
    super.key,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  const SpeedyButton.primary({
    required String label,
    required VoidCallback? onPressed,
    Key? key,
    IconData? icon,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         variant: SpeedyButtonVariant.primary,
         icon: icon,
         focusNode: focusNode,
         autofocus: autofocus,
         statesController: statesController,
       );

  const SpeedyButton.secondary({
    required String label,
    required VoidCallback? onPressed,
    Key? key,
    IconData? icon,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         variant: SpeedyButtonVariant.secondary,
         icon: icon,
         focusNode: focusNode,
         autofocus: autofocus,
         statesController: statesController,
       );

  const SpeedyButton.quiet({
    required String label,
    required VoidCallback? onPressed,
    Key? key,
    IconData? icon,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         variant: SpeedyButtonVariant.quiet,
         icon: icon,
         focusNode: focusNode,
         autofocus: autofocus,
         statesController: statesController,
       );

  const SpeedyButton.destructive({
    required String label,
    required VoidCallback? onPressed,
    Key? key,
    IconData? icon,
    FocusNode? focusNode,
    bool autofocus = false,
    WidgetStatesController? statesController,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         variant: SpeedyButtonVariant.destructive,
         icon: icon,
         focusNode: focusNode,
         autofocus: autofocus,
         statesController: statesController,
       );

  final String label;
  final VoidCallback? onPressed;
  final SpeedyButtonVariant variant;
  final IconData? icon;
  final FocusNode? focusNode;
  final bool autofocus;
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final child = Text(label);
    return switch (variant) {
      SpeedyButtonVariant.primary =>
        icon == null
            ? FilledButton(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                child: child,
              )
            : FilledButton.icon(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                icon: Icon(icon, size: 18),
                label: child,
              ),
      SpeedyButtonVariant.secondary =>
        icon == null
            ? OutlinedButton(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                child: child,
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                icon: Icon(icon, size: 18),
                label: child,
              ),
      SpeedyButtonVariant.quiet =>
        icon == null
            ? TextButton(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                child: child,
              )
            : TextButton.icon(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                icon: Icon(icon, size: 18),
                label: child,
              ),
      SpeedyButtonVariant.destructive =>
        icon == null
            ? FilledButton(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                style: _destructiveStyle,
                child: child,
              )
            : FilledButton.icon(
                onPressed: onPressed,
                focusNode: focusNode,
                autofocus: autofocus,
                statesController: statesController,
                style: _destructiveStyle,
                icon: Icon(icon, size: 18),
                label: child,
              ),
    };
  }

  ButtonStyle get _destructiveStyle => ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return SpeedyColors.surfaceDisabled;
      }
      if (states.contains(WidgetState.pressed)) {
        return SpeedyColors.dangerHover;
      }
      if (states.contains(WidgetState.hovered)) {
        return SpeedyColors.dangerHover;
      }
      return SpeedyColors.danger;
    }),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? SpeedyColors.textDisabled
          : Colors.white,
    ),
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? const BorderSide(color: Colors.white, width: SpeedyBorders.focus)
          : BorderSide.none,
    ),
  );
}
